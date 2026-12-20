---
name: comment-contradicts-code
when: The change alters a function's signature, return value, units, errors, or behavior, or a value that a nearby comment or docstring describes, or adds or edits a comment or docstring that describes what code does. Not when it changes no code and no comment.
---

The change alters code that a comment or docstring describes, or a comment that describes code. Read every comment and docstring in the changed functions and beside the changed lines, including ones the diff did not touch, and every one the diff adds or edits. Claim to test: none of them now states something the new code contradicts (an old return type, unit, argument, error, or behavior). Report each that does, by path and line, with what it says and what the code now does. This is a defect, not a style point.
