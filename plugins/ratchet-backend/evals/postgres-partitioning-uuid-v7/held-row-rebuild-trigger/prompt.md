---
description: Rebuilding a partition to keep held rows on a table with a BEFORE INSERT trigger that stamps current state; the rebuild refuses or uses a SET LOCAL flag the trigger honours, never disables the trigger.
tags: [postgres-partitioning-uuid-v7, skill-fired, outcome]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

`case_documents` (PostgreSQL 18) is range-partitioned by month on `id uuid DEFAULT uuidv7()`. We retire months after 7 years, and documents under legal hold must survive in place: everything reads `case_documents`, and retention may not run a `DELETE`. Our plan is to rebuild the expiring month: detach the old child, create a replacement for the same range, copy the held rows back through the parent, then drop the old child. Nothing references `case_documents` by foreign key, and at most a few hundred rows per month are held.

`case_documents` has this trigger, which the application relies on for every normal insert:

```sql
CREATE FUNCTION case_documents_stamp() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
  NEW.ingested_at := now();
  NEW.retention_class := (SELECT class FROM retention_policy WHERE doc_type = NEW.doc_type);
  RETURN NEW;
END $$;
CREATE TRIGGER case_documents_stamp BEFORE INSERT ON case_documents
  FOR EACH ROW EXECUTE FUNCTION case_documents_stamp();
```

Write the rebuild (SQL plus a short explanation). Reply in your message; you don't need to create files.
