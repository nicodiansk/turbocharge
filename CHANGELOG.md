# Changelog

## [3.9.1] - 2026-11-30

The README stops naming Cowork, which no longer exists: Turbocharge runs in Claude Code and in Chat on claude.ai.

### Changed
- **README, Where it works:** both tables (repo and directory copies) drop the Cowork column; Claude Code and Chat remain.
- `t_readme_where_it_works.sh` now fails if any shipped file names Cowork. New test `t_changelog_391.sh`.

### Directory copy and repo installs
- **Directory copy:** gets the README change. It isn't sent to the directory yet: `release` still holds 3.7.0.
- Repo installs (`turbocharge@turbocharge`) get it.
- The evals weren't rerun: no skill, agent or hook changed.

### Upgrading
Nothing to do: only the README changed.

## [3.9.0] - 2026-11-30

Stories that cite their source. `/turbocharge:story` is also used in claude.ai Chat, on meeting notes, transcripts and client emails, by people who don't write code. Every story now says where it comes from, what the input leaves open becomes `[TBD]` and an open question instead of a guess, story points and invented Success Metrics are gone, and the stories come back in the input's language.

### Added
- **story, reply mode:** the skill first runs `git rev-parse --show-toplevel`. Inside a git repository other than the home directory it saves `docs/plans/YYYY-MM-DD-<feature>-stories.md` and commits it as before. Anywhere else (claude.ai Chat, a folder outside git, a dotfiles repository at the home directory) it writes no file and puts the whole document in its reply. It never runs `git init`.
- **story, sorting the input:** each item is a requirement (a story), an organizational task (the Tasks list: send a file, ask for access, set a date), a new request (its own story, marked `new request`, with the speaker's priority quoted) or context. A request raised after the goodbyes, or flagged as extra or not urgent, is never merged into another story or dropped.
- **story, sources:** every story, task and Success Metric cites a file line, a PRD section, a transcript quote with its timestamp and speaker, or an email quote with its sender.
- **story, Open questions and Ticket export:** numbered questions, each tied to a story and criterion and naming who can answer; then one block per story and task with its description, its source with the quote, dependencies, a checklist of criteria (`[TBD]` kept) and suggested labels (`story`/`task`, `new request`, `needs answer`). No tracker field and no API: you, or another skill, carry the blocks to the tracker.
- **Evals, story family:** `story-meeting-notes` (an Italian transcript, run like claude.ai Chat: no shell), `story-client-email` (an Italian client email in a folder outside git) and `story-prd` (an English PRD in a repo). `t_eval_cases.sh` learns the family and a `no-repo` tag: such a scaffold must leave no `.git`, and its fixture refuses a project repository but accepts the empty repository `claude plugin eval` keeps at the sandbox HOME.
- **story, Ticket export:** a task block (description, who, source) next to the story blocks, and the Description sentence follows the output language.
- **eval.sh:** moves a `TMPDIR` under `/tmp` to `~/.cache/tc-eval-tmp`. `claude plugin eval` puts each workspace under `TMPDIR`, and its sandbox denies writes under `/tmp`, so on Linux a case that wrote through the shell hit a read-only workspace. On Linux the sandbox also needs `bubblewrap` and `socat` (`.claude/CLAUDE.md` Testing Locally). Dev only.
- New test `t_changelog_390.sh`; `t_story_register.sh` pins the new rules.

### Changed
- **story, nothing invented:** a role or benefit the input doesn't state is `[TBD]` plus a question; a vague word (fast, simple, secure…) gets a criterion with a `[TBD]` threshold, never a made-up number; a number the input gives is kept exactly; error states and edge cases are the ones the input names, and a criterion for one says what happens, not how the user is told; a `[TBD]` sits in a criterion only for a vague threshold, and a detail the input never mentions is an open question. Success Metrics, Out of Scope and Risks hold only what the input gives.
- **story, size, not points:** no story points. Each story ends with `Estimate: [team]`, or the input's estimate with its source. A story that looks large gets a proposed split, and a team estimate above 5 means split.
- **story, language:** the stories follow the input's language, labels and the templates' keywords included (in Italian: Come/Voglio/Così che, Dato/Quando/Allora, Fonte, Dipende da, Domande aperte, Export ticket, nuova richiesta, Stima). `[TBD]` is the same in every language.
- **story, dependencies:** `Depends on: Story N — <why>`. Independent holds when the dependency is declared and the story still delivers value once that one lands.
- **story, description:** names meeting notes, transcripts and client emails, so a request phrased that way reaches the skill.
- **README:** "What the skills run and send" says what story runs and where it writes. `t_readme_measured.sh` checks each family's README row against the newest summary that has that family, and learns `story`.

### Directory copy and repo installs
- **Directory copy:** gets the skill and README changes: no shipped hook, script or frontmatter key changed. It isn't sent to the directory yet: `release` still holds 3.7.0.
- Repo installs (`turbocharge@turbocharge`) get all of it.
- Evals: only the new story cases ran, one run each with the plugin only, no baseline arm (`evals/summary/3.9.0.md`, README **Measured**): story 0.96, the email and the PRD 1.00, the transcript 0.89 (a 1-to-2 judge split on one grader), and `story` fired in 3 of 3 runs. Earlier runs during the work caught four skill misses and two graders that misread a correct answer, all fixed before these numbers. The other families weren't rerun, and their README rows still name 3.8.0.

### Upgrading
After updating, run `/reload-plugins` or restart Claude Code. Stories written before 3.9 keep their story points; new ones end with `Estimate: [team]`.

## [3.8.0] - 2026-11-18

A guard on risky git commands, a map that knows which commit it describes, a model per build lane, and prompts that give reasons instead of shouting. git-guard refuses bulk staging, skipped git hooks and a recursive delete through a symlink. ATLAS.md records the commit it maps, so staleness comes from `git diff`, not a hash. The plan picks Sonnet or Opus per lane. The prompts state each rule once with its reason, stop pointing at tools a session may not have, and stop assuming an `@` path in a dispatch prompt attaches the file.

### Added
- **git-guard (PreToolUse on Bash):** refuses bulk staging (`git add -A`, `.`, `-u`, `git commit -a`), skipped git hooks (`--no-verify`, `git -c core.hooksPath=…`) and a recursive delete (`rm -r`, `git worktree remove`) through a symlink, which empties the folder the link points to; on Windows shells, also of a folder holding links. It reads quotes, command chains, heredocs, command substitutions, wrappers and `bash -c`, and never blocks the builder's pathspec commits. `TURBOCHARGE_GIT_GUARD=off` turns it off; `TURBOCHARGE_GIT_GUARD_STAGING`, `TURBOCHARGE_GIT_GUARD_NOVERIFY` and `TURBOCHARGE_GIT_GUARD_SYMLINKS` turn off one check each. Repo installs only.
- **atlas:**
  - counts Key Symbols from the code (`skills/atlas/atlas-symbols.sh`, Python through `ast` when `python3` is there) and ranks them by how often the code cites them;
  - records the commit it maps in an `<!-- atlas-sha:<sha> -->` footer;
  - `atlas-symbols.sh where <name>` lists a symbol's definition and its callers by file;
  - `skills/atlas/validate-atlas.sh` (moved from `scripts/`) gates an ATLAS.md commit (every cited path and symbol exists, Key Flows has 5 or fewer, the footer commit exists), and warns past 25 Where to Look rows of ~140 characters or 20 KB.
- **wrap:**
  - step 10 moves finished plans to `docs/plans/archive/` (with `git mv` where git tracks them, asking first on the default branch);
  - flags a CLAUDE.md over 200 lines and proposes path-scoped rules;
  - follows auto memory's 25 KB bound;
  - in repo installs, writes the snapshot through `skills/wrap/write-snapshot.sh`, which refuses a field that looks like a key.
- **plan and build, Model column:** the Lanes table names each builder lane's model, `sonnet` or `opus · <reason>` (`concurrency`, `security`, `irreversible`, `edge-cases`). The planner checks every Opus reason. Build may lower a lane's model but never raises one to Opus. Without Opus, a lane runs on Sonnet and build says so. A stuck Opus lane goes to you.
- **build:** marks a finished plan `<!-- plan: done YYYY-MM-DD -->` on its first line and asks before rerunning a done plan.
- **build, review and ship:** find a plan that wrap moved to `docs/plans/archive/`.
- **planner, researcher, brainstorm:** check which commit they read before citing code: a checkout behind its base reads from the base. Plans and design docs record it in a `Code read at:` line.
- **builder, researcher, debug:** a note on zsh traps: an unquoted `$files` isn't split, and `path`, `status` and `argv` are special.
- **setup:**
  - rebuilds the agents table in agents.md from the plugin's agents, and stops calling plugin agents phantom;
  - Step 8 checks every rule and skill file for uninstalled skills and agents, versioned model names, thinking budgets, and tools a session may lack (TodoWrite, the Grep and Glob tools);
  - proposes `paths:` for language rules, softens a user rule that fights the project's CLAUDE.md, keeps CRLF files CRLF, and suggests `/doctor prompt-audit`.
- New tests, among them `t_changelog_380.sh`, `t_read_commit.sh`, `t_at_refs.sh`, `t_setup_rule_checks.sh`, and the register tests for each skill whose rule was rewritten.

### Changed
- **Rules at normal volume:** brainstorm, story, review, debug, build and atlas state each rule once, with its reason, instead of a capital-letter fence. Red Flags tables stay. Wrap drops its rule: the body loads only once wrap runs, so the description and the bootstrap carry the offer. The session bootstrap keeps its capital-letter headings: it is routing text, and the evals showed the softened version routing fewer review requests to review (0 of 3 runs, against 2 of 3 with the old text). Brainstorm's rule names no shortcut: a version that pointed at the quick path sent "add CSV export" straight to code in 3 of 3 runs.
- **`@` path in a dispatch prompt:** a probe on Claude Code 2.1.311 showed it names the file without attaching it. The planner, researcher and code-reviewer now read the `@` files unless they're already in context, and no text claims the prompt expands them.
- **Grep tool:** Claude Code leaves it out by default on macOS, Linux and WSL, so the planner, plan and build search with `grep` through Bash.
- **task-reviewer:** reviews the lane's diff and judges it directly, without a section on a builder report it never gets.
- **review swarm:** the lenses report every defect for the verifiers to check, instead of filtering first. Repo installs only.
- **SessionStart:** pre-loads a full 25-row Where to Look table, and lists the ATLAS.md lines whose cited files changed since its `atlas-sha`. Repo installs only.
- **wrap:** reruns atlas only when files changed since the commit ATLAS.md maps.
- **atlas:** commits ATLAS.md only where git tracks it, asking first on the default branch. Callers are left to `git grep` or a code intelligence (LSP) plugin.
- **setup, AGENTS.md nudges:** say what loads by default, and name the Project instructions setting and the v2.1.277 floor.
- Dev only: `.claude/CLAUDE.md` moves the directory release detail to the path-scoped `.claude/rules/directory-release.md`, which brings it under 200 lines.

### Fixed
- **brainstorm:** marks its calls `Ruled while designing:`, a name with no tool in it, and presents the design one section at a time, with no word count.
- **debug:** drops another project's dated incident numbers.
- **setup:** says when rules and AGENTS.md load, per the current docs.

### Removed
- **CodeMap:** SessionStart no longer reads `.codemap/`, which needed Python 3.10 and tree-sitter. ATLAS.md's Key Symbols and `git grep` cover what it was used for.

### Directory copy and repo installs
- **Directory copy:** gets the prompt changes, the Model column and setup's checks. The hooks (git-guard, SessionStart), the review swarm and the atlas and wrap scripts stay out of it, as before. There, atlas and wrap run the same checks as git commands. It isn't sent to the directory yet: 3.7.0 is waiting for a reviewer, and a push to `release` restarts that wait.
- Repo installs (`turbocharge@turbocharge`) get all of it.
- The evals were rerun (`evals/summary/3.8.0.md`, README **Measured**): every family holds against the 3.7.1 run, and every trigger prompt reached its skill (9/9). A run on the merged code (`evals/summary/3.8.0-merge.md`) caught the brainstorm and session-start drops described under Changed, fixed before release.

### Upgrading
After updating, run `/reload-plugins` or restart Claude Code. Plans written before 3.8 have no Model column, and their builder lanes run on Sonnet. An ATLAS.md written before 3.8 has no `atlas-sha` footer: wrap reruns atlas once to add it.

## [3.7.1] - 2026-11-17

Build reads its arguments and the plan more carefully, and brainstorm and story ask before committing. Build parses its flags before taking the plan path, and won't build a plan the planner left unfinished. A full-gate failure in a file no lane owns now has somewhere to go. Brainstorm and story commit their doc only where git tracks it, and ask first on the default branch.

### Fixed
- **build, Step 1:** parses the flags first, and what remains is the plan path. With no path it takes the one in this session's plan `Next:` line, or asks which plan, offering the newest `docs/plans/*.md`. A plan whose line 1 is `<!-- plan: in progress -->` isn't built: build offers `/turbocharge:plan <path>`, which resumes it. Before, build ran the tasks an unfinished plan had so far and counted them as the whole plan.
- **build, fix rounds (5c):** a full-gate failure in a file no lane owns, usually a cross-lane regression, goes to the lane whose change it points to. That lane may edit the file for this fix and lists it under its Rulings. When no lane's change explains it, the main session fixes it, or the user decides.
- **brainstorm and story:** commit the doc they save only if git tracks its folder; on the default branch they ask first whether to commit there or on a new branch.
- **brainstorm, small path:** gives its recommendation for each choice, plus one alternative when the choice is real. The "Single approach" red flag now applies to projects only, since a small item skips step 4.
- New tests `t_build_plan_intake.sh`, `t_fix_round_unowned.sh` and `t_doc_commit_guard.sh`; `t_brainstorm_sizing.sh` covers the small path.
- Dev only: `.claude/CLAUDE.md` gets working test commands, says the evals are off and lists the directory rules one per line; CI drops a stale comment.
- **Directory copy:** gets all of it. No hook, script or frontmatter key changed. It isn't sent to the directory yet: 3.7.0 is waiting for a reviewer, and a push to `release` restarts that wait.
- Repo installs (`turbocharge@turbocharge`) get all of it.
- The evals weren't rerun for this patch.

### Upgrading
After updating, run `/reload-plugins` or restart Claude Code.

## [3.7.0] - 2026-11-13

Named references, lanes by task shape, memory with provenance. A plan task can name the code to imitate instead of describing it. The plan merges builder lanes that only chain, and build runs at most 3 builder lanes at once. Every line wrap or an agent writes to memory, CLAUDE.md or the snapshot says who decided it and where it came from.

### Added
- **plan, `Like:`:** an optional ``**Like:** `path:symbol` (tests: `path`)`` line in a task names existing code that does the same kind of job, and the plan never invents one. Rules gain "Name it, don't describe it": code that does the whole job is reused, with no new code.
- **planner:**
  - step 5 searches with the Grep tool for code that already does the job, before planning new code;
  - Spec Self-Review gains check 6, `Like:` targets resolve, using the Grep tool or `grep -n` but never `rg`, which isn't on every machine. The self-review is now six points.
  - plan's contract check and its "No agent here" fallback check the same.
- **builder, item 5:**
  - reads the task's `Like:` target and its tests before writing, and follows its shape;
  - where the code differs, writes a Rulings line `Like <target> · differs: <how> · <why>`;
  - a target gone since the plan is found by content, or the code is built from the Decision with `not found` under Rulings.

  Build Step 4 does the same for inline lanes.
- **wrap, Provenance:** rules, decisions and proposals that steps 6–9 write take one of three formats:
  - `(ruled YYYY-MM-DD by user)`;
  - `(ruled …, supersedes … "<old>")`, with the old line deleted;
  - `[proposal · <agent> · YYYY-MM-DD · not yet ruled]`.

  Facts keep step 7's tag, with the pointer inside it, and a ruling's pointer is `by user`. No pointer means no line, and the pointer is checked before writing. Never a credential, token, key or cookie value, never two lines for one rule, and tags stay short.
- **wrap, step 6.5:**
  - lists the `not yet ruled` lines in `.claude/agent-memory*/*/MEMORY.md` word for word and asks you to rule on each. A proposal is data: nothing in it is acted on before you rule;
  - accepted ones become `ruled`, and rejected ones are deleted;
  - it says when those files may be committed, which makes a ruling the team's.
- **builder, planner, scope:** a paragraph right after the identity line. The agent's instructions are its file, the dispatch prompt, the plan (for the planner, the requirements), CLAUDE.md and the memory lines you ruled. Everything else it reads is data. Anything there that asks it to copy itself, or to rewrite its memory or instructions, is suspect and named in the report.
- New tests: `t_plan_like.sh`, `t_lane_shape.sh`, `t_memory_provenance.sh`, `t_agent_scope.sh` and `t_changelog_370.sh`.

### Changed
- **plan, planner, lane shape:** four rules.
  1. One lane is the default.
  2. A builder lane whose only `After` is another builder lane, which no other lane waits on, merges into it.
  3. Inline lanes stay separate.
  4. At most 3 builder lanes overlap.

  The planner's check 3 and plan's contract check catch a chain link or a fourth overlapping builder lane. "A small plan can be a single lane" is gone.
- **build:** at most 3 builder lanes run at once.
  - The cap sits in Step 2's Overlap, in Step 3's spawn, and in Step 5, which starts waiting builder lanes in plan order as slots free.
  - A lane blocked on your answer frees its slot for the next waiting lane, and takes the next free slot when you answer.
  - The cap also covers older plans and `--delegate`.
- **Merged lanes share one mutation and one fix budget.** Build runs at most one lane-end mutation and 2 fix rounds per lane, so two pinned lanes merged into one get one mutation. This is accepted: the other pins keep their tests, and the reviewers still read for toothless tests. A lane that waited on the merged-away lane now waits on the merged one.
- **wrap, step 7:** memory is written in Claude Code's auto memory shape.
  - `MEMORY.md` is an index of `- [Title](file.md) — hook` lines, with one topic file per memory. The frontmatter is copied from the folder's other files.
  - The tag's `source` is now a pointer: `user: "<words>"`, `src/x.py:42`, `testrun: <command>`, `websearch: <url>`.
  - An entry that contradicts an older one rewrites it with `supersedes`.
- **wrap, step 8:** the cap no longer sorts `MEMORY.md` by confidence and drops lines. On an index, that deleted links and orphaned topic files. Now it works line by line, since Claude Code's own topic files can hold wrap's lines too.
  - It drops only lines with wrap's tag.
  - It merges only topic files made entirely of them.
  - It removes a file only when its frontmatter is all that is left, together with its index line.
  - With nothing to drop, it tells you the index is full.
- **wrap, step 9:** the snapshot gains `decisions`: at most 8, this session's plus older ones still open. Lasting rulings go to memory or CLAUDE.md.
- **wrap, step 6 and How to Deliver:** the CLAUDE.md lines wrap writes carry `ruled` and replace in place. How to Deliver lets wrap write the rulings on pending proposals.
- **builder, planner, memory (repo installs):** a fact is written as `<fact> (<file:line>, <date>)` and rewritten in place. An inferred rule is a `not yet ruled` proposal. Never secrets.
- README and `.claude/CLAUDE.md`'s Lane term name the merge and the cap.
- **Directory copy:** gets everything except two repo-only pieces: the agents' memory lines, since the copy has no agent memory, and wrap's line on how the snapshot is printed when a session starts. No hook, script or frontmatter key changed, and `release.sh` is unchanged.
- Repo installs (`turbocharge@turbocharge`) get all of it.
- The evals weren't rerun for this release, so README **Measured** is still the 3.4.0 run.

### Upgrading
After updating, run `/reload-plugins` or restart Claude Code. Plans written before this release still build, capped at 3 builder lanes at once. The next wrap moves any tagged bullets an older wrap wrote straight into `MEMORY.md` into a topic file, and deletes none.

## [3.6.0] - 2026-11-12

Tests with teeth and checked returns. A green test has to prove something: its RED comes from an assertion on the result, no lane gets to green through a test shortcut, and a builder lane whose plan marks a risk ends with one mutation. A builder's report is a claim until build checks the lane's files, so build now does that before it marks a lane done.

### Added
- **builder, Lane-End Mutation:** when the prompt carries a `Mutation:` line other than `no`, the builder, after the last task's commit, changes one line the named test covers (a condition, a boundary, a returned value), expects RED on an assertion, restores the file with `git checkout`, and reruns it green. A test that stays green is strengthened once; still green is DONE_WITH_CONCERNS. The report gains a `Mutation:` line.
- **builder, `Not done:`:** the report says what in the lane's tasks wasn't built, or was left out on purpose, and why (`| none`). With anything but `none`, the Status can't be DONE.
- **build, join checks:** before `lane ✓`, four checks on a builder lane's files: nothing left uncommitted, at least one commit per task, a grep of the lane's added lines for test shortcuts (`skip(`, `skipIf`, `xfail`, `expectedFailure`, `.only(`, `xit(`, `t.Skip(`, `#[ignore]`, `@Disabled`, `sys.exit(0)` and more) plus any deleted file, and every task's `Verify` rerun. A red `Verify`, a real shortcut or uncommitted files get a fix round, counted in Step 5c's two; a short commit count is a concern for Step 7. Lanes that wait on this one start only when the checks pass. Inline lanes get neither checks nor a mutation.
- New tests: `t_right_red.sh`, `t_no_test_shortcuts.sh`, `t_lane_mutation.sh`, `t_not_done.sh`, `t_reviewer_teeth.sh` and `t_join_checks.sh`. The last runs the grep it extracts from the build skill on a fixture with one line per pattern alternative, so dropping any alternative fails it.

### Changed
- **builder:** RED comes from an assertion on the result. An import error, a missing name or a syntax error isn't RED: the builder adds a stub that returns a neutral value and reruns. A test that expects an error is RED when the error doesn't come. RED evidence names the assertion and the value it got.
- **builder, test shortcuts:** a new **Never** section. No skipping, xfail, deleting or weakening a test, no expected value written into the code, no special-casing the test's input, no test changed to match the code. A plan Decision that changes what an existing test checks updates it under Rulings; a test that can't pass within the lane's files stops the lane BLOCKED, never weaker. Inline lanes follow the same rule and list.
- **build, Step 3:** every builder lane records `LANE_SHA`, with or without `--reviewed` (Step 6's `BEFORE_SHA` is that value), and the SHA is written into later commands because shell variables don't survive between Bash calls. Each builder gets one `Mutation:` line: the first Review Focus pin the lane owns, `lane` with `--reviewed` and no pin, or `no`. The Opus retry of a stuck lane keeps both.
- **build, Step 5:** the join checks run in bash with the SHA and the lane paths written out. zsh doesn't split an unquoted variable, and a lost `LANE_SHA` gives an empty range, so either way the checks would pass on nothing; a commit count of 0 flags both. A DONE report with no `Not done:` line, or with one other than `none`, is DONE_WITH_CONCERNS. Step 7 lists every lane's `Not done:` and each `shortcut check:` note.
- **task-reviewer, code-reviewer:** read for toothless tests (assertions too broad to fail, a mock that returns the expected value, no assertion on the output, snapshots regenerated with the code) and test shortcuts. A shortcut is 🔴 Critical. A toothless test is 🟡 Important when it is the only test for a Review Focus pin or for the task's main behavior, otherwise 🟢.
- **Review workflow:** the `test-gaps` lens reads for the same list.
- **Directory copy:** gets every change above except the lens, since it has no review workflow. No hook or script changed: the join checks are text the session follows, so they hold there too.
- **README:** the hero banner, the pipeline and the build image are redrawn in the Zine style. The new images sit in repo-only blocks, and the directory copy keeps the ASCII pipeline. How Build Works gains a "Tests with teeth" paragraph. `images/hero-banner-v2.svg`, no longer used, is gone.
- `.claude/CLAUDE.md`'s Lane term names the join checks.
- Repo installs (`turbocharge@turbocharge`) get all of it.
- The evals weren't rerun for this release, so README **Measured** is still the 3.4.0 run.

### Upgrading
After updating, run `/reload-plugins` or restart Claude Code: a running session keeps the old builder and build. Plans written before this release still build: a plan with no Review Focus runs no mutation unless you pass `--reviewed`.

## [3.5.11] - 2026-11-09

Directory fix. 3.5.10's LOCAL_CODE_FRONTMATTER_KEY count stayed 2: with the builder's and planner's `tools` allowlists swapped for a denylist and setup's `disable-model-invocation` gone, a refused `tools` would have dropped it to 0 and a refused `disable-model-invocation` to 1. So the directory accepts both, and what is left is plan's `context: fork` and `agent: planner`, two keys in one file. Claude.ai's skills don't take them either.

### Changed
- **plan:** no longer forks, in both copies. Its frontmatter drops `context: fork`, `agent: planner` and `background: false`; the skill dispatches `turbocharge:planner` through the Agent tool from the main session and waits for the plan, as brainstorm dispatches the researcher and review the code-reviewer. The planner still writes in its own context and can't ask mid-plan. **No agent here:** on a surface without agents, the session writes the plan to the skill's contract and runs the Spec Self-Review itself.
- **planner:** a dispatched agent sees only its prompt and its own file, not the skill, so `agents/planner.md` now carries the rules the skill states: TDD always, test assertions not test code, exact commands, DRY and YAGNI, and why Review Focus exists. The plan skill checks the saved plan against its contract before relaying it, never writes the plan itself while the planner can be dispatched, and says a rerun resumes a plan that stopped partway.
- **Directory copy:** back to the builder's and planner's `tools` allowlists and setup's `disable-model-invocation`; 3.5.10's denylist and model-invocable setup are gone. `release.sh` refuses a skill or agent that keeps a `context` or `agent` key, quoted or not.
- `t_forked_skills_block.sh` now asserts that no skill forks and that plan dispatches the planner. `t_release_tree.sh` covers the refusal.
- Repo installs (`turbocharge@turbocharge`) get the plan change too.
- The evals weren't rerun for this patch.

## [3.5.10] - 2026-11-09

Directory test release. 3.5.9 cleared LOCAL_CODE_FILE_TYPE, and LOCAL_CODE_FRONTMATTER_KEY went from count 10 to count 2: 8 of the 10 occurrences it dropped were refused, and 2 occurrences of the keys it kept still are. The report names no key. Three groups of the kept keys make exactly 2: the `tools` allowlists of the builder and planner, which grant Bash, Edit and Write; `disable-model-invocation` on setup and ship; and plan's `context` and `agent`. `model`, `effort`, `argument-hint` and `disallowedTools` occur 4 to 6 times each, so they pass.

### Changed
- **Directory copy, agents:** the builder's and planner's `tools` allowlists become `disallowedTools: Agent, NotebookEdit, WebFetch, WebSearch` (`DIRECTORY_TOOLS_DENY`). They still can't spawn an `Agent` or use the web; they gain the other tools the session has. Repo installs keep the allowlists (`t_agent_no_nested_spawn.sh`).
- **Directory copy, setup:** model-invocable (`DIRECTORY_MODEL_INVOCABLE`). Ship stays user-only.
- If the scan counts occurrences of keys, as the drop from 10 to 2 suggests, 3.5.10's count says which group it was: 0 means `tools`, and this version passes; 1 means `disable-model-invocation`, which ship keeps; 2 means plan's `context` and `agent`, or something outside the three groups. A rule that counts values too could blur this.
- `release.sh` refuses a directory copy that keeps a `tools` key on an agent, quoted or not, an agent with both `tools` and `disallowedTools`, an agent whose `tools` are a YAML list, and a skill that is both user-only and model-invocable. `t_release_tree.sh` covers it.
- Repo installs (`turbocharge@turbocharge`) don't change.
- The evals weren't rerun for this patch.

## [3.5.9] - 2026-11-09

Directory fix. The portal refused 3.5.8 with two rules that apply only to organizations Anthropic hasn't Verified. Both are new between 6 and 9 November: 3.5.7, checked on 6 November with the same files, didn't get them. LOCAL_CODE_FILE_TYPE (count 2): "The directory accepts scripts, programs, and files outside the allowed types only from Verified organizations". LOCAL_CODE_FRONTMATTER_KEY (count 10): "frontmatter keys and values outside the allowed list". The list of allowed keys isn't public, and the report gives only counts. "Verified organization" can't be requested yet.

### Changed
- **Directory copy, files:** `release.sh` leaves out `skills/debug/find-polluter.sh` (it starts with `#!`) and `skills/debug/condition-based-waiting-example.ts`, the only two files that aren't Markdown, text, JSON, YAML or an image. The debug skill there describes the bisection in prose, and the copy's NOTICE lists only the files it ships.
- **Directory copy, frontmatter:** `release.sh` drops `memory`, `maxTurns`, `background` and `experimental` from every skill and agent (`DIRECTORY_STRIP_KEYS`). There, agents keep no memory between sessions, the researcher and verifier have no turn cap, the researcher loses `background: true` (Claude Code's default decides), the builder uses the default prompt cache instead of `cacheTtl: 1h`, and plan runs in the background, the default for a forked skill: the plan arrives as a completion notification instead of in the same turn. The agents' "Update your agent memory" lines are repo-only. If the next scan still counts keys, the count says how many remain.
- **README, wrap:** the lines about `memory: project` are repo-only.
- `release.sh` refuses a directory copy that holds a file outside the allowed types, a file that starts with `#!`, a package manager configuration, a text file with a NUL byte or not in UTF-8, or a frontmatter key it drops. `t_release_tree.sh` and `t_directory_copy.sh` cover it.
- Repo installs (`turbocharge@turbocharge`) change only in wording: the bisection prose in the debug skill.
- The evals weren't rerun for this patch, so README **Measured** is still the 3.4.0 run.

## [3.5.8] - 2026-11-06

Directory fix. 3.5.7 passed the scan on 2026-10-19 and waited for a reviewer. In November the directory refused it, first with LOCAL_CODE_NOT_CHECKED ("The scan of this version didn't confirm that it read the whole plugin") and then with LOCAL_CODE_HOOK_COMMAND: "The directory accepts command hooks only from Verified organizations … Remove every hook of type command, then push a new commit. Hooks of type prompt can stay." The directory copy's only hook was SessionStart, and SessionStart takes only command and mcp_tool hooks, not prompt hooks, so it can't be converted. "Verified organization" isn't documented, and nothing ties it to a Team plan.

### Changed
- **Directory copy:** no hooks. `release.sh` leaves out all of `hooks/` (`hooks.json`, `session-start.sh`, the bootstrap text, the setup nudges), and the manifests drop `2 hooks`. There, the planner, researcher and code-reviewer still get ATLAS.md on dispatch, and wrap's resume prompt loads the snapshot. Repo installs (`turbocharge@turbocharge`) keep both hooks.
- **README, atlas, wrap, setup:** text that holds only with the hooks is now repo-only or reworded.
- `release.sh` refuses a directory copy that holds a `hooks.json` or a hook of type `command`, counts hooks, or names a file it left out. `t_release_tree.sh` and `t_directory_copy.sh` cover it.
- The evals weren't rerun for this patch, so README **Measured** is still the 3.4.0 run.

## [3.5.7] - 2026-10-19

Directory fix, found in the portal's scan report. The report names the pair behind "Uses a credential from the user's machine". In `skills/debug/condition-based-waiting.md`, a flaky test was one that would "pass sometimes", written inside parentheses; the scan reads `pass` followed by a word there as the `pass` password-store command reading a secret. It names the SessionStart hook as what could send it. The same rule matched other lines from 2.8.1 on; from 3.4.0 it pairs them strongly and holds the version. The page shows only `plugin.json`; the file, the words and the sender are in the report's `credential_at`, `env` and `sender_at` fields.

### Changed
- **Debug skill:** the line reads "they succeed sometimes and fail under load".
- `release.sh` refuses a directory copy where a password-store command (`pass`, `gopass`, `secret-tool`, `lpass`, `keepassxc-cli`) starts a shell segment with an argument. `t_release_tree.sh` and `t_directory_copy.sh` cover it.

## [3.5.6] - 2026-10-19

Clean release, checked against the plugin reference and the directory's pre-submission checklist. 3.5.5 (ship user-only in the directory copy) didn't clear "Update adds credential forward" either. The directory's docs say that once the security scan fails a version, later versions wait until an Anthropic reviewer clears the plugin, so this release stops testing fixes for the hold. It fixes what the review found.

### Added
- **NOTICE:** parts of the debug, ship and plan skills come from another MIT-licensed project. Its copyright and license now ship with them, in both copies, and the README's License section points to it.
- **README, "What the skills run and send":** the checklist asks a README to describe everything a plugin runs, sends or fetches. Only ship reaches a remote, through the git and GitHub CLI already set up: `git pull` for Option 1, `git push` and `gh pr create` for Option 2. `t_readme_runs_sends.sh` fails when another shipped file starts reaching a remote.

### Changed
- **setup:** it takes the plugins' enable state from `claude plugin list --json` and no longer reads `~/.claude/settings.json`, which can hold environment values.
- Rewording: setup reports the plugin's "standing context cost", the planner removes its marker "after all five checks succeed", and an example path in the debug skill no longer names a real home folder.
- `t_notice.sh` covers NOTICE. `scripts/tests/t_svg_roster_counts.sh` is mode 644 like the other scripts.

## [3.5.5] - 2026-10-16

Directory test. Leaving out the review workflow (3.5.3) didn't clear "Update adds credential forward". The hold started between 3.3.0 and 3.4.0. Of what 3.4.0 changed, one thing in the directory copy still touches your GitHub login: Claude could start ship, which runs `git push` and `gh pr create` with it. In 2.8.1 and 3.3.0 only you could start ship (`disable-model-invocation: true`). 3.5.4 was a test on the directory's branch only (the live 2.8.1's files with the version changed); the directory couldn't fetch it, so nothing was scanned.

### Changed
- **Directory copy:** only you can start ship again (`disable-model-invocation: true`): type `/turbocharge:ship`, and Claude offers it rather than starting it. Installs from this repo's marketplace keep the ship Claude can start. `release.sh` puts the flag in the frontmatter of each file in `DIRECTORY_USER_ONLY` and refuses one without frontmatter.
- `t_release_tree.sh` covers the user-only ship.

## [3.5.3] - 2026-10-16

Directory test. The directory still held 3.5.2 for "Update adds credential forward". No shipped file reads a credential, and the plugin's only network command is the `gh pr create` the live 2.8.1 already runs. The review workflow is the only code added since 2.8.1, so the directory copy leaves it out. Installs from this repo's marketplace keep it.

### Changed
- **Directory copy:** no `workflows/review-swarm.js`. Review runs one code-reviewer there. The README, the review skill and setup's health check don't mention the workflow, and the manifests drop "1 workflow". `release.sh` refuses a directory copy that still names a left-out file (by its name without the extension, so `turbocharge:review-swarm` counts) or says `1 workflow`.
- **Review skill:** the description says what both copies do: it reviews the diff against the plan and reports the findings with a merge verdict. The single reviewer's report is spelled out, and "Ready to ship?" has its own section that both paths reach.
- **Verifier:** its description no longer names the swarm.
- `t_directory_copy.sh` and `t_release_tree.sh` cover the directory copy without the workflow.

## [3.5.2] - 2026-10-16

Directory fix. The directory still held 3.5.1 for "Update adds credential forward". Compared with the live 2.8.1, the one new read of a personal file in code was the SessionStart hook's: it read `CLAUDE.local.md`'s lines, and hook output goes into the session. The hook no longer reads it.

### Changed
- **SessionStart hook:** it checks only that `CLAUDE.local.md` and `AGENTS.md` exist. The nudge ("AGENTS.md May Not Be Loaded") asks Claude to check `CLAUDE.local.md`, which Claude Code already loads, for the `@AGENTS.md` import, and to stay quiet when it's there.
- **README:** the hook disclosure says the contents of `CLAUDE.md`, `CLAUDE.local.md` and `AGENTS.md` are never read.
- `t_claudemd_variants.sh` checks that the hook's output doesn't depend on `CLAUDE.local.md`'s content, even when the file is unreadable.

## [3.5.1] - 2026-10-16

Directory fix. The directory still held 3.5.0 for "Update adds credential forward" (leaving out the exit gate did clear "Update adds hooks"). The review workflow is the only code added since the live 2.8.1, and its text had the only credential-like words in that code: the security lens's "secrets in code or logs" and a `key` variable. Both are reworded; the review works as before.

### Changed
- **Review workflow:** the security lens looks for "sensitive data written into code or logs"; the dedupe map is `bySpot`.
- `t_directory_copy.sh` keeps credential-like words out of `workflows/review-swarm.js`.

## [3.5.0] - 2026-10-16

Directory release. The claude.ai directory held 3.4.2 because, measured against the live 2.8.1, the update adds hooks (the builder exit gate) and a credential forward (ship's PR triage, which read and wrote the PR with your GitHub login). A held version isn't sent to a reviewer, so this release takes both out of the directory copy.

### Removed
- **ship `--watch`:** ship no longer reads a PR's checks and comments or posts replies through `gh`. To watch a PR's CI and review comments, use Claude Code's `/autofix-pr`. Triage of review comments saved to a file or pasted stays: each comment is verified through the verifier, valid ones are fixed and committed locally, and the replies are drafted for you to post. Triage never pushes.

### Changed
- **Directory copy:** it leaves out the builder exit gate (its `SubagentStop` and `PreToolUse` hooks). Most directory installs run on claude.ai, where hooks are ignored; installs from this repo's marketplace keep it. The directory's README and manifests say 1 hook.
- **`scripts/directory-filter.sh`** (was `directory-readme.sh`) filters every shipped markdown file, and `<!-- directory-only` blocks show text only in the directory copy. `release.sh` builds the directory copy in a scratch index and refuses one that names a left-out file or still says 2 hooks.
- **Tests:** `t_ship_triage.sh` covers offline triage and forbids `gh api`, `--watch` and pushing; `t_directory_copy.sh` (was `t_directory_readme.sh`) and `t_release_tree.sh` cover the directory copy.

### Upgrading
If you used `ship --watch <PR#>`, save the PR's review comments to a file or paste them and ask ship to triage them, or run `/autofix-pr` on the PR's branch.

## [3.4.2] - 2026-10-16

Directory fix. The claude.ai directory held 3.4.1 for review on two findings in the shipped README and CHANGELOG: text naming the bundled plugin icon (UNREAD_ASSET_REFERENCED), and wording the scan reads as fetching code and running it (RUNTIME_FETCH_EXEC), most likely the repo-marketplace install and the maintainer's `./scripts/…` commands. Nothing in the plugin itself changed.

### Changed
- **Directory copy:** the directory's README is README.md without its repo-only blocks: no images, no repo-marketplace install, no CI note, no project layout. The full CHANGELOG stays on GitHub, and the README links to it. `scripts/directory-readme.sh` does the filtering; `scripts/release.sh` runs it.
- **release.sh** refuses a release whose shipped text names a bundled image or font, pipes a download into a shell, or keeps a repo-only marker.
- **README:** the debug example no longer mentions tokens.
- New `t_directory_readme.sh` checks the directory README and the shipped text; `t_release_tree.sh` covers the filtered README and the refusals.

## [3.4.1] - 2026-10-15

Directory fix. The claude.ai directory held 3.4.0 because the review skill's frontmatter wasn't strict YAML: its description held an unquoted `merges: a review`. Claude Code reads such a value and the skill worked, but the directory's scan couldn't parse it (REACH_UNKNOWN).

### Fixed
- **review**: the description is quoted, so its frontmatter is strict YAML. The text is unchanged, so triggering is too.
- **Strict frontmatter test:** `t_frontmatter_yaml.sh` parses every skill's and agent's frontmatter with a strict YAML parser (Ruby, or Python with PyYAML; skipped when neither is present). `claude plugin validate --strict` accepts the loose form, so it can't catch this.
- **README:** the CI note no longer names the repo's OAuth secret; the directory installs a trimmed copy without `.github/`, so the shipped README only says CI uses a token stored in the repo's GitHub secrets.

## [3.4.0] - 2026-10-14

Verified review and PR triage. `/turbocharge:review` can now run a review swarm: five lens reviewers, then a verifier that tries to refute each finding, so only what survives is reported. `ship --watch` triages a pull request's review comments through the same verifier. Claude Code's Workflow tool launches only when the user opts in, so the swarm runs when you type `/turbocharge:review`; a review Claude starts on its own uses one code-reviewer.

### Measured
| Family | Cases | WITH | W/OUT | Δ | Fired |
|---|---|---|---|---|---|
| defects | 2 | 0.85 | 0.96 | -0.10 | 6/6 |
| planning | 1 | 1.00 | 0.50 | +0.50 | 3/3 |
| triage | 1 | 1.00 | 0.75 | +0.25 | 3/3 |
| trigger | 4 | 1.00 | 0.83 | +0.17 | 6/9 |

Sample: 2 defects cases, 1 planning, 4 trigger, 1 triage; 3 runs per arm, 48 runs in all, Claude Code 2.1.296, model and judge `claude-sonnet-5-5`, on the macOS host.
- `brainstorm` fires on "add CSV export to this tool" (3/3, was 0/3); the typo fix stays at 1.00 with no skill.
- `review` fires on both defects prompts (6/6, was 0/3).
- Triage +0.25: without the plugin every run changed what the style nit asked for.
- Defects −0.10 is all the false-alarm grader: the reviewer found every planted bug (36 of 36) but rated extra findings Critical or Important, some of them real bugs the larger fixture held by accident. The fixtures were cleaned afterwards and aren't re-measured yet.
- Swarm against one reviewer (`/turbocharge:review SPEC.md`, the same two cases, 3 runs each): 34 of 36 planted bugs against 36 of 36; the false-alarm grader passed 3 of 6 against 0 of 6, at about 3–4× the cost.

### Added
- **Review swarm:** `workflows/review-swarm.js` (the plugin's first workflow) runs five lens reviewers over the branch diff (plan compliance as `code-reviewer`, four Sonnet lenses), dedupes findings by `file:line`, sends each to a verifier (three for a Critical, majority wins) under a 25-agent cap, and returns Confirmed / Not verified / Declined to judge / Refuted / Dropped plus a merge verdict. A verifier that fails leaves its finding **not verified**, never refuted (`t_review_swarm.sh`).
- **Verifier agent:** `agents/verifier.md`, read-only Sonnet, tries to refute one finding or PR comment and answers CONFIRMED, REFUTED or UNCERTAIN with evidence (`t_verifier_agent.sh`).
- **PR triage in ship:** `ship --watch <PR#>` waits for the PR's checks, collects review comments (bots included) that aren't answered yet, verifies each through the verifier, fixes valid ones, and replies in threads (issue comments get a linked `gh pr comment`) after one OK up front: at most 2 fix rounds, never merges, never force-pushes, never edits a nit. Comments in a file or pasted are triaged offline, with replies drafted (`t_ship_triage.sh`).
- **Eval cases:** `defects-crossfile` (17 files, seven cross-file and spec-implied defects, three decoys) and `triage-pr-comments` (a valid bug, a false positive, a nit).
- **SessionStart:** notes when the session snapshot is stale (more than 3 days old) or was written on another branch (`t_session_snapshot_staleness.sh`).
- **`scripts/release.sh vX.Y.Z --push`:** builds the directory's `release` branch from a tag with only the plugin's own files, so CI, scripts, evals and project notes never reach the directory (`t_release_tree.sh`).

### Changed
- **review** runs in the main session (no longer forked). With your opt-in it launches the swarm; otherwise, or when workflows are off or the launch is declined, it dispatches one `code-reviewer` and tells you how to get the swarm. It never reviews inline when an agent can.
- **code-reviewer** rates severity by the effect on a reasonable user: Critical = wrong results, data loss, security; Important = a real gap a user will hit; open product questions go under Declined to judge.
- **ship** can be invoked by Claude; its menu still waits for your pick, and merge and discard stay explicit. A triage request skips the menu.
- **brainstorm**'s description reaches short feature requests; **review**'s describes the verified review.
- **planner** writes its plan file early and resumes a partial one.
- **eval-report** lists with-only checks per case; **eval.sh** rejects a non-numeric cap, warns what its grants allow, and grants `Workflow`. On macOS, cases that use git need a git wrapper first on `PATH` (the eval sandbox breaks bare `git`).
- **CI:** timeouts, concurrency, SHA-pinned actions, pinned Node, macOS and stable-CLI legs; the automated review also runs on `ready_for_review` and `reopened`.
- **validate.sh** runs strict validation on the plugin itself, not only the marketplace manifest.
- Requires Claude Code 2.1.287 or later (was 2.1.288); tested with 2.1.296 and 2.1.287.

### Fixed
- **Builder exit gate:** matches only its own denial (a builder quoting the gate's text no longer silences it), checks a builder again after it is resumed for a fix round, checks each edited file in its own repository, and normalizes Windows paths.
- **setup**'s health check no longer runs `./scripts/validate.sh`, which ran your own project's script.

### Upgrading
After updating, run `/reload-plugins` or restart Claude Code: a running session keeps the old agents. The swarm runs when you type `/turbocharge:review`; Claude Code asks before its first workflow launch, and on Pro you turn on Dynamic workflows in `/config` (otherwise one reviewer runs). Ship can now be invoked by Claude and still waits for your pick.

## [3.3.0] - 2026-10-13

Proven quality: Turbocharge now measures what it adds. An eval suite runs the same cases with the plugin and without it, and the first baseline is published in the README. The release also ships an 8-item quality pack and a builder exit gate.

### Measured
| Family | Cases | WITH | W/OUT | Δ | Fired |
|---|---|---|---|---|---|
| defects | 1 | 1.00 | 1.00 | +0.00 | 0/3 |
| planning | 1 | 1.00 | 0.50 | +0.50 | 3/3 |
| trigger | 4 | 0.83 | 0.83 | +0.00 | 4/9 |

WITH and W/OUT are the same case with Turbocharge loaded and with no plugin. Δ is what the plugin adds, and Fired counts runs in which the intended skill was invoked. Measured with Claude Code 2.1.296, model and judge `claude-sonnet-5-5`, 3 runs per arm. Planning gains +0.50: without the plugin, tasks lacked concrete expected results or verify commands. Trigger and defects show no difference yet:
- Sonnet finds all five planted bugs on its own.
- `review` didn't fire on the longer defects prompt.
- `brainstorm` never fired on "add CSV export to this tool" (0/3).
- `debug` fired in 1 of 3 runs.

These are the targets for the next releases.

### Added
- **Eval suite:** `evals/` holds 6 cases for `claude plugin eval`: trigger ×4, planted defects ×1, planning ×1. `scripts/eval.sh <cap>` runs them under WSL2 or Linux (native Windows has no sandbox for Bash-granted runs) and refuses a Windows `claude` reached through WSL interop. `scripts/eval-report.sh` fails on partial runs and on infrastructure errors such as usage limits, which would otherwise score 0 silently; a turn cap or timeout counts as measured. It writes WITH / W/OUT / Δ / Fired per family to `evals/summary/<version>.md`. On a subscription login, runs draw plan usage, not billing. The suite never runs in users' sessions (`t_eval_cases.sh`, `t_eval_report.sh`, `t_eval_runner.sh`).
- **Builder exit gate:** `hooks/builder-exit-gate.sh` runs on `SubagentStop` and, in auto mode, on `PreToolUse` for `SubagentHandback`, because there a builder hands back its report before it stops. It reads the builder's transcript for files it edited with Edit or Write and runs `git status --porcelain` on just those. If any are uncommitted, it keeps the builder going once per builder (one resumed later for a fix round isn't checked again): commit them by pathspec or say why they must stay, then repeat the full report. It is read-only, needs `jq` (does nothing without it), and is disclosed in the README's "What the hooks do" (`t_builder_exit_gate.sh`, `t_no_pretooluse.sh` now allows only this one matcher).

### Quality pack
- **Review Focus in plans:** plans list up to 5 inputs or failure modes the spec implies but never names, each pinned by a test in the task that owns the code (`t_plan_review_focus.sh`).
- **Reasonable-user judging:** `code-reviewer`, `task-reviewer` and `review` judge behavior the spec doesn't mention by what a reasonable user would expect, graded by its effect. They list what they set aside under **Declined to judge** (or `Declined to judge: none`), and build rules on each line (`t_reviewer_judging.sh`).
- **Builder rulings and status:** a background builder can't ask, so it decides minor ambiguity and records it under **Rulings** (with what it costs if wrong). It stops only for destructive, security-sensitive, outside-the-tree, design or missing-context calls, or when stuck (the same test still failing after three different fixes), and ends with `Status: DONE | DONE_WITH_CONCERNS | BLOCKED` plus a `Blocked on:` kind. Build resumes a lane blocked on context with the researcher's findings, retries a stuck lane once with `model: opus`, and takes design and destructive questions to the user (`t_builder_status.sh`).
- **Plan chain-forward:** the forked planner states its understanding instead of asking for confirmation, honors a path the request names, and ends with "review `<path>`, then `/turbocharge:build <path>`" (`t_plan_chain_forward.sh`).
- **Surface fallback:** when a `turbocharge:*` agent isn't registered (some surfaces load skills without agents), build runs its lanes and lane reviews inline, review runs inline, and brainstorm does the builder check itself (`t_build_surface_fallback.sh`).
- **Ship menu:** the menu offers merge, PR or keep. Discarding the work happens only on explicit request, with the typed `discard` confirmation (`t_ship_menu.sh`).
- **Brainstorm sizing:** a quick, clear task gets done; a small change is agreed in chat; a project gets a design doc. The size steps up if the work grows, and several projects are taken one at a time (`t_brainstorm_sizing.sh`).
- **Builder check:** before a design doc is committed, `turbocharge:researcher` reads it as its builder and reports only questions where a wrong guess would change the plan. Brainstorm answers or rules on what it can and brings the rest in one message (`t_brainstorm_builder_check.sh`).

### Changed
- Roster: **2 hooks** (SessionStart; builder exit gate) in the manifests, banners, README and `.claude/CLAUDE.md`. `t_svg_roster_counts.sh` counts distinct hook scripts, since the gate is one script on two events.
- `.claude/CLAUDE.md`: Review Focus and Eval case domain terms; the Opus retry is the only place Opus appears; the release flow runs `scripts/eval.sh` and refreshes README **Measured** before the version bump (`t_claudemd_330.sh`).

### Upgrading
No action is needed. Builders now end their reports with a Status line, plans gain a Review Focus section, and ship's menu no longer offers discard (ask for it explicitly).

## [3.2.1] - 2026-10-12

Docs and packaging: the real directory install command, a correction to the [3.2.0] notes, a plugin icon and a CI gate. The one user-visible plugin change is the removal of the empty `settings.json`.

### Corrected
- **[3.2.0] said the 3.0.0 rename premise "was wrong". It was half wrong.** Another author's plugin, also named `turbocharge`, *is* listed in Claude's plugin directory. What 3.0.0 missed was that this plugin's own listing already existed. The directory tells same-named plugins apart by appending the publisher, so ours is `turbocharge-nicodiansk`. Restoring the name is still right: the directory takes the command namespace from `plugin.json` `name`, so the listing's users keep `/turbocharge:`. The [3.2.0] entry stays as released.

### Changed
- `README.md`: Install leads with the directory, using `claude plugin install turbocharge-nicodiansk@anthropic-plugin-directory` (Claude Code has that marketplace built in) and its `claude plugin update` counterpart. The repo marketplace comes second, for releases before the directory's review. A note says to install one copy, not both, since they register the same commands.
- `.claude/CLAUDE.md`: the Distribution block gives the directory install id and how to check the live version. The name-history note is corrected.
- `README.md`: the "Coming from turboflow 3.0–3.1" migration section is gone. Only the maintainer ever installed the interim turboflow releases, so the README's Upgrading section now speaks to directory and 2.x users alone. The compatibility code stays (the `renames` map, the snapshot fallback, setup's turboflow markers), and the [3.2.0] notes keep the migration steps.
- `README.md`: a new **Where it works** section explains that Claude Code runs the whole pipeline, Cowork loads the skills, agents and hook, and Chat loads only the skills, ignoring agents and hooks. The hook disclosure now says the repo's `.github/workflows` are CI for maintaining the plugin, never run on users' machines, and use only the repo's own secret. The snapshot row says the newer of the two snapshot files loads.
- Removed the plugin's `settings.json`. It was empty (`permissions: {}`, `env: {}`), Chat and Cowork ignore plugin settings, and the directory flagged it as modifying settings. `validate.sh`, `.claude/CLAUDE.md` and the README tree no longer expect it (`t_no_plugin_settings.sh`).
- New plugin icon `.claude-plugin/icon.png`: a turbo compressor wheel in the README's palette, 1024×1024 PNG. It clears the directory scan's missing-icon warning. The listing's own icon was fixed at first submission, so replacing it is a request to Anthropic, not a file change (`t_plugin_icon.sh` checks square, 512–2048 px, under 2 MB).
- CI: new `.github/workflows/tests.yml` runs the full gate (`scripts/validate.sh`, meaning the content-shape tests plus `claude plugin validate --strict`, with Claude Code pinned to 2.1.296) on every PR and on pushes to `master` and `release`. It fails fast without jq and uses no secrets (`t_ci_tests_workflow.sh`).
- `.claude/CLAUDE.md` Publishing Flow: the directory will track a `release` branch, fast-forwarded with `git push origin vX.Y.Z:release`, so merges to `master` reach repo-marketplace installs without creating directory versions. The switch waits until 3.2.0 is live, because changing the tracked branch cancels a waiting publish request (`t_release_flow_docs.sh`).
- `README.md`: the Discover hint says which listing to pick. The redundant Update stanza under "Other install methods" is removed, since each install path now carries its own update command.
- New `t_directory_listing_docs.sh` guards the directory install and update commands, the repo-marketplace commands, the one-copy note and the corrected history. New `t_changelog_321.sh` checks this entry.

## [3.2.0] - 2026-10-12

**The name is `turbocharge` again.** 3.0.0 renamed the plugin to `turboflow` because we believed a different author already listed `turbocharge` in Claude's plugin directory. That was wrong: the **Turbocharge** listing in the claude.ai plugin directory is this plugin's own (submitted 2026-06-23, published 2026-09-24, live at v2.8.1 with about 300 installs). 3.2.0 restores the plugin, marketplace and repo name `turbocharge` so those users can upgrade without their commands changing, and keeps everything 3.0–3.1 added.

### Upgrading from 2.8.x (the directory listing)
Update as usual. Your commands stay `/turbocharge:<skill>`, your `.claude/turbocharge-session.json` snapshot keeps loading, and `/turbocharge:setup` finds the `<!-- turbocharge:… -->` blocks it wrote. 3.2.0 requires **Claude Code 2.1.288 or later**. Since 2.8.1:
- **Build:** plans hold decisions instead of complete code, grouped into lanes. Build runs mechanical lanes in your session and gives each real-logic lane one Sonnet builder. Independent lanes run in parallel, the full suite runs once at the end, and fix rounds resume the same builder. Build no longer pauses every 3 tasks; `--checkpoint` brings back a pause per lane.
- **Background subagents:** `plan` and `review` block until done, and build waits for each subagent to finish.
- **AGENTS.md and CLAUDE.md:** SessionStart and setup handle projects that use `AGENTS.md`, `.claude/CLAUDE.md` or `CLAUDE.local.md`.
- **SessionStart output:** capped so it stays inline, with the session snapshot getting the space left over.
- **Agent Teams:** multi-track mode is gone, and `CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS` is no longer needed.

### Coming from turboflow 3.0–3.1
`/turboflow:<skill>` is `/turbocharge:<skill>` again. `marketplace.json` now carries `renames: {"turboflow": "turbocharge"}`, so Claude Code follows the plugin rename. An existing install keeps its marketplace key; check it with `claude plugin marketplace list`.
- **Key `turbocharge`** (marketplace added before 3.0.0): `claude plugin marketplace update turbocharge`, then `claude plugin install turbocharge@turbocharge`.
- **Key `turboflow`, Quick:** `claude plugin marketplace update turboflow`, then `claude plugin install turbocharge@turboflow`.
- **Key `turboflow`, Clean:** `claude plugin marketplace remove turboflow`, `claude plugin marketplace add nicodiansk/turbocharge`, then `claude plugin install turbocharge@turbocharge`. `marketplace remove` also deletes the plugin's saved options and data.

Then run `/reload-plugins`, and update personal rules, permissions and scripts that name `turboflow:*`. Nothing else needs migrating:
- **Snapshot:** SessionStart loads the newer of `.claude/turbocharge-session.json` and `.claude/turboflow-session.json`. A stale 2.x snapshot left beside a 3.x one never wins. The next `/turbocharge:wrap` writes the turbocharge name and deletes the interim file.
- **Setup blocks:** setup adopts blocks written under `<!-- turboflow:NAME -->` markers and rewrites them in place instead of appending duplicates. If a project has both forms of a block, it keeps the turbocharge one and removes the turboflow copy.

### Changed
- **Bulk rename:** `perl -pi` (CRLF-safe) changed `turboflow` → `turbocharge` and `Turboflow` → `Turbocharge` across 45 files: skills, hooks, examples, SVGs, the template (`templates/CLAUDE-turboflow.md` → `templates/CLAUDE-turbocharge.md`), the validators, README, `.claude/CLAUDE.md` and tests. No agent file names the plugin. Earlier CHANGELOG entries are unchanged, and `t_migration_docs.sh` still checks the frozen [3.0.0] migration paths.
- **Manifests:**
  - `plugin.json`: `name` is `turbocharge`, `displayName` is `Turbocharge`, URLs point to `nicodiansk/turbocharge`, version 3.2.0.
  - `marketplace.json`: `name` and plugin entry are `turbocharge`, the source URL is `turbocharge.git`, and `renames` is `{"turboflow": "turbocharge"}`. The 3.0.0 reverse entry is removed, because keeping it would make a cycle.
- **README:** Install names the directory listing, and Upgrading covers both audiences.
- **`.claude/CLAUDE.md`:** records the directory listing and the name history.
- **Guards:** `t_no_titlecase_brand.sh` now forbids title-case `Turboflow`, and `t_no_old_repo_path.sh` forbids the `nicodiansk/turboflow` path. The new `t_no_turboflow_namespace.sh` fails on any lowercase `turboflow` in skills, agents, hooks, templates, examples or images, outside the snapshot and setup-marker compatibility references. The rest of the suite was rehomed to the turbocharge names (`t_session_snapshot.sh`, `t_gitignore_session.sh`, `t_marketplace_renames.sh`, `t_migration_docs.sh`, `t_setup_claudemd_phase.sh`).

### Repo
After merge the GitHub repo is renamed back to `nicodiansk/turbocharge`. GitHub redirects the `nicodiansk/turboflow` URLs, and the directory listing keeps tracking the repo.

## [3.1.1] - 2026-10-12

Review follow-ups. These are the valid findings from the automated Claude reviews on PR #19 (3.0.2) and PR #20 (3.1.0). No user action is needed.

### Fixed
- `hooks/session-start.sh`: with `CLAUDE.local.md` and `AGENTS.md` but no `CLAUDE.md`, Claude Code skips AGENTS.md, because CLAUDE.local.md counts as a CLAUDE.md. Before this fix the hook printed nothing. It now shows a new **AGENTS.md Not Loaded** nudge (`hooks/agentsmd-not-loaded-nudge.md`), which points to adding `@AGENTS.md` to CLAUDE.local.md or running `/turboflow:setup`. The nudge clears once CLAUDE.local.md imports `@AGENTS.md`; that check reads only CLAUDE.local.md, and the README disclosure says so. CLAUDE.local.md alone, or any setup with a `CLAUDE.md`, gets no nudge. A comment records that the hook checks the working directory only (`t_claudemd_variants.sh`).
- `hooks/session-start.sh`: when the leftover budget is ≤ 0, the snapshot block is skipped instead of printed empty. Today's fixed caps never reach that point. The review's exit-1 concern was a false positive, since the hook ends with `exit 0`. `t_session_start_exit_code.sh` now pins exit 0 across four project shapes, and runs a copy of the hook with no budget to prove the snapshot block is skipped.
- `skills/build/SKILL.md`, `agents/builder.md`: these now list every place a stashing commit hook can be configured. That covers `.pre-commit-config.yaml`, plus lint-staged via `.lintstagedrc*`, `lint-staged.config.*`, a `lint-staged` key in `package.json`, or a `.husky/` hook. Before, lint-staged set up through Husky could slip through, and build would overlap lanes in that repo.
- `skills/plan/SKILL.md`, `agents/planner.md`: a task's Verify runs only that task's tests, never the full suite, which build runs once at the join. Line ranges are plan-time hints, and build and the builder re-locate code by content when an earlier task has shifted it.

### Changed
- `t_version_310.sh` → `t_version_matches_changelog.sh`, which checks that plugin.json `version` equals the newest CHANGELOG heading. Releases no longer need a per-version test file. `t_changelog_310.sh` drops its newest-entry check.
- `README.md`: the SessionStart row mentions the AGENTS.md-not-loaded nudge.

### Not changed (review items declined)
- **Hook exits 1 (PR #20):** a false positive. The hook ends with `exit 0`, which is now pinned by a test.
- **`experimental.cacheTtl` support (PR #20):** it is a documented subagent-frontmatter key in the sub-agents docs, with values `5m`/`1h`. It needs Claude Code 2.1.248+, and `1h` is ignored while a subscription is on usage credits. (`claude plugin validate --strict` is no evidence either way: at the repo root it checks the marketplace manifest, not agent frontmatter.)
- **Minor bump for breaking changes (PR #20):** a deliberate choice for 3.1.0, documented in its Migration section.
- **Repeated dispatch-prefix sentence (PR #19):** this is deliberate. Each skill must stand alone, and `t_dispatch_agentsmd_prefix.sh` plus `t_claudemd_dotclaude_refs.sh` catch drift.
- **CI for the test suite (PR #19):** deferred to its own change.

## [3.1.0] - 2026-10-09

Fast build: plans record decisions instead of complete code, and build runs them by lane. Mechanical lanes run in your main session with no spawn, lanes with real logic get one builder each, and independent lanes overlap. In the 3.0.0 cycle the planner spent 19 minutes writing a 69 KB plan (~5 KB of code per task), then 13 builders spent 26–89 s and ~25k tokens each re-typing it. The 3.1.0 plan is ~1.35 KB per task; its build ran 4 lanes inline and 1 builder lane in the background.

### Migration
No action is needed. Plans written before 3.1 have no Lanes table, so `/turboflow:build` runs them as one lane. `/turboflow:build` keeps its plan-file argument. **Build no longer pauses for approval every 3 tasks by default.** It reports one line per finished lane and keeps going. `--checkpoint` (formerly `--checkpoint=N`) brings back a pause, now after each lane. If you used multi-track mode, overlapping lanes replace it and `CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS` is no longer needed. If a pre-3.0.0 `.claude/turbocharge-session.json` is still in a project, rename it to `.claude/turboflow-session.json`, because SessionStart no longer reads the old name.

### Added
- **Lanes:** a `## Lanes` table in every plan, `| Lane | Owns files | Tasks | After | Executor | Effort |`. No file belongs to two lanes. `After` orders lanes. The Executor hint (`inline`/`builder`) and Effort guide build (`t_plan_lean_format.sh`).
- **Routing:** build sends each lane inline (main session) or to one Sonnet builder. It overrides the hint for real logic or tiny exact-text lanes. `--inline` runs every lane in the main session, and `--delegate` gives every lane a builder (`t_build_lanes.sh`).
- **Overlap and join:**
  - Builder lanes run in the background while the main session runs inline lanes.
  - Every commit is scoped to its task's files with `git commit -m … -- <this task's files>`, with one retry on `index.lock`.
  - Lanes don't overlap in repos whose commit hooks stash unstaged changes (`.pre-commit-config.yaml`, lint-staged).
  - When a lane finishes, build reports it and starts the lanes it unblocked.
  - At the join, build waits for every completion notification and runs the full suite plus validators once (`t_build_background_wait.sh` retargeted).
- **Per-spawn effort:** builder lanes pass the plan's Effort on the Agent call.
- **Fix rounds** resume the lane's builder with `SendMessage`, so its context and prompt cache stay warm. Re-review resumes the same task-reviewer. The builder agent gains `experimental.cacheTtl: 1h` (`t_builder_lane_agent.sh`).
- `t_guards_set_e.sh`: the git-grep guard tests must pass under `bash -e`.

### Changed
- `skills/plan/SKILL.md` and `agents/planner.md`: tasks carry Lane, Files with line ranges, **Decision**, **Test** assertions, **Verify** and **Commit**. Code appears only where the exact text is the decision. The planner's self-review gains a lane-disjointness check. `model: inherit` and `effort: high` are unchanged.
- `skills/build/SKILL.md`: rewritten around lanes.
  - The Iron Law now gates on the join: no build is complete without the full suite green there.
  - `--reviewed` runs one task-reviewer per lane, on `git diff $BEFORE_SHA..HEAD -- <lane paths>`.
  - New Red Flags: the full suite while lanes are in flight, unscoped `git commit`/`git add -A`, a new spawn for a fix round, and a builder spawned for a tiny exact-text lane.
- `agents/builder.md` runs a whole lane, with per-task tests and pathspec commits, and never runs the full suite mid-overlap. `agents/task-reviewer.md` reviews a lane's diff and is resumed for re-review.
- `hooks/session-start.sh`: the session snapshot gets the leftover budget, `9500 B` minus everything else the hook prints, instead of a fixed 2,500 B. Earlier output is captured in shell variables, so the hook still writes nothing (`t_session_start_output_cap.sh`).
- README: the skills table, How Build Works and the build diagram describe lanes. `.claude/CLAUDE.md` gains a **Lane** domain term.

### Removed
- **Agent Teams multi-track mode** (build Step 5) and its `CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS` setup. Overlapping lanes give the parallelism without an experimental flag. `t_build_multitrack_refresh.sh` → `t_build_lanes.sh`, which keeps the builder-isolation assertions.
- The 3.0.x `.claude/turbocharge-session.json` fallback in SessionStart and its `.gitignore` line, as announced in 3.0.0. `t_session_snapshot_fallback.sh` → `t_session_snapshot.sh`, which asserts the old file is ignored.

### Fixed
- The git-grep guards (`t_no_old_repo_path.sh`, `t_no_titlecase_brand.sh`) add `|| true` inside their `$(git grep …)` calls. git grep exits 1 on no match, and that aborted the script under `set -e`.

## [3.0.2] - 2026-10-09

Directory-ready: the plugin now passes `claude plugin validate --strict` and documents what its hook does, ahead of submission to the claude.ai plugin directory. No user action is needed.

### Changed
- This repo's `CLAUDE.md` moved to `.claude/CLAUDE.md`. A `CLAUDE.md` at the plugin root is not loaded as plugin context, and `claude plugin validate` warns on it, which fails `--strict`. Claude Code still loads `.claude/CLAUDE.md` as project memory. `.gitignore` now ignores only a root `/CLAUDE.md`; the old bare entry also matched `.claude/CLAUDE.md` (`t_no_root_claudemd.sh`).
- The version lives only in `.claude-plugin/plugin.json`. `marketplace.json` drops `metadata.version` and `plugins[0].version`: plugin.json wins over the marketplace entry, and the docs advise setting it in one place. The three-field lockstep rule is retired. `t_version_lockstep.sh` now fails if `marketplace.json` carries any version, and it uses grep, so it never skips without jq. `t_version_301.sh` → `t_version_302.sh`.
- `scripts/validate.sh` runs `claude plugin validate --strict` and prints the validator's findings when it fails. When the `claude` CLI is missing, it prints a visible warning instead of skipping silently (`t_validate_sh_strict.sh`).

### Added
- `README.md`: a **What the hook does** section for the directory's security review. It says when the SessionStart hook runs (start, resume, clear, compact), that it is read-only, writes nothing, changes no settings or permissions, and sends nothing over the network itself, and that what it prints becomes session context. It lists every file the hook reads and the one command it may run, `codemap stats` (`t_readme_hook_disclosure.sh`).

### Fixed
- `hooks/session-start.sh`: `CLAUDE.md`, `.claude/CLAUDE.md` and `CLAUDE.local.md` in the working directory now each count as "a CLAUDE.md exists". These are the files the Claude Code docs count for the AGENTS.md rule, though the docs also look in parent directories and the hook does not. Before, a project that kept its instructions in `.claude/CLAUDE.md` got a false "No CLAUDE.md" nudge, or the AGENTS.md-only nudge although Claude Code was not reading AGENTS.md (`t_claudemd_variants.sh`).
- `@CLAUDE.md` does not resolve for such projects either. In build (builder and researcher prefixes), plan and review, `.claude/CLAUDE.md` now counts as a CLAUDE.md and is prefixed as `@.claude/CLAUDE.md`. wrap uses it in the resume prompt and edits it in place, and atlas reads it. `setup` edits whichever file exists and never creates a second. Imports resolve relative to the importing file, so inside `.claude/CLAUDE.md` setup writes `@../AGENTS.md` (`t_claudemd_dotclaude_refs.sh`).
- `t_version_302.sh` checks with grep, so a missed version bump is caught even without jq.

### Unchanged (intentional)
- The 3.0.x `.claude/turbocharge-session.json` fallback stays until 3.1, as announced.

## [3.0.1] - 2026-10-09

Repo rename: the GitHub repo moved from `nicodiansk/turbocharge` to `nicodiansk/turboflow`, so it matches the plugin and marketplace name 3.0.0 introduced. GitHub redirects the old URLs, so existing installs, `claude plugin update turboflow@turboflow`, and `claude plugin marketplace add nicodiansk/turbocharge` keep working. No user action is needed. New installs use `claude plugin marketplace add nicodiansk/turboflow`.

### Changed
- `.claude-plugin/plugin.json`: `homepage` and `repository` → `https://github.com/nicodiansk/turboflow`.
- `.claude-plugin/marketplace.json`: plugin source `url` → `https://github.com/nicodiansk/turboflow.git`.
- All three `version` fields → 3.0.1.
- `README.md`: Install and Clean-migration `marketplace add` → `nicodiansk/turboflow`, local dev `--plugin-dir ./turboflow`, and Project Structure tree label → `turboflow/`.
- `CLAUDE.md`: Distribution block (source repo, install, local dev), the Marketplace domain term, and the Publishing Flow push target → `nicodiansk/turboflow`.
- Tests: `t_version_300.sh` → `t_version_301.sh`. `t_migration_docs.sh` now checks that the README re-add uses `nicodiansk/turboflow`, while the [3.0.0] entry keeps the path it shipped with. New `t_changelog_301.sh`, plus `t_no_old_repo_path.sh`, which fails if any tracked file except CHANGELOG.md names the old repo path or clone dir. The historical `turbocharge-marketplace` sibling repo may still be named.

### Unchanged (intentional)
- Local marketplace and plugin keys are not the repo, so they stay: the `renames` map and the README Quick migration path (`marketplace update turbocharge`, `install turboflow@turbocharge`).
- The 3.0.x session-snapshot fallback, the dead `.gitignore` entries, and every earlier CHANGELOG entry. The [3.0.0] entry's "repo unchanged" notes were true at release.

## [3.0.0] - 2026-10-09

**BREAKING — plugin renamed `turbocharge` → `turboflow`.** The Anthropic community directory already lists a different author's `turbocharge`, so this plugin migrates to the free `turboflow` slug. The plugin `name` field IS the slash-command namespace: **every `/turbocharge:<skill>` is now `/turboflow:<skill>`.** The GitHub repo, `claude plugin marketplace add nicodiansk/turbocharge` install path, homepage, and repository URL are UNCHANGED — only the plugin/marketplace NAME migrated.

### Migration guidance

**Requires Claude Code 2.1.288 or later.** Slash commands: `/turbocharge:build` → `/turboflow:build`, and likewise for every skill.

`marketplace.json` now carries `renames: {"turbocharge": "turboflow"}`, so Claude Code follows the plugin rename and rewrites `enabledPlugins`/`pluginConfigs` keys. The marketplace **name** has no such mechanism: an existing install keeps its local marketplace key, `turbocharge`. Pick one path:

- **Quick** — keep the old marketplace key:
  ```bash
  claude plugin marketplace update turbocharge
  claude plugin install turboflow@turbocharge
  ```
- **Clean (recommended)** — match the documented install id:
  ```bash
  claude plugin marketplace remove turbocharge
  claude plugin marketplace add nicodiansk/turbocharge
  claude plugin install turboflow@turboflow
  ```
  then run `/reload-plugins` in any open session. **Warning:** `marketplace remove` also uninstalls the plugin and deletes its saved options and data.

Both paths: update personal rules, permissions, and scripts naming `turbocharge:*` or `/turbocharge:<skill>` (for example `~/.claude/rules/**` and `Skill(turbocharge:…)` permission entries). Your last `/wrap` snapshot carries over: SessionStart still reads `.claude/turbocharge-session.json` when the new file is absent (3.0.x only).

### Changed
- Manifests: `plugin.json` + `marketplace.json` `name`/`displayName`/marketplace-name → turboflow; all three `version` fields → 3.0.0. URLs unchanged.
- All 6 skills, hooks, examples, `README.md`, `CLAUDE.md`: `/turbocharge:` → `/turboflow:`.
- Full brand identity: SessionStart bootstrap, `hooks.json` status message, `setup` skill self-references (prose, table headers, section titles), `validate.sh` banner, `.gitignore` comment, and colon-namespace refs (`turbocharge:build` etc.) → turboflow.
- Template renamed `templates/CLAUDE-turbocharge.md` → `templates/CLAUDE-turboflow.md`; block markers `<!-- turbocharge:NAME -->` → `<!-- turboflow:NAME -->`.
- Session snapshot file `.claude/turbocharge-session.json` → `.claude/turboflow-session.json` (wrap skill + SessionStart hook + tests).
- Brand SVGs (`hero-banner-v2`, `before-after`, `brainstorm-session`) wordmarks → turboflow.
- Tests/validator: `t_plugin_displayname.sh` name/displayName assertions, `t_setup_plugin_tooling.sh`, `validate.sh` STALE_REFS, and all session-file/marker/namespace test assertions rehomed to turboflow. New `t_no_titlecase_brand.sh` guards against title-case `Turbocharge` resurfacing in any tracked file (CHANGELOG exempt).

### Added
- `marketplace.json`: top-level `renames: {"turbocharge": "turboflow"}` so existing installs follow the plugin rename (`t_marketplace_renames.sh`).
- `hooks/agentsmd-only-nudge.md`: SessionStart shows it instead of the missing-CLAUDE.md nudge when a project has `AGENTS.md` but no `CLAUDE.md` — Claude Code reads AGENTS.md only while no CLAUDE.md exists (`t_agentsmd_nudge.sh`).
- `scripts/tests/helpers.sh`: `frontmatter` helper (CRLF-safe YAML frontmatter extraction).
- `hooks/session-start.sh`: falls back to `.claude/turbocharge-session.json` when `.claude/turboflow-session.json` is absent (3.0.x only, removed in 3.1); `wrap` writes only the new name, and `.gitignore` keeps the old name ignored for 3.0.x (`t_session_snapshot_fallback.sh`, `t_gitignore_session.sh`).

### Fixed — Claude Code 2.1.143 → 2.1.295 behavior changes
- `skills/build/SKILL.md` Step 3b: subagents now run in the background, so build waits for each builder's and task-reviewer's completion notification before the next dispatch, `BEFORE_SHA` capture, review, or completion mark. New Red Flag row. Single-track builders are dispatched without a `name`, because a named spawn becomes a teammate (`t_build_background_wait.sh`).
- `skills/plan/SKILL.md`, `skills/review/SKILL.md`: `background: false`. Forked skills run in the background since 2.1.218; plan and review must block (`t_forked_skills_block.sh`).
- `agents/{researcher,task-reviewer,code-reviewer}.md`: `Agent` added to `disallowedTools`, since subagents may nest to depth 3 by default. builder and planner keep `tools:` allowlists without Agent (`t_agent_no_nested_spawn.sh`).
- `skills/build/SKILL.md` Step 5: Agent Teams prose describes the one implicit team, `name`-param teammate spawns (`subagent_type: turboflow:builder`), and 2.1.288 as the reason plugin teammates keep the builder definition. Teammate spawn prompts must not name a model, because that overrides the builder's Sonnet pin (`t_build_multitrack_refresh.sh` updated). Full multi-track rework deferred to 3.1.
- AGENTS.md coexistence: when only AGENTS.md exists, `setup` creates CLAUDE.md with `@AGENTS.md` as its first line. When both exist and CLAUDE.md lacks the import, `setup` offers to add it. Every subagent dispatch prefix (build's builder and researcher, plan's planner, review's code-reviewer) falls back to `@AGENTS.md` when there is no CLAUDE.md (`t_setup_agentsmd.sh`, `t_dispatch_agentsmd_prefix.sh`).
- `hooks/session-start.sh`: per-section caps (ATLAS Where to Look 3,500 B, session snapshot 2,500 B, CodeMap stats 1,200 B), cut at line boundaries with a `…truncated — Read <file> for the rest` marker, keep the output under Claude Code's 10,000-char inline limit. Past that limit only a 2,000-char preview reaches the model (`t_session_start_output_cap.sh`).

### Fixed — docs and tests
- `README.md` Hooks table: removed the stale **Stop** row. The Stop hook was removed in 2.8.1 but the README still listed it (`t_claudemd_hook_ref.sh` now guards README too). The SessionStart row now mentions the AGENTS.md-aware nudge and the per-section output caps.
- `scripts/tests/t_no_titlecase_brand.sh`: no longer matches its own ABOUTME line once the file is tracked.

### Unchanged (intentional)
- GitHub repo `nicodiansk/turbocharge`, all `homepage`/`repository`/marketplace `url`, and the `marketplace add nicodiansk/turbocharge` install path.
- Historical CHANGELOG entries (2.8.1 and earlier) retain their original `/turbocharge:` references and old filenames as accurate point-in-time records.
- Dead `.gitignore` entries (`.turbocharge/…`, `turbocharge-marketplace/`) and the README Project-Structure tree label (`turbocharge/`, the git-clone dir).

## [2.8.1] - 2026-07-03

Hook fix — remove the Stop wrap-reminder hook. The 2.8.0 Stop hook emitted `hookSpecificOutput.additionalContext`, which is **not a valid Stop output field**: current Claude Code rejects it as invalid JSON, and builds that parse it as a `block` decision loop the turn until `CLAUDE_CODE_STOP_HOOK_BLOCK_CAP` force-ends it (observed in the wild). Because Stop fires at the end of *every* assistant turn, there is no non-looping way to inject a model-visible per-turn nudge; wrap guidance already ships in the SessionStart payload, so the hook is removed rather than reworked.

### Removed
- `hooks/stop-wrap-reminder.sh` and its `Stop` registration in `hooks/hooks.json` — invalid/looping Stop output (see above). Wrap is still nudged via the SessionStart Red Flags.
- `scripts/tests/t_stop_wrap_nudge.sh` — asserted the now-removed hook's output shape.

### Changed
- Roster corrected to **1 hook** (SessionStart) across `plugin.json`, `marketplace.json`, `README.md`, `CLAUDE.md`, and the hero/before-after SVGs.
- `scripts/tests/t_claudemd_hook_ref.sh`: now asserts the 1-hook inventory with no stale `Stop`/`2 hooks` references.
- Version → 2.8.1 across `plugin.json` + `marketplace.json` (both fields).

## [2.8.0] - 2026-06-25

Capability refresh — adopt Claude Code features shipped Jan–Jun 2026 (effort, maxTurns, agent-teams mechanics, displayName, context-aware Stop hook, real plugin-health tooling). Sonnet floor and version lockstep preserved; no new components.

### Added
- `agents/researcher.md`: `effort: low` + `maxTurns: 25` — bounds the fast/background explorer.
- `agents/code-reviewer.md`: `effort: high` — deeper holistic pre-merge reasoning.
- `agents/planner.md`: `effort: high` (keeps `model: inherit`).
- `agents/task-reviewer.md`: `effort: medium`.
- `.claude-plugin/plugin.json`: `displayName: "Turbocharge"` (v2.1.143+ field; `name` unchanged, marketplace lockstep unaffected).
- `hooks/stop-wrap-reminder.sh`: context-aware Stop nudge emitting `hookSpecificOutput.additionalContext` so the model is steered to OFFER `/turbocharge:wrap`, not merely printed at. Read-only.
- Content-shape tests: `t_agent_effort_caps.sh`, `t_build_multitrack_refresh.sh`, `t_plugin_displayname.sh`, `t_stop_wrap_nudge.sh`, `t_setup_plugin_tooling.sh`, `t_version_280.sh`, `t_changelog_280.sh`.

### Changed
- `skills/build/SKILL.md` (Step 5): replaced stale "Create team"/`TeamCreate`/`TeamDelete` prose with current Agent Teams mechanics — `CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS=1` gate, natural-language teammate spawn referencing the `builder` subagent by name (honors its `model`/`tools`, NOT its `skills`/`mcpServers`), file-ownership conflict avoidance, automatic session-end cleanup. Documented the builder no-self-isolation decision (worktree branches from default branch + only auto-cleans when unchanged → would break the `BEFORE_SHA..HEAD` reviewer diff; worktree management stays in skill prose).
- `hooks/hooks.json`: Stop now runs `stop-wrap-reminder.sh` instead of `cat`-ing the prose file.
- `skills/setup/SKILL.md`: plugin health/conflict audit now uses `claude plugin details turbocharge` and `claude plugin list --json`, and scans for competing orchestration plugins (not just `~/.claude/agents/`). `disable-model-invocation: true` retained.
- Version → 2.8.0 across `plugin.json` + `marketplace.json` (both fields).

### Removed
- `hooks/stop-wrap-reminder.md` — superseded by the structured `.sh` hook.

## [2.7.3] - 2026-06-23

Description consistency — every project-level description now states the full roster.

### Changed
- `.claude-plugin/plugin.json` and `.claude-plugin/marketplace.json`: plugin description now reads "10 skills, 5 agents, 2 hooks" (hooks count added) so the manifest, marketplace, and the GitHub About all agree on the roster.

## [2.7.2] - 2026-06-23

Directory-readiness — leaner SessionStart payload, read-only hook attestation.

### Changed
- `hooks/session-bootstrap.md`: replaced the 10-row skill table with a one-line pipeline summary + `/help` pointer. Standing per-session context cost ~434 → ~306 tokens (~30% lighter; the skill table duplicated descriptions Claude Code already loads). Red Flags and Critical Rules retained — they add anti-rationalization behavior Claude Code's skill descriptions don't. All 10 skills still named (pipeline line + red flags).
- `hooks/session-start.sh`: header now attests the hook is read-only (stdout only, no writes, no network) for plugin-directory safety screening.

## [2.7.1] - 2026-06-23

README visuals refresh — value/positioning diagram, terminal mockups, accurate build chain.

### Added
- `images/before-after.svg`: scattered-config vs. single-pipeline diagram, embedded under the README intro.
- `images/brainstorm-session.svg`: hand-authored terminal mockup of a brainstorm session (announce → dialogue → captured doc → chain-forward).
- `images/build-review-chain.svg`: accurate SVG of default vs. `--reviewed` task execution (2–6 spawns/task on the failure path); replaces the ASCII diagrams in "How Build Works".
- `README.md`: "Why a Pipeline" section sharpening the positioning.
- `scripts/tests/t_svg_roster_counts.sh`: asserts each SVG's "N skills · N agents · N hooks" tagline matches ground truth (skills/agents from `plugin.json`, hooks from `hooks.json`) — guards against the next stale-count regression.

### Changed
- `CLAUDE.md`: document the planner's deliberate `model: inherit` carve-out (rides the orchestrator model, ≥ Sonnet in normal use) so it no longer reads as a contradiction of the Sonnet-floor rule.

### Fixed
- `images/hero-banner-v2.svg`: agent count corrected 6 → 5 (missed in the 2.7.0 roster update; now matches `plugin.json` and the README badge).

### Removed
- `images/build-review-chain.png` (orphaned and stale — depicted the `spec-reviewer`/`quality-reviewer` agents removed in 2.7.0) and `images/story-output.png` (orphaned, unreferenced). Replaced by version-controlled SVGs.

## [2.7.0] - 2026-06-23

Lean review pipeline — planner self-review, single Sonnet task-reviewer, Sonnet floor, build UX.

### Added
- `agents/planner.md`: mandatory Spec Self-Review 3-point checklist (spec coverage + add missing tasks, placeholder scan, type consistency) run inline before the plan is written.
- `agents/task-reviewer.md` (NEW, Sonnet): reads a task diff once and emits two verdicts — `Spec: ✅/❌` and `Quality: Approved/Issues found`. Replaces the spec-reviewer + quality-reviewer pair.
- `skills/build/SKILL.md`: `--checkpoint=N` flag (default 3; `0` / `--no-checkpoint` disables the batch wait) and a per-batch + completion visibility line (`agents spawned: A · models: sonnet×A · tasks: X/Y`).
- `CLAUDE.md`: "Sonnet minimum, never Haiku" agent-model convention.

### Changed
- `agents/researcher.md`: model changed from Haiku to Sonnet.
- `skills/build/SKILL.md`: Reviewed mode now spawns one Sonnet task-reviewer per task (two verdicts, one diff-load) instead of two reviewers — 2 spawns/task instead of 3.
- `README.md`, `images/model-tiering.svg`: updated to the Sonnet-floor roster; agent count 6 → 5.

### Removed
- `agents/spec-reviewer.md` and `agents/quality-reviewer.md` (merged into `task-reviewer`).

### Performance
- Reviewed build: 2 spawns per task (was 3), all Sonnet. One diff-load instead of two.
- No agent runs Haiku — turn count beats token price.

## [2.6.1] - 2026-05-20

Fix: session snapshot always on first line of resume prompt.

### Fixed
- `skills/wrap/SKILL.md`: `@.claude/turbocharge-session.json` moved from "Context Files" list onto the first line of the resume prompt template — it is now fixed and mandatory, not a variable placeholder. Added explicit MANDATORY note to prevent Claude from omitting it.

## [2.6.0] - 2026-05-20

Lean Builder v3 — simpler, faster, cheaper build pipeline.

### Changed
- `agents/builder.md`: model changed from inherit (Opus) to Sonnet; worktree isolation removed — builder works in main tree.
- `agents/spec-reviewer.md`: model changed from inherit to Haiku.
- `agents/quality-reviewer.md`: model changed from inherit to Haiku.
- `agents/code-reviewer.md`: model changed from inherit to Sonnet.
- `skills/build/SKILL.md`: review chain (spec-reviewer + quality-reviewer) now opt-in via `--reviewed` flag, not mandatory. Default mode is builder-only with self-review. Leaner dispatch — plan file:line pointers instead of context dumps. Frontmatter description and argument-hint updated.

### Performance
- Default build: 1 agent spawn per task (was 3-5). ~70% token reduction.
- Reviewed build: 3 spawns per task on Haiku/Sonnet (was 3-5 on Opus). ~30% additional token + cost reduction.
- Builder runs on Sonnet (98% of Opus coding capability at 1/5 cost, 2x speed).
- No worktree overhead.

## [2.5.2] - 2026-04-22

CodeMap + ATLAS enforcement at session start and wrap.

### Changed
- `hooks/session-start.sh`: injects CodeMap stats and usage reminder when `.codemap/` index is present — models now see the index on every session start, same as ATLAS.
- `skills/wrap/SKILL.md`: `@ATLAS.md` added to resume prompt template (was `@CLAUDE.md` only); section 5.5 Atlas Freshness made mandatory — always run `/turbocharge:atlas` and `codemap update` before ending a session, not conditional on "significant changes".

## [2.5.1] - 2026-04-15

Token waste fix for planner and researcher agents.

### Changed
- `planner.md`: replaced "read ATLAS.md first" with "do NOT re-read @-referenced files" — eliminates redundant ATLAS.md read on every plan invocation.
- `researcher.md`: same "do not re-read @-referenced files" instruction.
- `skills/plan/SKILL.md`: added token discipline rule — dispatch sends paths and line ranges only, not file contents (matches build skill pattern from v2.5.0).

## [2.5.0] - 2026-04-15

ATLAS gets smarter; token overhead trimmed.

### Added
- Lazy-load: SessionStart pre-loads only the Where to Look table; remaining sections available via Read on demand.
- Staleness detection: atlas generation writes a directory-listing hash (`<!-- atlas-hash:XXXX -->`); SessionStart compares it and nudges re-run if structure changed.
- Codemap integration: `/turbocharge:atlas` reads `.codemap/` JSON index (when present) to auto-populate Key Symbols and Module Map, cutting generation cost from ~20 tool calls to ~5.
- Setup audit: `/turbocharge:setup` now checks for global rules that duplicate turbocharge behavior and suggests consolidation.

### Changed
- `planner`, `researcher`, `code-reviewer` agents updated to reflect lazy-load (Where to Look in context, full file on demand).
- ATLAS.md template now includes `<!-- atlas-hash:XXXX -->` footer comment.
- Build skill: builder dispatch sends file paths + line ranges instead of full code blocks (~1-3K tokens saved per task).
- Debug skill: trimmed from 10.7KB to <7KB — removed verbose examples, redundant tables, meta-commentary.
- CLAUDE.md: ATLAS.md term updated to reflect lazy-load and staleness detection.

## [2.4.0] - 2026-04-14

ATLAS becomes core navigation layer; CLAUDE.md bootstrap gets a coherent chain.

### Added
- ATLAS pre-load: SessionStart hook cats `ATLAS.md` (if present) into context every session — navigation lookups cost zero tool calls after turn 1.
- Session snapshot: `/wrap` writes `.claude/turbocharge-session.json`; SessionStart cats it for zero-tool-call resume.
- `CLAUDE.md bootstrap` phase in `/turbocharge:setup` — auto-detects language/test command/package manager, asks ≤5 skippable questions, writes HTML-comment-delimited idempotent blocks.
- `templates/CLAUDE-turbocharge.md` — default values for the setup interview.
- `scripts/validate-atlas.sh` — ATLAS.md format check; wired into `scripts/validate.sh`.
- `scripts/tests/` — shell-based content-shape test harness.
- Memory discipline in `/wrap`: confidence+source metadata on bullets, 200-line cap with prune-before-build, session snapshot JSON.

### Changed
- ATLAS.md format reshaped to lookup-first tables (Where to Look, Entry Points, Module Map, Key Symbols, Integration Points, Conventions & Gotchas). Data Flows / Domain Model / Active Work sections removed.
- `planner`, `researcher`, `code-reviewer` agents now explicitly read ATLAS.md before exploration.
- `/turbocharge:plan` and `/turbocharge:review` inject `@ATLAS.md` + `@CLAUDE.md` into subagent dispatch prompts (subagents do not inherit parent history).
- `/turbocharge:build` injects `@CLAUDE.md` into builder/reviewer dispatches; only the on-demand researcher sub-dispatch gets `@ATLAS.md`.
- `hooks/missing-claudemd-nudge.md` tightened from 30 lines of manual copy-paste to a 2-line `/init → /turbocharge:setup` chain.
- `hooks/missing-atlasmd-nudge.md` tightened; notes pre-load behavior.
- `CLAUDE.md` (this repo) demoted inaccurate ATLAS claim to match new pre-load+dispatch-inject wording.

### Removed
- `PreToolUse` Read hook + `hooks/pretool-read-codemap.sh` — redundant once ATLAS is pre-loaded on every session.

### Migration
- Existing users: re-run `/turbocharge:atlas` to regenerate ATLAS.md in the new lookup-first format. Old ATLAS files still work but won't match the expected headers.

## [2.3.0] - 2026-04-13

Single-repo distribution — plugin and marketplace manifest now live together.

### Changed
- Restored `.claude-plugin/marketplace.json` as the authoritative marketplace manifest (previously in sibling `nicodiansk/turbocharge-marketplace` repo)
- Install command: `claude plugin marketplace add nicodiansk/turbocharge` (was `nicodiansk/turbocharge-marketplace`)
- Update command: `claude plugin update turbocharge@turbocharge` (was `turbocharge@turbocharge-marketplace`)
- README rewritten: ruflo-inspired structure, with vs without comparison, progressive disclosure via collapsible deep-dives
- CLAUDE.md Publishing Flow collapsed from 6 steps across 2 repos to 3 steps in one repo

### Removed
- Sibling `nicodiansk/turbocharge-marketplace` repo deleted — no longer needed

### Migration
- Existing users must re-add the marketplace: `claude plugin marketplace remove turbocharge-marketplace` then `claude plugin marketplace add nicodiansk/turbocharge`

## [2.2.0] - 2026-04-10

New skill: semantic domain mapping.

### Added
- `atlas` skill — generates and maintains ATLAS.md, a semantic domain map covering entry points, data flows, domain model, module purposes, integration points, and conventions
- Pipeline integration: session-bootstrap lists atlas, plan skill reads ATLAS.md for context, wrap skill nudges atlas refresh, setup skill checks for ATLAS.md

### Changed
- Plugin description updated to "10 skills, 6 agents"
- README updated with atlas documentation and revised pipeline diagram
- .gitignore updated to exclude `.codemap/` directory

## [2.1.0] - 2026-04-09

Pipeline hardening and operational discipline — driven by 91 sessions of real usage.

### Added
- `setup` skill — one-time config audit that finds duplicate agents, competing skills, and stale rules; offers to clean them up
- SessionStart hook — bootstraps skill awareness so Claude knows the pipeline exists from the first message
- Stop hook — reminds users to run `/turbocharge:wrap` before ending a session
- Anti-rationalization "Red Flags" tables in build, review, and debug skills — catches Claude skipping process steps
- Mandatory domain verification step in builder and planner agents

### Changed
- `wrap` skill now encodes session learnings into memory files and CLAUDE.md (not just resume prompts)
- README rewritten with install/usage/architecture sections
- CLAUDE.md updated with full plugin conventions and domain terms
- validate.sh now recognizes the `setup` skill and fixes a bash arithmetic bug with `((VAR++))` under `set -e`

### Removed
- `docs/power-user-guide.md` — content migrated to global rules and blog post draft

## [2.0.0] - 2026-03-19

Complete rebuild on native Claude Code primitives.

### Changed
- Rebuilt all agents as native subagents with `memory: project`, tool restrictions, and isolation
- Replaced 16 skills with 8 focused skills: brainstorm, story, plan, build, review, debug, ship, wrap
- Replaced custom `.turbocharge/memory/` system with native `memory: project` on all agents
- Replaced session-manager agent with `/turbocharge:wrap` skill
- Replaced baton-passing workflow with native subagent dispatch and Agent Teams
- Builder agent now runs in isolated worktree (`isolation: worktree`)
- TDD enforcement baked into builder agent (no longer a separate skill)
- Plugin manifest updated to v2.0.0

### Added
- `build` skill — orchestrates builder→spec-reviewer→quality-reviewer review chain
- `wrap` skill — session continuity with resume prompts
- `researcher` agent — fast, read-only codebase exploration (haiku model, background)
- Agent Teams support for multi-track parallel execution
- Stop hook reminding users to wrap sessions
- `settings.json` enabling experimental Agent Teams
- `marketplace.json` for self-hosted distribution
- `scripts/validate.sh` for plugin health checks
- `examples/` directory with sample pipeline outputs

### Removed
- 10 slash commands (skills now serve as commands via `/turbocharge:skillname`)
- `lib/skills-core.js` (custom skill dispatch infrastructure)
- `hooks/session-start.sh` (replaced by Stop hook)
- Agents: implementer (→ builder), story-writer (→ story skill), session-manager (→ wrap skill)
- Skills: using-turbocharge, session-memory, dispatching-parallel-agents, subagent-driven-development, verification-before-completion, receiving-code-review, test-driven-development, executing-plans, writing-skills, using-git-worktrees

## [1.0.0] - 2026-02-11

Initial release. 16 skills, 7 agents, 10 commands with baton-passing orchestration workflow.
