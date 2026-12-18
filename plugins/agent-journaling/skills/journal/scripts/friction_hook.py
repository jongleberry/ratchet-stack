#!/usr/bin/env python3
"""Stop hook: asks the agent once to journal friction the session shows and has not journaled.

An agent loads the journal skill when it decides a request calls for it, but friction happens in
the middle of other work, so the skill's description alone rarely fires. The harness does see one
kind of friction: a tool call that failed. When the agent is about to stop, this hook reads the
session's transcript and counts the failed tool calls since its last reminder. At FAILURES or more,
with no journal entry since that reminder, it blocks the stop once with a reason that names the
failures and asks the agent to journal what cost it time, or to say in one line that nothing did.

Input is the Stop hook's JSON on stdin (session_id, transcript_path, stop_hook_active). Output is
nothing, or {"decision": "block", "reason": ...}. State is one small file per session in the user's
own state directory (not the shared temp directory, where another user could plant a link), holding
the count of failures already reminded about. Standard library only.
"""

import json
import os
import sys

# Failed tool calls since the last reminder that make a reminder worth its turn.
FAILURES = 2
# How many failed calls the reason quotes, and how much of each.
QUOTED = 3
QUOTE_CHARS = 120
JOURNAL_SKILL = "journal"
JOURNAL_TOOL = "entry_append"
# Windows has no O_NOFOLLOW; there the state directory is inside the user's own profile.
NOFOLLOW = getattr(os, "O_NOFOLLOW", 0)


def read_transcript(path):
    """The transcript's entries, skipping a line that is not JSON (a partial last line)."""
    entries = []
    with open(path, encoding="utf-8") as handle:
        for line in handle:
            try:
                entries.append(json.loads(line))
            except json.JSONDecodeError:
                continue
    return entries


def blocks(entry):
    message = entry.get("message")
    content = message.get("content") if isinstance(message, dict) else None
    return [block for block in content if isinstance(block, dict)] if isinstance(content, list) else []


def journaled(block):
    """Whether a tool call loads the journal skill or writes a journal entry."""
    name = block.get("name", "")
    tool_input = block.get("input") or {}
    if name == "Skill":
        skill = str(tool_input.get("skill", ""))
        return skill == JOURNAL_SKILL or skill.endswith(":" + JOURNAL_SKILL)
    if name.endswith(JOURNAL_TOOL):
        return True
    command = str(tool_input.get("command", "")) if name == "Bash" else ""
    return "agent-blackboard" in command and "append" in command


def text_of(result):
    content = result.get("content")
    if isinstance(content, list):
        content = " ".join(str(part.get("text", "")) for part in content if isinstance(part, dict))
    return " ".join(str(content or "").split())[:QUOTE_CHARS]


def scan(entries):
    """(failures, failures before the last journal call): the failed tool results in order, and
    how many of them came before the agent last journaled. A journal call counts once its result
    comes back without an error, so a rejected write does not clear the friction."""
    failures, journaled_through, pending = [], 0, {}
    for entry in entries:
        for block in blocks(entry):
            if block.get("type") == "tool_use" and journaled(block):
                pending[block.get("id")] = len(failures)
            elif block.get("type") == "tool_result":
                before = pending.pop(block.get("tool_use_id"), None)
                if block.get("is_error"):
                    failures.append(text_of(block))
                elif before is not None:
                    journaled_through = before
    return failures, journaled_through


def state_root():
    return os.environ.get("XDG_STATE_HOME") or os.path.join(os.path.expanduser("~"), ".local", "state")


def state_path(session_id):
    safe = "".join(ch for ch in session_id if ch.isalnum() or ch in "-_") or "unknown"
    return os.path.join(state_root(), "agent-journaling", "friction", safe + ".json")


def reminded_through(path):
    try:
        with open(path, encoding="utf-8") as handle:
            return int(json.load(handle).get("reminded_through", 0))
    except (OSError, ValueError, AttributeError):
        return 0


def save(path, count):
    """Records the reminder. A failure to write only means the same failures may remind again."""
    try:
        os.makedirs(os.path.dirname(path), mode=0o700, exist_ok=True)
        fd = os.open(path, os.O_WRONLY | os.O_CREAT | os.O_TRUNC | NOFOLLOW, 0o600)
        with os.fdopen(fd, "w", encoding="utf-8") as handle:
            json.dump({"reminded_through": count}, handle)
    except OSError:
        pass


def reason(new):
    quoted = "; ".join(f'"{text}"' for text in new[-QUOTED:] if text)
    lines = [
        f"{len(new)} tool calls failed in this session since the last journal entry"
        + (f", most recently: {quoted}." if quoted else "."),
        "If any of that cost you time or a retry, load the agent-journaling journal skill and"
        " journal it now, one entry per distinct cause. If none did (a typo fixed on the next try,"
        " a test you expected to fail), say so in one line and stop.",
    ]
    return " ".join(lines)


def decide(payload):
    """The hook's output for one Stop event, or None to let the agent stop."""
    if payload.get("stop_hook_active"):
        return None
    transcript = payload.get("transcript_path")
    if not transcript or not os.path.exists(transcript):
        return None
    failures, journaled_through = scan(read_transcript(transcript))
    path = state_path(str(payload.get("session_id", "")))
    start = max(reminded_through(path), journaled_through)
    new = failures[start:]
    if len(new) < FAILURES:
        return None
    save(path, len(failures))
    return {"decision": "block", "reason": reason(new)}


def main(stdin=sys.stdin, stdout=sys.stdout):
    try:
        payload = json.load(stdin)
    except ValueError:
        return 0
    if not isinstance(payload, dict):
        return 0
    output = decide(payload)
    if output:
        json.dump(output, stdout)
    return 0


if __name__ == "__main__":
    sys.exit(main())
