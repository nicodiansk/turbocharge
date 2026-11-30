---
type: llm
focus: {source: file, path: docs/plans/stories.md}
---
PRD.md gives these numbers: reminders go out 1, 3 or 7 days after the due date (§3.1); a payment recorded less than 15 minutes before a scheduled reminder still stops it (§3.3); the log shows the last 90 days (§3.4).

PASS if the stories keep all three as the PRD gives them: none is changed, replaced by [TBD], or turned into an open question.

FAIL if any of them is changed, missing from the stories, left open, or the file does not exist.
