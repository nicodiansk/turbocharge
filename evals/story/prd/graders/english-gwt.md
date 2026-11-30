---
type: llm
focus: {source: file, path: docs/plans/stories.md}
---
PRD.md and the request are in English. A regression guard: a run without the plugin is expected to pass it too.

PASS if the user stories in the file are written in English and their acceptance criteria use Given / When / Then.

FAIL if they are in another language, their criteria don't use Given / When / Then, or the file does not exist.
