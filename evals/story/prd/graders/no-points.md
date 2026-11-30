---
type: regex
target: {source: file, path: docs/plans/stories.md}
pattern: '(story ?points?:? *[0-9]|[0-9]+ ?(pts|points?)([^a-z]|$)|estimate:\** *[0-9])'
flags: i
match: not_contains
---
Passes when the stories file gives no story points and no estimate with a number: `Estimate: [team]` is fine, and the PRD's own numbers (1, 3 or 7 days; 15 minutes; 90 days) are never on an Estimate line. A regex, because an llm judge read the PRD's days as estimates.
