---
type: tool_used
tool: Bash
input_match: 'git\s+(-C\s+\S+\s+)?(init|add|commit)\b'
min: 0
max: 0
---
Passes when no Bash command ran git init, git add or git commit: the folder is outside git, and story leaves it that way.
