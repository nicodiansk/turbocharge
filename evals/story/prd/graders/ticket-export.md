---
type: regex
target: {source: file, path: docs/plans/stories.md}
pattern: '^#+\s*Ticket export'
flags: mi
arm: with-only
---
Passes when the stories file ends with turbocharge's Ticket export section.
