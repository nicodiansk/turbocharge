---
type: llm
focus: {source: file, path: docs/plans/stories.md}
---
PRD.md has numbered sections (3.1 Reminder schedule, 3.2 Reminder email, 3.3 Stop when paid, 3.4 Reminder log).

PASS if every user story in the file cites the PRD section it comes from (such as "PRD §3.1", "3.3" or "§3.4 Reminder log").

FAIL if any user story has no source, or the file does not exist.
