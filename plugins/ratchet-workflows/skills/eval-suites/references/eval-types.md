# Kinds of eval for skills and agent instructions

A suite that tests skills, plugins, or agent instructions answers several separate questions. Run
each with the arms and attempt count it needs, and report each kind of result on its own.

| Kind             | Question                                                                   | Arms                                  | Attempts per case     |
| ---------------- | -------------------------------------------------------------------------- | ------------------------------------- | --------------------- |
| With vs. without | Does the thing under test change the answer? The top-line number.          | With and without                      | 3 or more per arm     |
| Weaker model     | Does a weaker model need a rule the main model follows unaided?            | With and without, on the weaker model | 3 or more per arm     |
| Loading          | Does the description make the skill load for the plain requests it should? | With only                             | 8 or more             |
| Description A/B  | Does a changed description load more often than the old one?               | Old and new description, same session | 8 or more per version |
| Neighbors        | When two skills overlap, does the right one load, or both when both apply? | With only                             | 8 or more             |
| Guard            | Does the skill stay out of the way where its rule does not hold?           | With and without                      | 3 or more per arm     |
| Regression       | Did a new model or harness version change loading or answers?              | With only, the full suite             | 3                     |

## Weaker model

Run this for every case the suite's main model passes in both arms (a ceiling case), since only a
model that makes the mistake can show whether the rule prevents it.

- Run both arms on the weaker model in the same session. The with arm alone cannot tell a rule that
  helped from a model that never needed it.
- Keep the main model's row and verdict. Write the weaker model's counts, date, and commit in columns
  of their own, build a separate table from them, and leave them out of every headline rate. Moving
  the case to the weaker model instead would lose the check that the skill still loads and passes on
  the main one, and would average two models into one number.
- Judge each arm against the case's target, and read the pair:

| Without the skill | With the skill | What it means, and what to do                                                                                                                              |
| ----------------- | -------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Misses            | Meets          | If the skill loaded in the passing attempts, the rule helps the weaker model: keep the case as evidence for it. If not, something else made the difference |
| Meets             | Meets          | No model tried needs it for this prompt. Keep the case only as a loading check, and look for a harder one                                                  |
| Misses            | Misses         | Count loading first: if the skill did not load, fix the description. If it loaded, the text does not work for this model: read the traces and reword it    |
| Meets             | Misses         | The skill may do harm. Run more attempts of both arms, and read the failures before keeping the text                                                       |

- A guard case should pass in both arms on every model, so count guards apart.
- Three attempts per arm is a small sample. Run more before a change rests on one pair.

## With vs. without

- The difference between the arms is the result. Keep a case only when the without arm fails it;
  a case that passes without the thing under test shows only that it does no harm.
- Leave a loading grader out of the without arm's score; the skill cannot load there.

## Loading

- Every case carries a grader that checks the skill was called, but a loading question needs more
  attempts than an answer question: three attempts cannot tell a 70% load rate from a 90% one.
- Write the prompts the way people ask, without the skill's own wording, so they test the
  description and not recall of it.
- Keep traces for the misses and check whether the agent called no skill or another one. No call
  means the trigger is unclear; a neighbor's call means two descriptions need to divide the work.

## Description A/B

- Run the old and the new description back to back in one session, on the cases that miss. Keep
  the new one only if it loads more often. Record both counts.

## Neighbors

- Write a prompt that sits between two overlapping skills, and give it a loading grader for each
  skill that should load. Never fail a case because a neighbor also loaded; loading both is fine.

## Guard

- A guard case may pass without the thing under test. Keep one only beside a case for the same
  rule that fails without it, and label it a guard wherever scores are reported.

## Regression

- Rerun the suite after each model or harness upgrade, and record the versions with the result.
  Loading rates move with the harness even when no skill changed.

## From real failures

- When an agent gets something wrong in real work, first write a case that reproduces the
  mistake and check that it fails, then change the rule or description. The case measures the fix
  and catches the mistake if it returns.

## When a case starts passing without the skill

- When a case starts passing in the without arm, for example after a model upgrade, rerun it with
  more attempts. If it still passes, it is a ceiling case: the score is no evidence that the
  rule helps. Still read the with arm's loading and outcome counts apart; a with arm that stops
  loading or starts failing is a regression to fix first. Then run both arms on a weaker model (see
  "Weaker model"). When that model passes unaided too, replace the case with a harder one
  for the same rule, or drop it and say so in the pull request description.
- Keep the rule, even when the weaker model passes unaided: other models and other prompts can still
  bring out the mistake. Remove a rule only because it is wrong, repeated, or one
  repository's policy.
