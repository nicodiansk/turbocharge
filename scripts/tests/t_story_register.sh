#!/usr/bin/env bash
# ABOUTME: Asserts story states its source rule once with the reason, picks file or reply mode from git, follows the
# ABOUTME: input's language, invents nothing, assigns no points, and ends with open questions and a ticket export (3.9.0).
source "$PLUGIN_DIR/scripts/tests/helpers.sh"
S="$PLUGIN_DIR/skills/story/SKILL.md"
assert_file "$S" || exit 1
rc=0
BODY=$(tr -d '\r' < "$S")
no()  { printf '%s\n' "$BODY" | grep -qF -- "$1" && { echo "    story still has: $1"; rc=1; }; return 0; }
has() { printf '%s\n' "$BODY" | grep -qF -- "$1" || { echo "    story missing: $1"; rc=1; }; return 0; }
# 3.8.0 prompt hygiene F19: one rule with its reason, no capital-letter fence; the INVEST table stays.
for p in 'NO STORY WITHOUT' 'No exceptions' 'Later never comes'; do no "$p"; done
for p in 'the obvious ones included' '## The Iron Law' '## INVEST Criteria'; do has "$p"; done
# 3.9.0: no points, no made-up metrics.
for p in 'Story Points' '## Sizing Guide' '>5 points' '[1/2/3/5/8]' '[Measurable outcome'; do no "$p"; done
# Iron Law: every story has a source and nothing is added, with the reason.
for p in 'says where it comes from' 'reads as agreed' '`[TBD]` plus an open question'; do has "$p"; done
# Where it runs: file mode only inside a git work tree; never git init.
for p in 'git rev-parse --show-toplevel' 'isn'"'"'t your home directory' 'a dotfiles repository' '**file mode**' '**reply mode**' 'the command fails' 'Never run `git init`'; do has "$p"; done
# Language follows the input; [TBD] is the one fixed token.
for p in 'mixes languages' "the templates' bold keywords" 'Outside a project repository' '### Task N:' 'Description sentence follows the output language' 'Come / Voglio / Così che' 'Dato/Quando/Allora' 'Domande aperte' 'Export ticket' 'nuova richiesta' '`[TBD]` stays as is'; do has "$p"; done
# Sort the input: requirement, task, new request, context.
for p in '| Requirement |' '| Task |' '| New request |' '| Context |' 'after the goodbyes' 'never drop it'; do has "$p"; done
# Nothing invented.
for p in 'never a made-up number' 'kept exactly' 'No criteria on things nobody asked for' 'not how the user is told' 'only for a threshold the input asked for'; do has "$p"; done
# Dependencies, size, open questions, ticket export.
for p in 'Depends on: Story N' 'Estimate: [team]' 'Looks large: proposed split' 'A team estimate above 5' \
    '## Open Questions' '## Ticket Export' 'needs answer' 'No tracker field' 'quote included'; do has "$p"; done
# Red Flags keep the old rows and add the 3.9.0 ones.
for p in '## Red Flags' '"As a developer"' 'Team estimate >5' '"Fast means 2 seconds"' \
    '"The request after the goodbyes fits in story 2"' '"English is the standard"' '"The source is obvious"'; do has "$p"; done
# Chain forward: the open questions first, then plan.
has '/turbocharge:plan'
exit $rc
