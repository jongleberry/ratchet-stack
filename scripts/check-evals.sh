#!/usr/bin/env bash
# Fails when a skill has no eval case that asserts the skill fired: a `tool_used` grader on the
# Skill tool that names the skill and does not allow zero calls. Also fails when a SKILL.md is
# longer than 150 lines; detail belongs in the skill's references/. Also fails when a
# description does not open with the instruction to load the skill, or is 400 characters or more, or is not on one line. Also fails when the cases in
# evals/cases.csv differ from the case directories (plugins/<plugin>/evals/<skill>/<case>), when a
# case has more than one priority tag or an unknown one, when a folder inside a plugin other than
# its eval suite is named evals, or when a generated table is out of date.
# scripts/check-cases.py checks frontmatter quoting and the cases' fixtures.
# scripts/check-review-checks.py checks that every review check would load in code-reviewer.
# Only files git tracks count, so an untracked draft cannot change the result.
set -euo pipefail

cd "$(dirname "$0")/.."
status=0
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
# The tracked files matching a glob, one per line. Fails outside a git checkout.
tracked() {
  git ls-files -- ":(glob)$1"
}
tracked 'plugins/*/skills/*/SKILL.md' >"$tmp/skills"
tracked 'plugins/*/evals/*/*/prompt.md' >"$tmp/prompts"
tracked 'plugins/*/evals/**' >"$tmp/eval-files"
if [ ! -s "$tmp/skills" ] || [ ! -s "$tmp/prompts" ]; then
  echo "::error::git tracks no skills or no eval cases under plugins/" >&2
  exit 1
fi
while IFS= read -r skill_md; do
  skill="$(dirname "$skill_md")"
  name="$(basename "$skill")"
  evals="$(dirname "$(dirname "$skill")")/evals/$name"
  pattern="(?:[\\w-]+:)?${name}\""
  lines="$(wc -l <"$skill_md")"
  if [ "$lines" -gt 150 ]; then
    echo "::error::$name/SKILL.md has $lines lines; the limit is 150. Move detail to references/." >&2
    status=1
  fi
  # AGENTS.md: a small model skips a skill whose description does not tell it to load the skill.
  # Only the frontmatter counts, and the value stays on one line so that its length can be read.
  frontmatter="$(awk 'NR == 1 && /^---[ \t]*$/ { on = 1; next } on && /^---[ \t]*$/ { exit } on' "$skill_md")"
  if awk '/^[^ \t]/ { on = /^description:/; next } on && NF { wrapped = 1 } END { exit !wrapped }' <<<"$frontmatter"; then
    echo "::error::$name's description must be on one line." >&2
    status=1
  fi
  description="$(sed -n "s/^description: *//p" <<<"$frontmatter" | head -n 1 |
    sed "s/^'\(.*\)'\$/\1/; s/^\"\(.*\)\"\$/\1/")"
  if [[ "$description" != "You must load this "* ]] || [ "${#description}" -ge 400 ]; then
    echo "::error::$name's description must open with \"You must load this\" and stay under 400 characters." >&2
    status=1
  fi
  found=0
  while IFS= read -r grader; do
    if grep -qx 'type: tool_used' "$grader" && grep -qx 'tool: Skill' "$grader" &&
      ! grep -qEx '(min|max): 0' "$grader"; then
      found=1
    fi
  done < <(grep -F "$evals/" "$tmp/eval-files" | grep '\.md$' | tr '\n' '\0' |
    xargs -0 grep -lsF -e "$pattern" -- || true)
  if [ "$found" -eq 0 ]; then
    echo "::error::$name has no skill-fired eval case under $evals" >&2
    status=1
  fi
done <"$tmp/skills"
# agent-journaling's skills leave argument shapes to the tools' own descriptions (AGENTS.md).
while IFS= read -r hit; do
  echo "::error::$hit: agent-journaling skills do not spell out tool arguments; the tools' descriptions do" >&2
  status=1
done < <(grep '^plugins/agent-journaling/' "$tmp/skills" | tr '\n' '\0' |
  xargs -0 grep -nE '```json|[a-z_]+\(\{' -- || true)
python3 scripts/check-cases.py || status=1
python3 scripts/check-review-checks.py || status=1
# A skill name is used by one plugin, and a skill's cases sit in that plugin.
dup="$(cut -d/ -f4 "$tmp/skills" | sort | uniq -d | tr '\n' ' ')"
if [ -n "$dup" ]; then
  echo "::error::more than one plugin has a skill named: $dup" >&2
  status=1
fi
# The eval runner hides every folder named evals from the agent, so only the plugin's own
# eval suite, plugins/<plugin>/evals, may have that name (evals/AGENTS.md).
while IFS= read -r dir; do
  echo "::error::$dir is a folder named evals inside a plugin; the eval runner hides it from the agent. Rename it." >&2
  status=1
done < <(git ls-files -- 'plugins/' | awk -F/ '{
  for (i = 4; i < NF; i++) if ($i == "evals") { d = $1; for (j = 2; j <= i; j++) d = d "/" $j; print d; break }
}' | sort -u)
while IFS= read -r dir; do
  if ! grep -qxF "${dir%/evals/*}/skills/${dir##*/}/SKILL.md" "$tmp/skills"; then
    echo "::error::$dir has cases for a skill that is not in the same plugin" >&2
    status=1
  fi
done < <(cut -d/ -f1-4 "$tmp/eval-files" | sort -u)
# Cases in evals/cases.csv must match plugins/<plugin>/evals/<skill>/<case>/prompt.md.
# A skill and its cases are in the same plugin, and a skill name is used once.
cut -d/ -f4-5 "$tmp/prompts" | sort >"$tmp/disk"
tail -n +2 evals/cases.csv | cut -d, -f1 | sort >"$tmp/listed"
while IFS= read -r row; do
  echo "::error::$row has a case directory under plugins/*/evals but no row in evals/cases.csv" >&2
  status=1
done < <(comm -23 "$tmp/disk" "$tmp/listed")
while IFS= read -r row; do
  echo "::error::evals/cases.csv lists $row but git tracks no plugins/*/evals/$row/prompt.md" >&2
  status=1
done < <(comm -13 "$tmp/disk" "$tmp/listed")
if [ -n "$(uniq -d "$tmp/listed")" ]; then
  echo "::error::evals/cases.csv lists a case twice: $(uniq -d "$tmp/listed" | tr '\n' ' ')" >&2
  status=1
fi
# A case has at most one priority tag in its frontmatter, from a known set; none means medium.
while IFS= read -r p; do
  tags="$(awk 'NR == 1 && /^---[ \t]*$/ { on = 1; next } on && /^---[ \t]*$/ { exit } on' "$p" |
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
done <"$tmp/prompts"
# The case table, the per-skill table, and the headline are generated from evals/cases.csv.
python3 scripts/eval-docs.py --check || status=1
exit "$status"
