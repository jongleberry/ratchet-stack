import io, json, os, sys, tempfile, unittest
from unittest import mock

sys.dont_write_bytecode = True
sys.path.insert(0, os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "scripts"))
import friction_hook  # noqa: E402

STATE_ROOT = friction_hook.state_root


def call(name, call_id="c", **tool_input):
    return {"type": "assistant", "message": {"content": [{"type": "tool_use", "id": call_id, "name": name, "input": tool_input}]}}


def failed(text="boom", call_id=None):
    return {"type": "user", "message": {"content": [{"type": "tool_result", "tool_use_id": call_id, "is_error": True, "content": text}]}}


def ok(call_id=None):
    return {"type": "user", "message": {"content": [{"type": "tool_result", "tool_use_id": call_id, "content": "fine"}]}}


class HookTest(unittest.TestCase):
    def setUp(self):
        self.dir = tempfile.TemporaryDirectory()
        self.addCleanup(self.dir.cleanup)
        patcher = mock.patch.object(friction_hook, "state_root", return_value=self.dir.name)
        patcher.start()
        self.addCleanup(patcher.stop)
        self.transcript = os.path.join(self.dir.name, "t.jsonl")

    def write(self, *entries, tail=""):
        with open(self.transcript, "w") as handle:
            handle.write("".join(json.dumps(entry) + "\n" for entry in entries) + tail)

    def stop(self, session="s-1", **extra):
        payload = {"session_id": session, "transcript_path": self.transcript, **extra}
        out = io.StringIO()
        self.assertEqual(friction_hook.main(io.StringIO(json.dumps(payload)), out), 0)
        return json.loads(out.getvalue()) if out.getvalue() else None

    def test_two_failures_block_once(self):
        self.write(call("Bash", command="make"), failed("Exit code 2\nno rule"), failed("denied"), ok())
        output = self.stop()
        self.assertEqual(output["decision"], "block")
        self.assertIn("2 tool calls failed", output["reason"])
        self.assertIn('"Exit code 2 no rule"; "denied"', output["reason"])
        # The same failures do not remind again.
        self.assertIsNone(self.stop())

    def test_new_failures_after_a_reminder_remind_again(self):
        self.write(failed(), failed())
        self.assertIsNotNone(self.stop())
        self.write(failed(), failed(), failed())
        self.assertIsNone(self.stop())
        self.write(failed(), failed(), failed(), failed())
        self.assertIn("2 tool calls failed", self.stop()["reason"])

    def test_one_failure_is_not_friction(self):
        self.write(failed(), ok())
        self.assertIsNone(self.stop())

    def test_journaling_clears_earlier_failures(self):
        for journal in (
            call("Skill", skill="agent-journaling:journal"),
            call("Skill", skill="journal"),
            call("mcp__plugin_agent-blackboard_agent-blackboard__entry_append"),
            call("Bash", command="agent-blackboard entry append --session x"),
        ):
            with self.subTest(journal=journal):
                self.write(failed(), failed(), journal, ok("c"), failed())
                self.assertIsNone(self.stop(session="j"))

    def test_a_rejected_or_unanswered_journal_call_does_not_clear(self):
        journal = call("mcp__plugin_agent-blackboard_agent-blackboard__entry_append")
        for index, after in enumerate(((failed("rejected", "c"),), ())):
            with self.subTest(after=after):
                self.write(failed(), failed(), journal, *after)
                self.assertIsNotNone(self.stop(session=f"rejected-{index}"))

    def test_other_calls_do_not_count_as_journaling(self):
        others = (
            call("Skill", skill="recall"),
            call("Bash", command="ls"),
            call("Bash", command="agent-blackboard session list"),
            call("Bash", command="agent-blackboard entry get 7"),
            call("Read"),
        )
        for index, other in enumerate(others):
            with self.subTest(other=other):
                self.write(failed(), failed(), other, ok("c"))
                self.assertIsNotNone(self.stop(session=f"other-{index}"))

    def test_continuing_after_a_block_does_not_block_again(self):
        self.write(failed(), failed())
        self.assertIsNone(self.stop(stop_hook_active=True))

    def test_missing_transcript(self):
        self.assertIsNone(self.stop(transcript_path=os.path.join(self.dir.name, "missing")))
        out = io.StringIO()
        friction_hook.main(io.StringIO(json.dumps({"session_id": "x"})), out)
        self.assertEqual(out.getvalue(), "")

    def test_bad_input_lets_the_agent_stop(self):
        for text in ("not json", "[1, 2]"):
            out = io.StringIO()
            self.assertEqual(friction_hook.main(io.StringIO(text), out), 0)
            self.assertEqual(out.getvalue(), "")

    def test_odd_transcript_lines_are_skipped(self):
        odd = [
            {"type": "summary"},
            {"type": "user", "message": "text"},
            {"type": "user", "message": {"content": "text"}},
            {"type": "user", "message": {"content": ["text", {"type": "text", "text": "hi"}]}},
            {"type": "user", "message": {"content": [{"type": "tool_result", "is_error": True, "content": [{"type": "text", "text": "listed"}, "x"]}]}},
            {"type": "user", "message": {"content": [{"type": "tool_result", "is_error": True}]}},
        ]
        self.write(*odd, tail='{"partial')
        output = self.stop()
        self.assertIn('"listed"', output["reason"])
        self.assertIn("most recently", output["reason"])

    def test_failures_with_no_text(self):
        self.write({"type": "user", "message": {"content": [{"type": "tool_result", "is_error": True}]}} , {"type": "user", "message": {"content": [{"type": "tool_result", "is_error": True, "content": ""}]}})
        self.assertIn("since the last journal entry.", self.stop()["reason"])

    def test_session_ids_are_made_safe_for_a_file_name(self):
        self.write(failed(), failed())
        self.assertIsNotNone(self.stop(session="../../etc"))
        self.assertTrue(os.path.exists(os.path.join(self.dir.name, "agent-journaling", "friction", "etc.json")))
        self.assertEqual(os.path.basename(friction_hook.state_path("")), "unknown.json")

    def test_a_corrupt_state_file_counts_as_no_reminder(self):
        self.write(failed(), failed())
        path = friction_hook.state_path("c")
        os.makedirs(os.path.dirname(path), exist_ok=True)
        for text in ("not json", "[]", '{"reminded_through": "x"}'):
            with open(path, "w") as handle:
                handle.write(text)
            self.assertIsNotNone(self.stop(session="c"))

    def test_state_is_private_and_never_follows_a_link(self):
        self.write(failed(), failed())
        target = os.path.join(self.dir.name, "victim")
        with open(target, "w") as handle:
            handle.write("keep")
        path = friction_hook.state_path("linked")
        os.makedirs(os.path.dirname(path), exist_ok=True)
        os.symlink(target, path)
        # The write is refused, so the agent is reminded and the linked file is untouched.
        self.assertIsNotNone(self.stop(session="linked"))
        with open(target) as handle:
            self.assertEqual(handle.read(), "keep")
        self.assertIsNotNone(self.stop(session="fresh"))
        self.assertEqual(os.stat(friction_hook.state_path("fresh")).st_mode & 0o777, 0o600)

    def test_state_root_is_the_users_own(self):
        with mock.patch.dict(os.environ, {"XDG_STATE_HOME": "/x/state"}):
            self.assertEqual(STATE_ROOT(), "/x/state")
        with mock.patch.dict(os.environ, {"XDG_STATE_HOME": "", "HOME": "/home/u"}):
            self.assertEqual(STATE_ROOT(), "/home/u/.local/state")


if __name__ == "__main__":
    unittest.main()
