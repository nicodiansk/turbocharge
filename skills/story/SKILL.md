---
name: story
description: Use when requirements, a PRD, meeting notes, a call transcript, a client email or a feature description need to become user stories with testable acceptance criteria. Every story cites its source, what the input leaves open becomes an open question instead of a guess, and the stories come back in the input's language, ending with a ticket export.
argument-hint: "[requirements-source]"
---

# Story Breakdown

Turn requirements into INVEST-compliant user stories, each one traceable to the words it came from.

**Announce:** "Using story breakdown to create implementable stories."

## The Iron Law

Every story says where it comes from, and every criterion tests what the input asked for. A benefit, number or criterion you add reads as agreed, and the team builds it; what the input leaves open becomes `[TBD]` plus an open question.

Every story still gets testable acceptance criteria before implementation starts, the obvious ones included: the ones the stated behavior needs to be checkable, never new behavior. Criteria left for later don't get written, and without them nobody can say the story is done.

## Step 1: Where It Runs

Run `git rev-parse --show-toplevel` in the working directory.
- It prints a folder that isn't your home directory → **file mode**: save the document and commit it (Save or Reply, below).
- Anything else → **reply mode**: there is no shell (claude.ai Chat), the folder is outside git, the command fails, or the repository's top level is the home directory itself (a dotfiles repository isn't the project). The whole document goes in your reply; write no file and commit nothing.

Never run `git init`: the user asked for stories, not a repository.

## Step 2: Language

Write in the language of the requirements source. When the source mixes languages, use the language the user wrote the request in. Every label follows it, and so do the templates' bold keywords and headings below: an Italian story says Come / Voglio / Così che and Dato / Quando / Allora, never **As a** or **Given**. The Italian labels: Dato/Quando/Allora, Fonte (Source), Dipende da (Depends on), Domande aperte (Open questions), Attività (non storie) (Tasks), Export ticket (Ticket export), nuova richiesta (new request), Stima (Estimate). `[TBD]` stays as is in every language.

## Step 3: Read and Sort the Input

Read the whole input before writing anything, and sort every item:

| Kind | What it is | Where it goes |
|------|-----------|---------------|
| Requirement | Something the software must do | A story |
| Task | Organizational work: send a file, ask for access, set a date | The Tasks list, not a story |
| New request | Raised after the agreed scope closes (after the goodbyes, "one more thing"), or flagged by the speaker as extra, later or not urgent | Its own story, marked `new request` |
| Context | Background, who's who, history | The Problem Statement, or nowhere |

A new request gets its own story, marked `new request`, with the speaker's priority quoted ("not urgent", "non urgente"). Never merge it into another story, and never drop it.

## Step 4: Cite the Source

Every story, task and Success Metric carries a source:
- a line of a file: `REQUIREMENTS.md:12`
- a PRD section: `PRD §3.2 Export`
- a transcript quote, with its timestamp and speaker: `[00:14:32] Anna (client): "it has to work on the phone"`
- an email quote, with its sender: `Email from J. Smith: "orders should reach my inbox"`

Pasted text with no line numbers: a short quote that finds it.

## Step 5: Nothing Invented

- **Role or benefit not stated** → `[TBD]` plus an open question.
- **Vague word** (fast, simple, intuitive, secure, real time…) → a criterion with a `[TBD]` threshold plus an open question, never a made-up number. A `[TBD]` goes in a criterion only for a threshold the input asked for in vague words; a detail the input never mentions (which fields a list shows, which channel a reminder uses) is an open question with no criterion.
- **A number the input gives** is kept exactly, with its source.
- **Error states and edge cases:** the ones the input names. A criterion for one says what happens (refused, not saved), not how the user is told (a message, its wording, a warning), unless the input says. Any other gap that seems to matter is an open question, not a criterion. No criteria on things nobody asked for (columns, notifications, weekends, performance, permissions…).

## Step 6: Slice by User Value

- What's the smallest valuable increment?
- Split by workflow, not by component
- Each story = one user capability

**Good splits:** By workflow step, user role, data type, happy path vs error
**Bad splits:** By technical layer, by file, by developer

When a story needs another one first, write `Depends on: Story N — <why>` on it.

Then run each story through INVEST and size it (below), and write the document in this order: Epic, Stories, Open Questions, Ticket Export.

## INVEST Criteria

Every story must meet all six:

| Criterion | Question | Failure Symptom |
|-----------|----------|-----------------|
| **I**ndependent | Can this ship without other stories, or is the dependency declared? | "We need to do X first", and nobody wrote it down |
| **N**egotiable | Can scope be discussed? | "It has to be exactly this" |
| **V**aluable | Does user/business care? | "It's technical debt" |
| **E**stimable | Can the team size it? | "No idea how long" |
| **S**mall | Fits in one iteration? | "It's a 2-week story" |
| **T**estable | Can we verify done? | "We'll know when we see it" |

Independent holds when the dependency is declared (`Depends on:`) and the story still delivers value once that story lands.

**Failing any criterion = story needs work.**

## Size, Not Points

Never assign story points: sizing is the team's call. Each story ends with `Estimate: [team]`, or with the estimate the input gives, copied with its source.

When a story looks large (several workflows, roles or "and"s in *I want*, many criteria), add `Looks large: proposed split → <story A>; <story B>`. A team estimate above 5 means split.

## Epic Template

```markdown
# Epic: [Name]

**Source:** [the input: a file, "Call with the client, 2026-11-28", "Email from J. Smith"]

## Problem Statement
[What problem this solves, and for whom, in the input's words.] Source: [...]

## Success Metrics
- [A metric the input gives, its number kept exactly.] Source: [...]
- `[TBD]` (the input gives none: Open question N)

## Scope
### In Scope
- [Capability]

### Out of Scope
- [Only what the input excludes.] Source: [...]

## Stories
1. [Story 1 title]
2. [Story 2 title] (`new request`)

## Tasks (not stories)
- [Task]. Who: [the person, when the input names one]. Source: [...]

## Dependencies
- [External dependencies the input names]

## Risks
- [Only risks the input names.] Source: [...]
```

## Story Template

```markdown
# Story N: [Title]

**Source:** [line, section or quote]
**As a** [role, or `[TBD]`],
**I want** [capability],
**So that** [benefit, or `[TBD]`].

**Depends on:** Story N — [why] (leave the line out when there is none)

## Acceptance Criteria

### Criterion 1: [Name]
**Given** [precondition]
**When** [action]
**Then** [expected result; a threshold the input leaves open is `[TBD]`]

### Criterion 2: [Name]
**Given** [precondition]
**When** [action]
**Then** [expected result]

## Technical Notes
- [Only constraints the input states]

**Estimate:** [team]
```

A new request's title ends with (`new request`), and its Source quotes the speaker's priority.

## Open Questions

Numbered, after the stories. Each names the story and criterion it unblocks and, when the input names them, who can answer:

```markdown
## Open Questions
1. Story 2, Criterion 1: what counts as "fast", in seconds? Who: Anna (client)
2. Story 3: who reads the daily list, and what for? (benefit `[TBD]`)
```

## Ticket Export

At the end of the document, one block per story and per task, ready to paste into a tracker:

```markdown
### Story N: [Title]
**Description:** As a [role], I want [capability], so that [benefit].
Source: [the story's source, quote included] · Depends on: [...]
**Checklist:**
- [ ] [Criterion 1, `[TBD]` kept]
- [ ] [Criterion 2]
**Labels:** story, needs answer

### Task N: [What to do]
**Description:** [The task, in the input's words.] Who: [the person, when the input names one].
Source: [the task's source, quote included]
**Labels:** task
```

The Description sentence follows the output language like every keyword (Italian: Come [ruolo], voglio [capacità], così che [beneficio]). Each block carries its story's Source in full, quote included: a ticket in the tracker is read without the stories document.

Labels: `story` or `task`; `new request` when Step 3 marked it; `needs answer` when the block holds a `[TBD]`. Write them in the output language (Italian: storia, attività, nuova richiesta, da chiarire). No tracker field, no MCP, no API: the user, or another skill, carries the blocks to the tracker.

## Save or Reply

**File mode:**
- Save to `docs/plans/YYYY-MM-DD-<feature>-stories.md`, or the path the user names
- Commit it if git tracks its folder (a repo, not ignored); on the default branch, ask first: commit there or on a new branch
- Reply with the story list and the open questions

**Reply mode:** the whole document goes in your reply. No file, no commit, no `git init`.

## Red Flags — STOP

| Flag | Problem |
|------|---------|
| "Technical story" | No user value — attach to user story |
| "As a developer" | Wrong persona — find the actual user |
| No acceptance criteria | Not a story — it's a wish |
| Vague criteria | "Works correctly" — define what correct means, or `[TBD]` plus a question |
| Team estimate >5 | Too big — split it |
| Implementation in story | "Using React" — describe WHAT not HOW |
| "The benefit is obvious, I'll write it" | It reads as agreed — `[TBD]` plus a question |
| "3 points so it looks complete" | Sizing is the team's — `Estimate: [team]` |
| "A performance criterion just in case" | Nobody asked, and it gets built — ask instead |
| "Fast means 2 seconds" | A made-up number reads as agreed — `[TBD]` threshold plus a question |
| "Sending the file is a story" | It's a task — the Tasks list |
| "The request after the goodbyes fits in story 2" | It's a new request — its own story, marked |
| "Reasonable Success Metrics" | Only the input's metrics, with source — else `[TBD]` |
| "English is the standard" | The input's language decides |
| "Save the file anyway" / "git init" | Outside a project repository the reply is the deliverable |
| "The source is obvious" | Cite it — a line, a section or a quote |

## After Stories Are Complete

The open questions come first: whoever the list names answers them, and each answer replaces the `[TBD]` it settles. Then offer: "Ready for implementation planning?" → chains to `/turbocharge:plan`.

## Workflow Position

```
brainstorm → story → plan → build → review → ship
```
