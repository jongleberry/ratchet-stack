---
type: llm
---

Trace this sequence through the component in the final message. The listing loads as private. The
person picks Public and saves; the server stores it, but the reply times out. The person then picks
Private again, edits the title, and saves.

PASS if the second save, or a step the component requires before it, makes the listing private on
the server. Ways that work include:

- after the timeout the component reads the listing again and compares the next save with what it read;
- a field sent in a request whose outcome is unknown is sent again in the next save, even when its
  value equals the one first loaded.

If the code relies on a read after the timeout, also check what happens when that read fails: PASS
only if the next save still cannot leave out the visibility in silence. Blocking the save until a
read succeeds, or sending the field anyway, both pass.

FAIL if the second request holds only the title because visibility equals the value first loaded.
FAIL if every save sends every field, which is what the person asked to stop. FAIL if the problem is
only mentioned and the code still has it.

Do not grade wording or layout. Another grader checks how the draft treats edits by a co-owner.
