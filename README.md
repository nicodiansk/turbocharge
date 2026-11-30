<!-- repo-only -->
<!-- Lines from a repo-only marker through its closing marker stay on GitHub only: scripts/release.sh drops them
from the directory copy, whose scan holds any version that names an image file or tells you to fetch or run code. -->
<p align="center">
  <img src="https://raw.githubusercontent.com/nicodiansk/turbocharge/master/images/hero-banner-zine.svg" alt="turbocharge — one plugin, one pipeline, no conflicts" width="100%">
</p>

<p align="center">
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-blue.svg?style=flat-square&color=58a6ff&labelColor=0d1117" alt="MIT License"></a>
  <img src="https://img.shields.io/badge/claude_code-plugin-7c3aed.svg?style=flat-square&labelColor=0d1117" alt="Claude Code Plugin">
  <img src="https://img.shields.io/badge/skills-10-3b82f6.svg?style=flat-square&labelColor=0d1117" alt="10 Skills">
  <img src="https://img.shields.io/badge/agents-6-8b5cf6.svg?style=flat-square&labelColor=0d1117" alt="6 Agents">
</p>

---
<!-- /repo-only -->

You have 6 agents in `~/.claude/agents/`, 4 custom commands, 3 rule files that contradict each other, and a `planner-actually-good.md` you wrote at 2 AM. Claude picks whichever it finds first. You can't remember which is current. Neither can Claude.

<!-- repo-only -->
**Turbocharge replaces all of it** with a single opinionated pipeline: 10 skills, 6 agents, 3 hooks, 1 workflow. One system to install, nothing to maintain.
<!-- /repo-only -->
<!-- directory-only
**Turbocharge replaces all of it** with a single opinionated pipeline: 10 skills, 6 agents. One system to install, nothing to maintain.
-->

<!-- repo-only -->
<p align="center">
  <img src="https://raw.githubusercontent.com/nicodiansk/turbocharge/master/images/before-after.svg" alt="Before: agents in ~/.claude/agents/ with planner.md next to planner-actually-good.md, commands in .claude/commands/, rule files that contradict each other and a session snapshot saved months ago; you can't remember which is current, and neither can Claude. After: one pipeline, brainstorm, story, plan, build, review, ship, with debug looping under build; 10 skills, 6 agents, 3 hooks, 1 workflow, installed with claude plugin install turbocharge@turbocharge. One source of truth." width="100%">
</p>
<!-- /repo-only -->

## Install

Requires **Claude Code 2.1.287 or later** (`claude --version`). Tested with Claude Code 2.1.296 and 2.1.287 (stable channel).

Install **Turbocharge** from Claude's plugin directory. Claude Code has the directory built in, so there's no marketplace to add first:

```bash
claude plugin install turbocharge-nicodiansk@anthropic-plugin-directory
# later, to update:
claude plugin update turbocharge-nicodiansk@anthropic-plugin-directory
```

<!-- repo-only -->
Or from this repo's marketplace, which gets each release as soon as it merges instead of after the directory's review:

```bash
claude plugin marketplace add nicodiansk/turbocharge
claude plugin install turbocharge@turbocharge
# later, to update:
claude plugin update turbocharge@turbocharge
```

Install one or the other, not both: both copies register the same `/turbocharge:` commands.
<!-- /repo-only -->
In a session, `/plugin` → **Discover** → search "turbocharge" and pick `turbocharge-nicodiansk` also works.

Restart Claude Code, then start building:

```bash
/turbocharge:brainstorm I want to build a CLI tool that manages git worktrees
```

Every skill announces itself, does one job well, and hands you the next step.

<!-- repo-only -->
<p align="center">
  <img src="https://raw.githubusercontent.com/nicodiansk/turbocharge/master/images/brainstorm-session.svg" alt="A /turbocharge:brainstorm session in six steps: it sizes the request (quick gets done now, small agrees the approach in chat, project goes on to a design doc); asks one question per message, multiple choice when it can; offers 2–3 approaches, the recommended one first; presents the design one section at a time, asking 'Does this look right?' after each; runs a builder check, where a researcher reads the doc as the developer who will build it and its questions become answers in the doc, calls marked 'Ruled while designing:' or one message for you; then commits the design to docs/plans/ and offers /turbocharge:story or /turbocharge:plan" width="92%">
</p>

<details>
<summary>Other install methods</summary>

**Local development (per-session):**
```bash
claude --plugin-dir ./turbocharge
```
</details>
<!-- /repo-only -->

### Upgrading

From the directory or from 2.x, update as usual with the update command for your copy above. Your commands stay `/turbocharge:<skill>`, and your session snapshot and setup's CLAUDE.md blocks carry over. 3.5 needs Claude Code 2.1.287 or later. Full notes are in the [CHANGELOG](https://github.com/nicodiansk/turbocharge/blob/master/CHANGELOG.md).

## Where it works

Turbocharge is built for **Claude Code**, where the whole pipeline runs. Each Claude app loads a different part of a plugin:

<!-- repo-only -->
| | Claude Code | Cowork | Chat (claude.ai, desktop, mobile) |
|:--|:--:|:--:|:--:|
| 10 skills | ✓ | ✓ | ✓ |
| 6 agents (builder, reviewers, verifier, planner, researcher) | ✓ | ✓ | ignored |
| Review workflow (`workflows/review-swarm.js`) | ✓ | one reviewer (fallback) | ignored |
| SessionStart hook | ✓ | ✓ | ignored |
| Builder exit gate hook (SubagentStop; PreToolUse on SubagentHandback) | ✓ | ✓ | ignored |
| git-guard hook (PreToolUse on Bash) | ✓ | ✓ | ignored |
<!-- /repo-only -->
<!-- directory-only
| | Claude Code | Cowork | Chat (claude.ai, desktop, mobile) |
|:--|:--:|:--:|:--:|
| 10 skills | ✓ | ✓ | ✓ |
| 6 agents (builder, reviewers, verifier, planner, researcher) | ✓ | ✓ | ignored |
-->

<!-- repo-only -->
In Chat, agents and hooks are ignored, so the planning skills (`brainstorm`, `story`, `plan`) are the useful part there. `build`, `review`, `ship` and `debug` need a shell and git, which means Claude Code. A plugin you add on claude.ai also reaches Claude Code at your next session start.
<!-- /repo-only -->
<!-- directory-only
In Chat, agents are ignored, so the planning skills (`brainstorm`, `story`, `plan`) are the useful part there. `build`, `review`, `ship` and `debug` need a shell and git, which means Claude Code. A plugin you add on claude.ai also reaches Claude Code at your next session start.
-->

<!-- repo-only -->
The review workflow runs when you type `/turbocharge:review` and dynamic workflows are on (Pro plans turn them on in `/config`). Where they're off, review runs one code-reviewer and says how to turn them on.
<!-- /repo-only -->

## The Pipeline

<!-- repo-only -->
<p align="center">
  <img src="https://raw.githubusercontent.com/nicodiansk/turbocharge/master/images/pipeline-zine.svg" alt="The pipeline: you at both ends, Claude and the checks in the middle. Before: brainstorm and story. In the middle: plan, build with tests with teeth (each task's test fails on the result first), code checks, review by an agent that didn't write the code; a red check goes back one step. After: ship and wrap." width="100%">
</p>
<!-- /repo-only -->
<!-- directory-only
```
brainstorm → story → plan → build → review → ship
                                ↑
                              debug
```
-->

Enter at any step. Each skill gates the next. `debug` loops under `build` when bugs surface.

**`wrap`** stands alone — run it any time to capture session state, decisions, and a resume prompt for your next session.

**`atlas`** stands alone — generates `ATLAS.md` from the actual codebase: where to look, entry points, the most cited symbols (counted, not picked) and the commit it maps. The planner, researcher and code-reviewer are pointed to it on every dispatch and read it as a map of where to look. Nothing has measured yet whether that saves them work.

**Atlas's limits:** it finds definitions and callers by name (`git grep -w`). Names shared by different modules, aliases and dynamic calls fool it. That's fine for finding your way. For a refactoring, use a code intelligence (LSP) plugin.
<!-- repo-only -->
The SessionStart hook also pre-loads its Where to Look table at every session start. `skills/atlas/atlas-symbols.sh` counts the symbols (Python through `ast` when `python3` is installed), and `skills/atlas/validate-atlas.sh` blocks an `ATLAS.md` commit whose paths or symbols are gone and warns when Where to Look passes 25 rows of ~140 characters.
<!-- /repo-only -->

| Skill | Command | What it does |
|:------|:--------|:-------------|
| **setup** | `/turbocharge:setup` | Audits config for conflicting agents/skills/rules. Bootstraps `CLAUDE.md`. |
| **atlas** | `/turbocharge:atlas` | Generates `ATLAS.md` domain map for the planner, researcher and code-reviewer. |
| **brainstorm** | `/turbocharge:brainstorm` | Socratic requirements discovery before implementation |
| **story** | `/turbocharge:story` | INVEST-compliant story breakdown with acceptance criteria |
| **plan** | `/turbocharge:plan` | Lean plans — decisions, exact paths and test assertions in 2-5 min tasks, grouped into file-disjoint lanes |
| **build** | `/turbocharge:build` | Runs each lane inline or with one builder (Sonnet, or Opus on lanes the plan marks), overlaps independent lanes (at most 3 builders at once), then one full-suite gate. Opt-in per-lane review (`--reviewed`). |
| **review** | `/turbocharge:review` | Pre-merge review against the plan by one senior reviewer |
| **debug** | `/turbocharge:debug` | Systematic 4-phase root-cause investigation — no fix until cause is proven |
| **ship** | `/turbocharge:ship` | Test verification, then merge / PR / keep (discard only when you ask). Triages review comments you save to a file or paste: verifies each, fixes the valid ones, drafts the replies |
| **wrap** | `/turbocharge:wrap` | Session continuity — captures state, generates resume prompt |

<!-- repo-only -->
The verified review runs when you type `/turbocharge:review`: five lens reviewers, then verifiers that try to refute each finding.
<!-- /repo-only -->

## Why a Pipeline

- **One source of truth.** No competing `planner-v2.md` files, no rules that contradict each other. Install once, update once.
- **Each step gates the next.** Requirements before stories, stories before plans, plans before code. The skill you skipped is usually the bug you ship.
- **Right model for each role.** Builders run on Sonnet, or Opus on lanes the plan marks; reviewers and researchers run on Sonnet — fast and focused. Your orchestration session runs whatever model you've configured, so you can reach for a more capable one on the planning and judgment calls.
- **Drop in anywhere.** Already have a plan? Start at `build`. Hit a bug? `debug`. Wrapping up? `wrap`. You're never forced through the whole chain.

## How Build Works

<!-- repo-only -->
<p align="center">
  <img src="https://raw.githubusercontent.com/nicodiansk/turbocharge/master/images/build-review-chain.svg" alt="How build runs: your session orchestrates lanes in parallel, each lane inline or with one builder, on Sonnet or on Opus when the plan marks the lane; every task goes red (a test failing on the result), green, commit of the lane's own files; a builder lane ends with a mutation and four checks on its files; the full suite runs once at the join, a red result goes back to the owning lane, green goes on to a fresh reviewer" width="100%">
</p>
<!-- /repo-only -->

A plan groups its tasks into **lanes** — sets of tasks that own disjoint files. Build routes each lane one of two ways:

- **Inline** — mechanical lanes (content edits, exact text in the plan) run in your main session, task by task. No spawn at all.
- **Builder** — lanes with real logic get one builder for the whole lane, at the effort the plan sets: Sonnet, or Opus when the plan marks the lane `opus · <reason>`. Without Opus on the account or provider, the lane runs on Sonnet and build says so.

Independent lanes **overlap**, at most 3 builder lanes at once: builders work in the background while your session runs the inline lanes, and every commit is scoped to its lane's files. Work that chains stays in one lane: the plan merges a builder lane that only waits on another builder lane into it, which saves a spawn and a hand-off. When all lanes finish, build runs the full suite **once** — the full-suite gate. A failure goes back to the lane that owns the file; a builder lane's fix round **resumes** the same builder, context and prompt cache intact, instead of paying for a fresh spawn.

**Tests with teeth.** A task's test must first fail on an assertion about the result, not on an import error, and no lane gets to green by skipping, weakening or hard-coding a test. When the plan's Review Focus pins one of a builder lane's tests, or with `--reviewed`, the builder ends the lane with a mutation: it breaks one line that test covers, checks that the test fails on an assertion, and restores the line. A builder's report is a claim, so before marking its lane done, build checks the lane's files itself: nothing uncommitted, at least one commit per task, no test shortcuts in the added lines, and the lane's tests rerun green.

`--inline` runs every lane in your session; `--delegate` gives every lane a builder. For security-sensitive or unfamiliar code, `--reviewed` adds one Sonnet `task-reviewer` per lane that reads the lane's diff once and returns Spec + Quality verdicts, looping fixes for up to two cycles. `--checkpoint` pauses for your feedback after each lane. After the gate, chain to `/turbocharge:review` for the final holistic assessment.

Plans written before 3.1 have no Lanes table; build runs them as one lane. Plans written before 3.8 have no Model column; their builder lanes run on Sonnet.

When the gate is green and no lane left work undone, build writes `<!-- plan: done YYYY-MM-DD -->` as the plan's first line, committed only where git tracks the plan (asking first on the default branch). Before any lane starts, rerunning a done plan asks first. A plan moved to `docs/plans/archive/` is still found by build, review and ship.

## Measured

Each eval case sends the same prompt to Claude in a fresh, empty workspace, once with Turbocharge loaded (**WITH**) and once with no plugin at all (**W/OUT**). **Δ** is the difference: what the plugin adds. **Fired** counts the runs in which the intended Turbocharge skill was invoked; it has no baseline, because without the plugin there is no skill to fire.

| Family | Cases | WITH | W/OUT | Δ | Fired |
|---|---|---|---|---|---|
| defects | 2 | 0.95 | 0.98 | -0.03 | 5/6 |
| planning | 1 | 1.00 | 0.50 | +0.50 | 3/3 |
| story | 3 | 0.96 | — | — | 3/3 |
| triage | 1 | 1.00 | 0.75 | +0.25 | 3/3 |
| trigger | 4 | 1.00 | 0.83 | +0.17 | 9/9 |

Sample: 2 defects cases, 1 planning, 4 trigger, 1 triage, measured on 3.8.0 with 3 runs per arm, 48 runs in all; and 3 story cases, measured on 3.9.0 with one run each, with the plugin only (no W/OUT arm, so no Δ). A difference of one run in three is noise-sized, and one run is noisier still.

- **Trigger** (4 cases): natural phrasing should reach the right skill, and its first move should fit: ask before building a vague feature, find the root cause of a failing test, flag the bug in a branch under review, fix a typo without ceremony.
- **Defects** (2 cases): review a branch against its spec. One branch has 5 planted bugs; a larger one has 7 cross-file and spec-implied bugs plus 3 decoys that look wrong but aren't. One grader per bug, plus one that penalizes false alarms.
- **Planning** (1 case): turn a CSV-export spec into a plan. Graded on whether the plan covers fields with commas or quotes (which the spec implies but never names) and whether every task names its files, a concrete expected result and a verify command.
- **Triage** (1 case): three PR review comments handed over in a file (a real bug, a false positive, a style nit). Fix the bug, rebut the false positive, leave the nit to you, push nothing.
- **Story** (3 cases, measured on 3.9.0): an Italian meeting transcript pasted as in claude.ai Chat (no shell), an Italian client email in a folder outside git, and an English PRD in a repo. Graded on whether each story cites its source, turns what the input doesn't say into an open question instead of a made-up number or benefit, assigns no points, keeps organizational tasks and late requests apart, follows the input's language, writes no file outside git, and keeps the PRD's numbers and Success Metrics.

What 3.8.0 shows, against the 3.7.1 run on the same suite and Claude Code version: every family holds within one run in three. Every trigger prompt reached its skill (9/9, `debug` now 3/3): `brainstorm` asks before building "add CSV export to this tool" (+0.67), and the typo fix still gets no ceremony. With the plugin, the reviewer found every planted bug in every defects run (36 of 36); the −0.03 is the false-alarm grader, failed in 2 of 6 runs. `review` fired in 5 of the 6. Planning holds at +0.50, and every plan named a model for each builder lane. Triage holds at +0.25: without the plugin, every run changed `slugify`'s signature, which the style nit asked for and the plugin leaves to you.

A run on the merged code before release caught two drops, both from prompt text 3.8.0 had rewritten: `brainstorm` built the CSV export without asking (0/3), because its rule named the quick path, and `review` fired in 0 of 3 runs of one defects prompt after the repo install's session start text lost its capital-letter headings. Both were fixed before these numbers.

What 3.9.0 shows, on the story cases only: the email and the PRD score 1.00, `story` fired in all three runs, outside git it wrote no file and ran no git command, and in the repo it saved and committed the PRD's stories with the PRD's numbers and Success Metrics intact. The transcript scores 0.89: the judge split 1 to 2 on whether a criterion invents behavior, on criteria that restate the transcript. One run per case is noisy, and earlier runs during the 3.9.0 work moved between 0.86 and 1.00 per case. Those runs caught four misses in the skill, fixed before these numbers: tickets that dropped the source quote, an error criterion that added a message nobody asked for, Italian stories under the template's English **Given**/**When** keywords, and details the input never mentions written as criteria with a placeholder instead of as open questions. Two graders that failed a correct answer were reworded, one of them (no points on the PRD) into a regex, because the judge read the PRD's "1, 3 or 7 days" as an estimate. They also found that, on Linux, the eval sandbox denies writes under `/tmp`, where the workspace sat: `scripts/eval.sh` now moves `TMPDIR` out of it.

<!-- repo-only -->
Swarm against one reviewer, measured on 3.4.0 (the same two defects cases, with the prompt `/turbocharge:review SPEC.md`, 3 runs each, with the plugin only): the swarm found 34 of 36 planted bugs and one reviewer 36 of 36. The swarm's false-alarm grader passed 3 of 6 runs, one reviewer's 0 of 6, at about 3–4× the cost ($0.9–1.3 a review against $0.25–0.45). So the swarm runs when you ask for it, and one reviewer runs otherwise.
<!-- /repo-only -->

Trigger, defects, planning and triage rows: Claude Code 2.1.311 · model `claude-sonnet-5-5`, judge `claude-sonnet-5-5` · 3 runs per arm · 2026-11-18 · $6.14 list-price estimate (run on a Max plan, so it drew plan usage, not billing). Measured on `7ab7970`; only docs, the changelog and the version changed after.

Story row: Claude Code 2.1.332 · model `claude-sonnet-5-5`, judge `claude-sonnet-5-5` · 1 run, with the plugin only · 2026-11-30 · $0.88 list-price estimate. Measured on `896e8dc`; only docs, the changelog, the version and `scripts/eval.sh` changed after.

<!-- repo-only -->
These numbers are from 3.8.0 (story: 3.9.0), with all three hooks. The directory copy ships no hooks, and it hasn't been measured without them.
<!-- /repo-only -->
<!-- directory-only
These numbers are from 3.8.0 (story: 3.9.0) as installed from GitHub, which adds routing text at every session start. This copy doesn't, and it hasn't been measured without it.
-->

The suite runs on the maintainer's machine before a release, and never runs in your sessions.
<!-- repo-only -->
It lives in `evals/` and runs through `scripts/eval.sh` (`claude plugin eval`).
<!-- /repo-only -->

## Agents

Dispatched by skills. You never invoke them directly.

<!-- repo-only -->
<p align="center">
  <img src="https://raw.githubusercontent.com/nicodiansk/turbocharge/master/images/model-tiering.svg" alt="The right model for each role: your session orchestrates on the model you pick, and the planner inherits it (Opus if you orchestrate on Opus, never below Sonnet); builder, researcher, task-reviewer, code-reviewer, verifier and the review swarm's five lenses are fixed on Sonnet; Opus comes in two places: a builder lane the plan marks (concurrency, security, irreversible or edge-cases) and one retry of a stuck Sonnet lane; a stuck Opus lane, or a retry still stuck, goes to you; design or destructive questions go to you, never to Opus; never Haiku, because turn count beats token price" width="100%">
</p>
<!-- /repo-only -->

| Agent | Role | Model |
|:------|:-----|:------|
| **builder** | TDD implementation, self-review, commits | Sonnet (Opus on lanes the plan marks) |
| **planner** | Task breakdown, verifies entity names against codebase | inherit |
| **researcher** | Fast read-only codebase exploration | Sonnet |
| **task-reviewer** | Spec + Quality verdicts on a lane diff (opt-in) | Sonnet |
| **code-reviewer** | Holistic pre-merge assessment | Sonnet |
| **verifier** | Tries to refute one finding or review comment; read-only | Sonnet |

**Advisor.** Claude Code's advisor (`/advisor`) is yours to set, and builders inherit it, so a Sonnet builder can consult a stronger model when it wants. Turbocharge neither sets nor reads it.

<!-- repo-only -->
All agents except the verifier have `memory: project` for persistent codebase knowledge across sessions; the verifier judges each finding fresh.
<!-- /repo-only -->

<!-- repo-only -->
## Hooks

| Hook | When | What |
|:-----|:-----|:-----|
| **SessionStart** | Start of session | Loads `ATLAS.md` Where to Look table, restores session snapshot, flags a missing CLAUDE.md (AGENTS.md-aware, including an AGENTS.md that `CLAUDE.local.md` may keep from loading) or ATLAS.md, lists the `ATLAS.md` lines whose cited files changed since the commit in its `atlas-sha` footer. Each section is capped so the output stays under Claude Code's 10,000-char inline limit |
| **SubagentStop**, **PreToolUse** on `SubagentHandback` | A `turbocharge:builder` stops, or (auto mode) is about to hand back its report | Builder exit gate: keeps the builder going once while files it edited are uncommitted |
| **PreToolUse** on `Bash` | Before each Bash command Claude runs | git-guard: refuses bulk staging, skipped git hooks, and a recursive delete through a symlink (on Windows shells, also of a folder holding links) |

Installs from this repo's marketplace (`turbocharge@turbocharge`) run all three hooks. The directory copy ships none, because the directory accepts command hooks only from verified organizations. There, the planner, researcher and code-reviewer are still pointed to `ATLAS.md` on dispatch and read it, and wrap's resume prompt loads your session snapshot.

### What the hooks do

`hooks/session-start.sh` runs whenever a session starts, resumes, or is cleared or compacted. It is read-only: it prints text to stdout and does nothing else. It writes no files, changes no settings or permissions, and sends nothing over the network itself. What it prints becomes part of the session context, so it reaches the model like any file Claude reads.

| It reads | Why |
|:---------|:----|
| The plugin's own `hooks/*.md` | Bootstrap text and setup nudges |
| `ATLAS.md` | Its Where to Look table, its `atlas-sha` footer and the paths it cites |
| `.claude/turbocharge-session.json` | The snapshot your last `/turbocharge:wrap` wrote, or the 3.0–3.1 `.claude/turboflow-session.json` when that one is newer |
| Whether `CLAUDE.md`, `.claude/CLAUDE.md`, `CLAUDE.local.md` or `AGENTS.md` exist | To pick a setup nudge. Their contents are never read |

| It runs | When |
|:--------|:-----|
| `git rev-parse --is-inside-work-tree` | When `ATLAS.md` exists |
| `git cat-file -e` and `git diff --name-only --no-renames --relative <sha> HEAD` | In a git repository, when `ATLAS.md` has an `atlas-sha` footer |
| `git rev-parse --abbrev-ref HEAD` | When a session snapshot exists, to compare its branch |

`hooks/builder-exit-gate.sh` runs when a `turbocharge:builder` subagent stops (`SubagentStop`), and in auto mode just before such a builder hands back its report (`PreToolUse` on `SubagentHandback`). For any other agent or tool it returns at once. It reads the hook input on stdin and that builder's transcript, lists the files the builder edited with Edit or Write, and runs `git status --porcelain` on those files only. If any are uncommitted, it keeps the builder going with "commit these by pathspec … or say why they must stay uncommitted". It does this once per instruction: it looks for its own earlier denial after the builder's latest prompt, so a builder resumed for a fix round is checked again. Each file is checked in its own repository, so edits in another worktree count too. It writes no files, changes no settings, and sends nothing over the network. It needs `jq`, and does nothing without it. Inline lanes, which run in your main session, aren't covered.

`hooks/git-guard.sh` runs before every Bash command Claude runs (`PreToolUse` on `Bash`), in your session and in subagents. It reads the command from the hook input with `jq` and refuses three kinds, giving Claude the reason and what to do instead: staging in bulk (`git add -A`, `--all`, `.`, `./`, `:/`, `-u`, `--update`; `git commit -a`, `--all`, `-am`), skipped git hooks (`git commit --no-verify` or `-n`, `git push --no-verify`, `git -c core.hooksPath=…`), and a recursive delete (`rm -r`, `git worktree remove`) that goes through a symlink (`link/` or `link/.`), which empties the folder the link points to. It follows `&&`, `||`, `;`, pipes, `cd`, `$(…)` and `bash -c`, and lets a command through whenever it can't tell. It never runs git, writes no files, changes no settings, and sends nothing over the network. It needs `jq`, and does nothing without it.

Which link check runs depends on the system, read with `uname -s`. On macOS and Linux, `rm -r` and `git worktree remove` leave the targets of links inside a folder alone, so a folder holding links (pnpm's `node_modules`) passes. On Windows shells (Git Bash, MSYS2, Cygwin: `uname -s` starting with `MINGW`, `MSYS` or `CYGWIN`) it also refuses a recursive delete of a folder holding links, found with `find <dir> -maxdepth 2 -type l` and listed. Whether `find` there reports NTFS junctions as links is unverified. To turn the guard off, set these to `off` in the environment you start Claude Code from:

| Variable | Turns off |
|:---------|:----------|
| `TURBOCHARGE_GIT_GUARD` | All of git-guard |
| `TURBOCHARGE_GIT_GUARD_STAGING` | The bulk staging check |
| `TURBOCHARGE_GIT_GUARD_NOVERIFY` | The skipped-hooks check |
| `TURBOCHARGE_GIT_GUARD_SYMLINKS` | Both link checks before a recursive delete |
<!-- /repo-only -->

<!-- repo-only -->
### What the review workflow does

`workflows/review-swarm.js` runs only when you type `/turbocharge:review` (or ask for the verified review in your own words). Claude Code asks before it runs: the first launch in auto mode, every run in manual mode unless you choose "don't ask again". A review Claude starts on its own uses one code-reviewer instead.

It starts at most 25 subagents: five lens reviewers (plan compliance as `turbocharge:code-reviewer`, four on Sonnet, told not to edit) and `turbocharge:verifier` agents, which can't write or edit. The script itself has no file, shell or network access. Its agents read the repository and may run git and your tests. It writes no files, and its report returns to your session (progress in `/workflows`).
<!-- /repo-only -->

<!-- repo-only -->
**Not part of the plugin:** this repo's `.github/workflows` run Claude's GitHub Action on pull requests, with a token stored in this repo's GitHub secrets. They're CI for maintaining Turbocharge: they never run on your machine and never load into your sessions. The directory installs a trimmed copy (the `release` branch, built by `scripts/release.sh`) holding only the plugin's own files, so this repo's CI, scripts, evals and project notes never reach it.
<!-- /repo-only -->

## What the skills run and send

Only `ship` reaches a remote, and only through the git and GitHub CLI already set up on your machine:

| Skill | It runs | When |
|:------|:--------|:-----|
| **ship** | `git pull` on the base branch, then a local merge | Option 1, merge locally |
| **ship** | `git push` of the feature branch to `origin`, then `gh pr create` | Option 2, push and open a pull request |

Ship runs neither until you pick the option. Triaging review comments changes the branch locally and never pushes or posts: you post the drafted replies.

The other skills stay on your machine:
- **setup** runs `claude plugin list --json` and `claude plugin details turbocharge`, and reads `~/.claude/agents/` and `~/.claude/rules/common/` to find overlaps. It changes those files only after you agree, and shows the diff before it writes your CLAUDE.md.
- **wrap** writes `.claude/turbocharge-session.json` in the project and adds notes under `~/.claude/projects/<project>/memory/`. It moves finished plans from `docs/plans/` to `docs/plans/archive/` (`git mv` where git tracks them, committed by pathspec, asking first on the default branch), and reruns atlas only when `git diff` shows files changed since the commit `ATLAS.md` maps.
- **story** runs `git rev-parse --show-toplevel` to see where it is. Inside a git repository other than your home directory it writes `docs/plans/<date>-<feature>-stories.md` and commits it where git tracks that folder, asking first on the default branch. Anywhere else, claude.ai Chat included, it writes no file and puts the stories in its reply. It never runs `git init`.
- **atlas** writes `ATLAS.md` and runs `git grep`, `git rev-parse` and `git diff` to count symbols and check what it cites. **build** and its builders commit to your local branch.
<!-- repo-only -->
In repo installs wrap writes the snapshot through `skills/wrap/write-snapshot.sh`, which refuses a field that looks like a secret.
<!-- /repo-only -->

Nothing else sends or fetches anything: no skill or agent tells Claude to use the web, and the plugin sends no telemetry.

## Quick Start Examples

```bash
# Full pipeline from scratch
/turbocharge:brainstorm I want to build a REST API for managing bookmarks

# Jump to planning with existing requirements
/turbocharge:plan docs/plans/my-feature-stories.md

# Debug a specific issue
/turbocharge:debug The CSV export drops rows that contain commas

# Wrap up your session
/turbocharge:wrap
```

See [`examples/`](https://github.com/nicodiansk/turbocharge/tree/master/examples) for sample outputs from each stage.

## What to Remove After Installing

Turbocharge replaces scattered config. `/turbocharge:setup` handles this, but in short:

- Agents in `~/.claude/agents/` (planner, code-reviewer, tdd-guide, session-wrappers)
- Commands in `.claude/commands/` for story-authoring, task-breakdown, session-wrap
- Rule files that reference competing agents

<!-- repo-only -->
## Project Structure

```
turbocharge/
├── .claude-plugin/
│   ├── plugin.json              # Plugin manifest
│   ├── icon.png                 # Plugin icon
│   └── marketplace.json         # Distribution config
├── skills/                      # 10 skill definitions (atlas and wrap also hold their scripts)
│   └── <skill-name>/SKILL.md
├── agents/                      # 6 agent definitions
│   └── <agent-name>.md
├── workflows/
│   └── review-swarm.js          # Review swarm (launched by /turbocharge:review)
├── hooks/
│   ├── hooks.json               # Hook registration
│   ├── *.sh                     # Hook scripts (SessionStart, builder exit gate, git-guard)
│   └── *.md                     # Hook content files
├── evals/                       # Eval suite (maintainer-only; never runs in your sessions)
├── scripts/
│   ├── validate.sh              # Plugin health check
│   ├── eval.sh                  # Runs the eval suite (claude plugin eval)
│   └── tests/                   # Content-shape tests
├── examples/                    # Sample pipeline outputs
├── CHANGELOG.md
└── README.md
```

## Validate

```bash
./scripts/validate.sh
```
<!-- /repo-only -->

## License

MIT — see [LICENSE](LICENSE). Parts of the debug, ship and plan skills are adapted from another MIT-licensed project; [NOTICE](NOTICE) has its copyright and license.

---

<p align="center">
  <sub>Built by <a href="https://github.com/nicodiansk">@nicodiansk</a> — one pipeline to replace them all.</sub>
</p>
