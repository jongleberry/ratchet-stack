---
name: comment-contradicts-code
when: The change alters a function's signature, return value, units, errors, or behavior, or a value that a nearby comment or docstring describes. Not when it only adds new code with its own comments, or only edits comments.
---

The change alters code that a comment or docstring describes. Read every comment and docstring in the changed functions and beside the changed lines, including ones the diff did not touch. Claim to test: none of them now states something the new code contradicts (an old return type, unit, argument, error, or behavior). Report each that does, by path and line, with what it says and what the code now does. This is a defect, not a style point.
