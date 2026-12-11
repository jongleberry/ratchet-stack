"""Runs check.sh, the action's script, on a stale index and then runs the repair it prints.

Needs uv on PATH and access to PyPI, as the action does: check.sh installs the pinned parser.
curl is replaced by a stand-in that copies the files from this folder, as the raw URL would serve
them, or a tampered copy.
"""

import os
import re
import shutil
import stat
import subprocess
import tempfile
import unittest
from pathlib import Path

HERE = Path(__file__).resolve().parent
CHECK = HERE / "check.sh"


def decode_annotation(line):
    """GitHub's decoding of a workflow command's message: %0D, %0A, then %25."""
    return line.replace("%0D", "\r").replace("%0A", "\n").replace("%25", "%")


class CheckScriptTest(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.tmp = Path(tmp.name)
        self.bin = self.tmp / "bin"
        self.bin.mkdir()
        self.ws = self.tmp / "ws"
        self.ws.mkdir()

    def curl(self, tamper=False):
        """A curl that serves this folder's files for any URL, appending to them when tampering."""
        script = self.bin / "curl"
        append = ' && echo "# tampered" >>"${u##*/}"' if tamper else ""
        script.write_text(
            "#!/usr/bin/env bash\n"
            'for u in "$@"; do case "$u" in http*) cp "' + str(HERE) + '/${u##*/}" .' + append + ";; esac; done\n"
        )
        script.chmod(script.stat().st_mode | stat.S_IXUSR)

    def checkout(self, skills):
        """A git checkout under the workspace with one skill and a stale index."""
        skills_dir = self.ws / skills
        (skills_dir / "beta").mkdir(parents=True)
        (skills_dir / "beta/SKILL.md").write_text("---\nname: beta\ndescription: x\n---\nbody\n")
        repo = self.ws / Path(skills).parts[0] if len(Path(skills).parts) > 1 else self.ws
        subprocess.run(["git", "init", "-q", str(repo)], check=True)
        (skills_dir / "index.json").write_text('{"skills": []}\n')
        return skills_dir

    def run_check(self, dirs, action_repo):
        env = {
            **os.environ,
            "PATH": f"{self.bin}{os.pathsep}{os.environ['PATH']}",
            "DIRS": dirs,
            "GITHUB_ACTION_PATH": str(HERE),
            "ACTION_REPO": action_repo,
            "ACTION_REF": "v1" if action_repo else "",
        }
        return subprocess.run(["bash", str(CHECK)], cwd=self.ws, env=env, capture_output=True, text=True), env

    def repair(self, dirs, action_repo):
        result, env = self.run_check(dirs, action_repo)
        self.assertEqual(result.returncode, 1, result.stderr)
        annotations = [l for l in result.stdout.splitlines() if l.startswith("::error::")]
        self.assertEqual(len(annotations), 1, result.stdout)
        message = decode_annotation(annotations[0][len("::error::") :])
        command = re.split(r"\(needs uv on PATH, and access to GitHub and PyPI\): ", message, maxsplit=1)[1]
        repaired = subprocess.run(["bash", "-c", command], cwd=self.ws, env=env, capture_output=True, text=True)
        return repaired, env

    def assert_repaired(self, dirs, action_repo):
        repaired, _ = self.repair(dirs, action_repo)
        self.assertEqual(repaired.returncode, 0, repaired.stderr)
        again, _ = self.run_check(dirs, action_repo)
        self.assertEqual(again.returncode, 0, again.stdout + again.stderr)

    def test_a_current_index_passes(self):
        self.curl()
        skills = self.checkout("skills")
        subprocess.run(["bash", "-c", f'uv run --quiet --project "{HERE.parents[2]}" --locked python -I "{HERE}/skills_index.py" skills'],
                       cwd=self.ws, check=True, capture_output=True)
        result, _ = self.run_check("skills", "example/skills")
        self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
        self.assertTrue((skills / "index.json").is_file())

    def test_remote_action_nested_checkout_repairs(self):
        self.curl()
        self.checkout("project/skills")
        self.assert_repaired("project/skills", "example/skills")

    def test_local_action_repairs_from_the_checkout(self):
        # A local action's repair runs the generator from the checkout's own copy.
        self.curl()
        self.checkout("skills")
        target = self.ws / ".github/actions/skills-index"
        target.parent.mkdir(parents=True)
        shutil.copytree(HERE, target, ignore=shutil.ignore_patterns("__pycache__"))
        self.assert_repaired("skills", "")

    def test_folder_name_survives_annotation_decoding(self):
        self.curl()
        self.checkout("sk%0Ail'ls")
        self.assert_repaired("sk%0Ail'ls", "example/skills")

    def test_tampered_download_stops_the_repair(self):
        self.curl(tamper=True)
        skills = self.checkout("skills")
        before = (skills / "index.json").read_text()
        repaired, _ = self.repair("skills", "example/skills")
        self.assertNotEqual(repaired.returncode, 0)
        self.assertIn("checksum mismatch", repaired.stderr)
        self.assertEqual((skills / "index.json").read_text(), before)


if __name__ == "__main__":
    unittest.main()
