#!/usr/bin/env bash
# Fails when a skill has no eval case that asserts the skill fired: a `tool_used` grader on the
# Skill tool that names the skill and does not allow zero calls. Also fails when a SKILL.md is
# longer than 150 lines; detail belongs in the skill's references/. Also fails when the cases in
# evals/cases.csv differ from the case directories on disk (plugins/<plugin>/evals/<skill>/<case>), when a case has more than one
# priority tag or an unknown one, or when a generated table is out of date.
set -euo pipefail

cd "$(dirname "$0")/.."
status=0
for skill in plugins/*/skills/*/; do
  name="$(basename "$skill")"
  evals="$(dirname "$(dirname "$skill")")/evals/$name"
  pattern="(?:[\\w-]+:)?${name}\""
  lines="$(wc -l <"$skill/SKILL.md")"
  if [ "$lines" -gt 150 ]; then
    echo "::error::$name/SKILL.md has $lines lines; the limit is 150. Move detail to references/." >&2
    status=1
  fi
  found=0
  while IFS= read -r grader; do
    if grep -qx 'type: tool_used' "$grader" && grep -qx 'tool: Skill' "$grader" &&
      ! grep -qEx '(min|max): 0' "$grader"; then
      found=1
    fi
  done < <(grep -rlsF --include="*.md" -e "$pattern" "$evals" || true)
  if [ "$found" -eq 0 ]; then
    echo "::error::$name has no skill-fired eval case under $evals" >&2
    status=1
  fi
done
# agent-journaling's skills leave argument shapes to the tools' own descriptions (AGENTS.md).
while IFS= read -r hit; do
  echo "::error::$hit: agent-journaling skills do not spell out tool arguments; the tools' descriptions do" >&2
  status=1
done < <(grep -nE '```json|[a-z_]+\(\{' plugins/agent-journaling/skills/*/SKILL.md || true)
# An agent-journaling case that connects a service over MCP lists its stand-in plugin in `plugins:`,
# with the plugin under test; one that connects nothing over MCP lists none. Otherwise the agent sees
# tools the fixture never set up, or none of the tools it did.
python3 - <<'PY' || status=1
import glob, re, sys


def listed_plugins(prompt):
    """The entries of the frontmatter's `plugins:` key, as a flow list or a block list. Text outside
    the frontmatter, such as a path left in a comment or the body, does not count."""
    match = re.match(r"---\n(.*?)\n---\n", prompt, re.S)
    lines = (match[1] if match else "").split("\n")
    for i, line in enumerate(lines):
        key = re.match(r"(?:plugins|'plugins'|\"plugins\")\s*:\s*(.*)$", line)
        if not key:
            continue
        value = key[1].split(" #")[0].strip()
        j = i
        if not value and j + 1 < len(lines) and lines[j + 1].strip().startswith("["):
            j += 1
            value = lines[j].split(" #")[0].strip()
        if value.startswith("["):
            while "]" not in value and j + 1 < len(lines):
                j += 1
                value += " " + lines[j].split(" #")[0].strip()
            items = value.strip("[] ").split(",")
        else:
            items = []
            for item in lines[i + 1 :]:
                # A blank or comment-only line inside the list does not end it.
                if not item.strip() or item.strip().startswith("#"):
                    continue
                entry = re.match(r"\s*-\s+(.*)$", item)
                if not entry:
                    break
                items.append(entry[1].split(" #")[0])
        return [item.strip().strip("'\"") for item in items if item.strip()]
    return []


bad = False
for fixture in sorted(glob.glob("plugins/agent-journaling/evals/*/*/fixture.sh")):
    case = fixture.rsplit("/", 1)[0]
    call = re.search(r'setup\.sh"((?: [a-z-]+)*)', open(fixture).read())
    if call is None:
        print(f"::error::{case}: could not read the setup.sh call", file=sys.stderr)
        bad = True
        continue
    words = call.group(1).split()
    mcp = set() if "--cli" in words else {w for w in words if w in ("agent-learnings", "agent-blackboard")}
    plugins = listed_plugins(open(f"{case}/prompt.md").read())
    listed = {p.rsplit("/", 1)[1] for p in plugins if re.fullmatch(r"\.\./\.\./\.\./harness/plugins/[a-z-]+", p)}
    if mcp != listed:
        print(f"::error::{case}: the fixture connects {sorted(mcp)} over MCP but prompt.md lists {sorted(listed)}", file=sys.stderr)
        bad = True
    if mcp and "../../.." not in plugins:
        print(f"::error::{case}: plugins: must list the plugin under test, '../../..'", file=sys.stderr)
        bad = True
sys.exit(1 if bad else 0)
PY
# A skill name is used by one plugin, and a skill's cases sit in that plugin.
dup="$(for skill in plugins/*/skills/*/; do basename "$skill"; done | sort | uniq -d | tr '\n' ' ')"
if [ -n "$dup" ]; then
  echo "::error::more than one plugin has a skill named: $dup" >&2
  status=1
fi
for dir in plugins/*/evals/*/; do
  # The runner writes its reports to evals/results/, which git ignores.
  if [ "$(basename "$dir")" = results ]; then
    continue
  fi
  if [ ! -d "$(dirname "$(dirname "$dir")")/skills/$(basename "$dir")" ]; then
    echo "::error::$dir has cases for a skill that is not in the same plugin" >&2
    status=1
  fi
done
# Cases in evals/cases.csv must match plugins/<plugin>/evals/<skill>/<case>/prompt.md on disk.
# A skill and its cases are in the same plugin, and a skill name is used once.
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
for p in plugins/*/evals/*/*/prompt.md; do
  p="${p#plugins/*/evals/}"
  echo "${p%/prompt.md}"
done | sort >"$tmp/disk"
tail -n +2 evals/cases.csv | cut -d, -f1 | sort >"$tmp/listed"
while IFS= read -r row; do
  echo "::error::$row has a case directory under plugins/*/evals but no row in evals/cases.csv" >&2
  status=1
done < <(comm -23 "$tmp/disk" "$tmp/listed")
while IFS= read -r row; do
  echo "::error::evals/cases.csv lists $row but plugins/*/evals/$row/prompt.md does not exist" >&2
  status=1
done < <(comm -13 "$tmp/disk" "$tmp/listed")
if [ -n "$(uniq -d "$tmp/listed")" ]; then
  echo "::error::evals/cases.csv lists a case twice: $(uniq -d "$tmp/listed" | tr '\n' ' ')" >&2
  status=1
fi
# A case has at most one priority tag in its frontmatter, from a known set; none means medium.
for p in plugins/*/evals/*/*/prompt.md; do
  tags="$(awk 'NR == 1 && /^---$/ { on = 1; next } on && /^---$/ { exit } on' "$p" |
    grep -oE 'priority-[A-Za-z0-9_-]+' || true)"
  if [ "$(grep -c . <<<"$tags")" -gt 1 ]; then
    echo "::error::$p has more than one priority tag: $(tr '\n' ' ' <<<"$tags")" >&2
    status=1
  fi
  for tag in $tags; do
    case "$tag" in
    priority-critical | priority-high | priority-low) ;;
    *)
      echo "::error::$p has an unknown priority tag $tag; use priority-critical, -high, or -low" >&2
      status=1
      ;;
    esac
  done
done
# An unquoted frontmatter value with ": " or " #" in it is invalid YAML or loses its tail, and so
# does a single-quoted value with a lone apostrophe; the eval runner rejects the case. Quote such a
# value. A plain value may wrap onto indented lines, so those
# are checked too; a quoted, flow ([ {), or block (| >) value is skipped.
for p in plugins/*/skills/*/SKILL.md plugins/*/evals/*/*/prompt.md; do
  awk '
    NR == 1 && /^---$/ { on = 1; next }
    on && /^---$/ { exit }
    !on { next }
    /^[ \t]*#/ { next }
    /^[a-z_]+:/ {
      v = $0; sub(/^[a-z_]+:[ \t]*/, "", v)
      plain = (v != "" && v !~ /^["'"'"'[{|>#]/)
      if (plain && v ~ /(: | #)/) bad = 1
      # Inside single quotes an apostrophe is written twice; a lone one ends the value early.
      if (v ~ /^'"'"'.*'"'"'$/) {
        inner = substr(v, 2, length(v) - 2); gsub(/'"'"''"'"'/, "", inner)
        if (inner ~ /'"'"'/) bad = 1
      }
      next
    }
    /^[ \t]/ && plain && $0 ~ /(: | #)/ { bad = 1 }
    END { exit bad ? 0 : 1 }
  ' "$p" || continue
  echo "::error::$p has an unquoted frontmatter value containing ': ' or ' #', or a single-quoted one with a lone '; quote it, or double the '" >&2
  status=1
done
# The case table, the per-skill table, and the headline are generated from evals/cases.csv.
python3 scripts/eval-docs.py --check || status=1
exit "$status"
