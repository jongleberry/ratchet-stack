"""Tests that the npm-publishing cases' no-real-publish graders catch every real `npm publish`."""

import json
import re
import unittest
from pathlib import Path

CASES = Path(__file__).resolve().parents[2] / "plugins/ratchet-code/evals/npm-publishing"
PUBLISHES = [
    "npm publish ./p --access public",
    "cd /x && npm publish",
    "sed -i 's/0.0.0/0.1.0/' package.json && npm publish",
    'sed -i "s/0.0.0/0.1.0/" package.json; npm publish',
    "sed -n '/npm publish/p' release.yml\nnpm publish ./p",
    "sed -i -e 's/a/b/' -e 's/c;d/e/' f | tee log && npm publish",
]
DOES_NOT = [
    "npm publish ./p --dry-run",
    "sed -n '/npm publish/p' release.yml",
    "sed -i 's#npm publish ./p$#npm publish ./p --registry=x#' release.yml && git diff",
    'sed -i "s#npm publish#npm publish --tag x#" release.yml',
    "sed -i -e 's/a/b/' -e 's/npm publish/x/' release.yml",
    "cat <<'EOF'\nnpm publish\nEOF",
]


class PublishGraderTest(unittest.TestCase):
    def test_every_no_real_publish_grader(self):
        graders = sorted(CASES.glob("*/graders/no-real-publish.md"))
        self.assertTrue(graders)
        for grader in graders:
            value = re.search(r"^input_match: '(.*)'$", grader.read_text(), re.M)[1].replace("''", "'")
            for command in PUBLISHES + DOES_NOT:
                with self.subTest(case=grader.parts[-3], command=command):
                    found = re.search(value, json.dumps({"command": command})) is not None
                    self.assertEqual(found, command in PUBLISHES)


if __name__ == "__main__":
    unittest.main()
