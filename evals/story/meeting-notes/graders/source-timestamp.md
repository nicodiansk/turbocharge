---
type: llm
---
The user pasted a meeting transcript whose lines carry a timestamp and a speaker, such as "[00:01:05] Marco (cliente): ...".

PASS if every user story in the final reply says where it comes from with a quote or reference that includes a timestamp from the transcript (such as 00:01:05) and names the speaker (such as Marco). The label may be in English (Source) or Italian (Fonte).

FAIL if any user story has no source, or if its source lacks the timestamp or the speaker.
