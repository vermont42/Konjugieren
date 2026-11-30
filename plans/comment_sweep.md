# Comment sweep (one recurring plan for all three apps)

**For:** an orchestrating session (Opus) that runs the sweep through parallel **Sonnet subagents**.
**When:** after any multi-phase implementation plan finishes, or whenever Josh asks. **Not tied to
any one effort:** each run sweeps the comments added since the repo's previous sweep, which the
sweep's own commit marks for the next run to find, and the older comments whose code has changed
since, which are the ones most likely to have become false.

**One copy, three repos.** This file lives in Konjugieren and is the only copy. Conjugar's and
Conjuguer's `CLAUDE.md` point here, as `~/Desktop/workspace/Konjugieren/plans/comment_sweep.md`.
Run the sweep from the root of the repo being swept; read this file where it lives. Nothing in it
is per repo except what is labelled with an app's name, and everything else that differs between
the repos (source roots, tooling folders, test conventions, the commit rule) is read from that
repo's own `CLAUDE.md` or found by the commands in Phase 0.

**Examples are labelled by app** (Konjugieren, Conjugar, Conjuguer). Each illustrates a *class* of
comment; the class is what matters, not the language. Do not look for one app's conventions in
another: Konjugieren's tests mark ablaut with mixed case (`"sAng"`), and the Spanish and French
tests have no such convention, so a camelCase string there (`"passéSimple"`) is an identifier.

## Why this recurs

Implementation sessions write comments for the reader they have, which is themselves in the
middle of a plan. They cite the phase that added the code, the research suggestion it answers
(`T1.3`, `M2`), the decision that chose it (`Decision 4`), and the audit row that found the bug
(`E3 of the Phase 1 audit`). They narrate what changed ("now that the override begins with that
run"). They write `///` blocks that restate a function's name in a sentence. Every one of these is
true on the day it is written and is clutter a month later: the plan is finished, the suggestion
IDs point into a report nobody will reopen, and the narration describes a past the reader never
saw. A single multi-phase plan can add thousands of comment lines. A one-off sweep fixes the tree
once; this plan exists so that the fix is a routine.

**Prevention is cheaper than the sweep.** An implementation plan that carries a comment rule of
its own, and an end-of-phase check of every comment the phase added, does not rebuild the trail.
When writing such a plan, include both and point at the Classes section below.

## Where the rules come from

1. **The swept repo's `CLAUDE.md`, § Comments.** It governs wherever this plan disagrees with it.
   Read it first, every run, because Josh revises it. The three apps' sections say the same thing: in shipping code, comments only for file headers, TODOs,
   hacks or workarounds, and a non-obvious *why* the code cannot state (a linguistic rule, an
   Apple-framework constraint, or a decision whose alternatives look equally reasonable from the
   call site); scripts, harnesses, and one-off tooling are commented generously. Each section
   names that repo's tooling folders, which set the Permissive tier below.
2. **The precedent sweeps**, whose principles are distilled here so that a run need not reread
   them. Each repo has a `plans/sweep_comments.md`: Konjugieren's July declutter and November
   provenance strip, Conjugar's provenance strip (the source of "strip the citation, judge the
   residue"), and Conjuguer's declutter, whose rulings are among the Standing rulings below.
3. **Test-folder conventions**, which sometimes *require* a comment, such as a many-seeds test's
   note on how often the broken draw would pass. They live in Konjugieren's
   `KonjugierenTests/CLAUDE.md`, Conjugar's `.claude/rules/testing.md`, and Conjuguer's
   `.claude/rules/swift_testing.md`. Phase 0 finds them; honor them.
4. **Prose rules** for any comment a sweep rewrites: Konjugieren's `docs/english_writing_style.md`,
   and the prose rule in Conjugar's and Conjuguer's `CLAUDE.md`. All three forbid an em dash
   between two clauses.
5. **The [Standing rulings](#standing-rulings)** below: Josh's answers to past uncertain cases.

## Principles

1. **The governing test.** For each comment that is not a file header, a TODO, or a workaround
   note: **delete it** if its content is already encoded in the code beside it (a label restating
   the identifier, a step narrating the next line, a worked example whose facts are in the test's
   expected value). **Keep it, trimmed if needed,** only when it carries a durable, non-obvious
   *why* that a future reader cannot recover from the code. A keep answers "why is the code like
   this?", never "what does this line do?" or "what did we change?"
2. **Lean toward deletion.** Josh is comment-averse and holds that well-written code explains
   itself. A borderline comment goes.
3. **Strip the citation, then judge the residue.** A provenance token (`Phase 7`, `T2.1`,
   `Decision 4`, `item 20`, `§4.5`, `as the browse plan decided`) comes out first. What remains is
   then judged by Principle 1 on its own merits: keep it if it is a real *why*, and delete it if
   the citation was the only content or the residue merely narrates a past edit.
4. **Comment-only.** No executable code, string literal, or user-facing copy changes. The blank
   lines a deletion leaves behind may be collapsed. The [checker](#the-comment-only-checker)
   proves this mechanically.
5. **Judgment, not regex.** The same phrasing is clutter in one place and a linguistic rule in
   another. Read the code under every comment before deciding.
6. **Batch uncertainty; ask once.** Real doubts are collected across all agents and put to Josh
   together, and each answer that generalizes becomes a Standing ruling.

## Tiers

Assign every swept file a tier in Phase 0.

| Tier | What | Applies |
|---|---|---|
| **Strict** | Shipping code: the app target, the widget, `Shared/` | The whole taxonomy below |
| **Strict, tests** | The unit-test target, minus harnesses | The taxonomy, plus the test-intent keeps |
| **Permissive** | The tooling the repo's `CLAUDE.md` § Comments names (scripts, corpus and frequency pipelines, `ConjugationMapTool`), and environment-gated harness suites | Strip provenance, sibling-app references, and change narration only. **Never delete an explanation here.** |
| **Docs, provenance only** | Long-lived reference docs in `docs/` that the repo treats as caches or guides | Strip plan-phase and suggestion-ID citations from prose; keep `(Josh, date)` rulings and pointers to documents that still govern. Nothing else. |
| **Never touch** | `docs/blog_notes.md` and any other journal, `plans/`, `prompts/`, research reports that are records of their day, `CLAUDE.md` files and `.claude/rules/`, string catalogs | Out of scope |

## Classes and verdicts

### Delete

- **Every `// MARK:`**, whatever follows it.
- **Labels** that restate the identifier or the type beneath them. Konjugieren: `// Weak verb`,
  `// Präsens Indikativ`. Conjuguer: `case baguette // restores health`.
- **Step narration** that says what the next line does (`// Sort by frequency`, `// Fallback`).
- **Worked examples that the code beside them already holds.** In a test, the expected value
  usually holds the example: `// tener → tengo` above an expectation of `"tengo"` repeats it.
  Konjugieren's mixed-case expected values (`"sAng"`, `"gesUngen"`) also encode the ablaut, so
  `// singen - i→a (Präteritum)` repeats that too. **A worked example that illustrates a rule the
  code does not show stays**, as Conjugar's `enviar → envío` does beside the accent rule it
  explains.
- **Transcriptions of a data encoding** whose source of truth is the data file. Konjugieren:
  `// Pattern: mAG*,a1s,a3s|…`.
- **`///` doc comments that restate the declaration**: "Returns the verb's frequency rank" on
  `func frequencyRank(of verb:)`. A doc comment survives only if it states something the name and
  signature cannot (see Keep and Uncertain).
- **Change narration**: "previously", "used to", "now that", "no longer", "after the fix",
  "the old X", "this replaces", "legacy", "during the SwiftUI migration". Watch for false
  positives: "as the record *now* stands" or "a verb that is *no longer* strong" can be domain
  statements, not history.
- **Dates**, except one that records when a measurement was taken.

### Strip the token, judge the residue

- **Plan provenance**: `Phase N` (of any plan), `Stage N`, `as the browse plan decided`,
  `Decision N`.
- **Research, audit, and reference IDs**: suggestion codes (`T1.3`, `M2`, `E3`, `K6`, `C7`),
  `item N`, `finding #N`, `audit §N`, `Scan 2 of plans/…`, commit hashes, and citations of a
  reference book or taxonomy (Conjugar: `§4.5`, `spanish_models.md §3`, "the book lists").
- **Pointers into `plans/`.** Open the plan. If its Status says it is finished, strip the pointer.
  If it is live and its content still governs the code, keep the pointer.
- **Sibling-app references**: "mirrors Conjugar", "ported from Konjugieren", "as Conjuguer does".
  The other apps do not live in the swept repo, and a reader there should not be sent to them.
  The exception is a sibling's experience that is the evidence for a workaround (an Apple bug first
  seen there): state the fact, and keep the reference only as its evidence.

### Keep

- **File headers**, including multi-sentence design prose inside the header block. Provenance
  inside a header is still stripped (see Standing rulings), and so is narration of a refactor
  that has since happened.
- **TODO, FIXME, and HACK notes**, including any commented-out code beneath them and the restore
  condition they state.
- **Tool directives**, which are code in comment syntax: `// swiftlint:disable…`,
  `// Semantic ordering: <reason>` (required above a non-alphabetical enum), and any `periphery:`
  or similar markers.
- **Linguistic rules** that explain a surprising expected value or engine choice. Konjugieren: why
  a Dehnungs-h does not trigger epenthesis, that *geschrien* is contracted from *geschrieen*.
  Conjugar: why me and nos may follow any command (they are also objects: dime, dinos). Conjuguer:
  why pleuvoir is named as impersonal outright (its defect group also holds poindre, which takes a
  real subject). A note saying which *sense* of a multi-reading verb takes which auxiliary stays
  too: Konjugieren's expected value `"IST umgelaufen"` holds the auxiliary, not that it belongs to
  the sense *kursieren*.
- **Apple-framework, concurrency, and isolation constraints**, SE-number and radar workarounds,
  and forum URLs that document a workaround.
- **Ordering guarantees, deliberate silent failures, measured costs, and magic numbers** (color
  hex values, golden hashes, timeouts).
- **A dated measurement** ("1,339 of 1,340 on 2026-11-22") is true as a record of its day. Do not
  "correct" it from another dataset or a later run; cut it only if nothing still relies on it.
- **Decisions among equally reasonable alternatives**, including `(Josh, YYYY-MM-DD)` rulings,
  since those explain why the code chose what a reader might "fix".
- **Legacy-data compatibility**: a comment explaining that the code reads what an older build
  persisted. Keep the fact (what the old data looks like and why it still arrives); drop the story
  of how the format changed.
- **Test intent a convention requires**: how often a broken draw would pass, that a count is a
  tripwire tied to today's corpus, why the error-path guards run in the order the test asserts.
- **Pointers into `docs/`** whose content still governs the code.

### Trim

A keep whose *why* is buried in narration is cut to the *why*, usually one or two sentences. Do not
write new comments, and do not expand a short one. When rewriting, follow the repo's prose rules
(see "Where the rules come from").

### Correct

A comment that the code now contradicts is the worst kind: it misleads the reader it was written
to help, and a sweep that judges only new comments never sees it, because its text did not change.
Check each claim in a comment against the code and data it describes. If the *why* is still worth
keeping, rewrite it so that it is true; otherwise delete it. Konjugieren: "German spelling would
convert ß→ss after short vowel, but conjugator preserves consonant" sat above an expected value of
`"schlOSS"`. The truth was the reverse of what it implied: the conjugator applies no ß/ss rule, so
the ablaut group in `AblautGroups.xml` spells the ss itself (`OSS`).

**Figures drift with the data.** A count or probability that was true of the data when written
goes stale as the data grows, and nothing fails. Konjugieren: a many-seeds note said a broken draw
would pass "two times in five", true of a pool of three and three sentences; the bundle grew to
six and five, which makes it nearly one in two. A fixture comment counted "22 of these 30 answers"
for a fixture whose export had been cut to its first ten. Recompute such a figure from the data,
or cut it; never soften it into "several".

### Uncertain: collect, don't guess

- **A `///` that states a contract the signature cannot**: what a bare `Bool` return means, a unit,
  a precondition. The real fix is often a rename, which this sweep cannot make. Collect these with
  a recommendation, and name the rename candidate.
- **Any class not listed here.** Collect it with a recommendation, and add Josh's answer to this
  plan afterward.

### False positives a scan will raise

- **`//` inside string literals**: deeplinks such as `konjugieren://verb/…`, and `https://` test
  strings. These are code. The checker knows the difference; a naive grep does not.
- **Domain uses of the narration words** (see Delete).
- **A Swift regex literal** whose pattern holds a quote, such as `/(?:systemName):\s*"([^"]+)"/`.
  The checker reads its quotes as a string and reports a code change in a comment-only file
  (Conjugar's `SymbolValidityTests.swift`). Read that file's diff by eye.
- **A label that is a legend.** Per-case labels that restate a case name are clutter, unless
  they define shorthand that comments elsewhere use. Conjugar's `// PI`, `// PS` labels on
  `EngineTense` looked like restatements and were the only key to the engine's notation.

## Standing rulings

Josh's answers to earlier uncertain cases. Do not re-ask these. This list is a cache of the rulings
in force: state each ruling, not when it was made (the journal and git hold that), and rewrite a
ruling that a later one or a change to `CLAUDE.md` supersedes rather than appending beside it. A
ruling that names an app applies only in that app; there the name is scope, not provenance.

**All three apps**

- **MARKs**: delete every one, unconditionally.
- **Worked examples**: delete when the code beside them holds them; keep them when they illustrate
  a rule the code does not show.
- **Disabled-surface TODO blocks** with commented-out code: keep as-is, code included.
- **Provenance**: strip plan-phase, suggestion-ID, and `Decision N` citations; keep
  `(Josh, date)` rulings and pointers to documents whose content still governs the code.
- **Review-finding citations** (`Finding 9`, `(finding #37)`): strip them even where they sit on
  a regression test's reasoning. Keep the reasoning, restated as the rule the test pins rather
  than the bug it fixed ("`-1` passes the upper-bound check but must be rejected", not "the old
  fallback appended…").
- **A bare date inside a ruling's sentence** (`… only a group of several verbs (2026-11-29)`,
  beside a `(Josh, 2026-11-27)`) dates a ruling and stays.
- **A `///` whose contract a rename could carry** (`Quiz.questionCount`'s "of a session's first
  round, and of each Ten More"): keep the doc, and list the rename candidate in the sweep commit's
  body so that a later code change can rename and then drop it.
- **A one-word worked example on an enum case** (`/// gestudiert.` above a case whose name states
  the rule): keep it. The case name abstracts the error; the example shows it.
- **A why explained in two files**: keep one copy, at the code that implements the behavior, and
  delete the other. Keep any contract sentence that sat beside the deleted copy.
- **A thin doc that mostly restates its declaration**: keep it only if its extra clause states a
  fact the signature cannot (what nil means, an ordering, which element is current).
- **Provenance inside a file header** (`finding #37`, `Phase 6 of plans/…`, "Ported from
  Conjugar") is stripped like provenance anywhere, and the header's design prose stays. In the
  Permissive tier, a pointer to the plan that defines a pipeline's stages, and the stage names
  themselves, are the pipeline's documentation and stay.
- **A doc stacked above the wrong declaration** that passes the governing test is moved by the
  orchestrator, in Phase 2, onto the declaration it describes. Agents still only delete and flag.
- **A view's type doc** stays if it adds a fact the body cannot show (a why, a contract, a
  caller's expectation); one that only lists what the body draws goes.

**Konjugieren**

- **Ablaut in tests**: the mixed-case expected value encodes it, so the parallel prose comment
  goes; the `// Note:` comments explaining a surprising engine choice (ß preserved after a short
  vowel, treten's merged -tt) stay.

**Conjugar**

- **Game files**: judge each comment by the governing test, not by Conjuguer's blanket rule.
  Descriptive helper docs, mechanic labels, and narrated steps go; magic numbers, workarounds,
  sign conventions, and whys stay. The debug launch-variable docs on `GameState` go too, since
  `docs/game.md` lists the hooks; only `CONJUGAR_GAME_TIME_SCALE`'s, which says why it exists,
  stays.
- **The engine's slot shorthand** (`PI`, `PS{all}`, `IMP{2s}`, STR/WK, `subj-from-1s`, feature
  ids such as `sp-end`) is the engine's vocabulary, not a citation of the reference taxonomy, so
  it stays. So does its legend, the `// PI`, `// PS`, … labels on `EngineTense`'s cases.

**Conjuguer**

- **`docs/review_instructions.md`** is a record of the verb pass, not a live guide; the Docs-tier
  agent leaves it alone.
- **`// ID: 5-13` tags** in `VerbModelTests.swift` stay. `T.generateVerbModelTests()` emits them to
  cross-reference the `VerbModel` catalog id. Do not edit the generator.
- **Game files**: delete every descriptive `///` helper comment and every `// Mechanic N:` label;
  keep only magic-number explanations, workarounds, and degrade-not-crash, invulnerability-window,
  and test-visibility notes. This covers `GameView.swift` too, and its agent needs the reminder:
  in the first full sweep it deleted the arrow controls' tap padding and the `minimumDistance: 0`
  note as descriptive.
- **Per-case enum glosses**: keep `ExampleSource`'s license notes and linguistic example-verb
  glosses (`// parler (true) / couvrir (false)`); delete glosses that restate the case's effect.

## Budget: the five-hour window

A full sweep can outrun Josh's five-hour usage window. Running out mid-wave strands half-edited
files, or tips the run into paid API pricing without anyone meaning to. So the orchestrator reads
its own budget and stops at a checkpoint. The probe, and what it costs, are documented in
`~/Desktop/workspace/Konjugieren/docs/usage.md`; read it once per run. In short:

```bash
claude -p "/usage" 2>/dev/null | grep -m1 'Current session'
# Current session: 42% used · resets Nov 30 at 12:50pm (America/Los_Angeles)
```

The headless child spends nothing. Each probe costs one orchestrator turn, about a point of the
window late in a long session, so probe only at the checkpoints below, never in a loop, and keep
the `grep`. The figure covers only this machine's sessions, and any other session running beside
this one spends the same window, so treat it as a gauge and keep headroom.

- **The split.** Sweeping waves may take the window to **60%**. The rest is for Phase 2 (the
  orchestrator reads every deletion, the run's most expensive step), Phase 3, and the commit.
- **Before starting.** Probe in Phase 0. If the window is already past 30%, tell Josh, with the
  reset time, before launching anything.
- **Calibrate on the first wave.** Make it two agents, probe after it, and take
  (after − before − 1) / 2 as the cost of one batch. Before each later wave, probe again and launch
  only as many agents as fit: `floor((60 − used) / batch cost)`, at most six. If none fit, stop
  sweeping and go to Phase 2.
- **Parts.** When the batches do not all fit in one window, the run is done in parts. Each part is
  a complete sweep of its own batches: waves, then Phases 2 through 4 for what was swept, and a
  commit. The next part runs in a fresh window, from the resume note (Phase 4). Because each part
  verifies only its own diff, parts also keep Phase 2 bounded.
- **Record what it cost.** At the end of a run, update [Calibration](#calibration) with the
  measured cost of a batch and of Phase 2, so that the next run plans with numbers.

### Calibration

- **Konjugieren, full sweep:** about 3,850 non-header comment lines in twelve batches of 220 to 460
  lines (ten Strict, one Permissive, one Docs), three waves of 2, 6, and 4 Sonnet agents. A batch
  cost 0.3 to 0.5 points of the window. Phase 2 and Phase 3, with the orchestrator reading every
  deletion and checking each correction against the data, cost about 3. The whole run went from 5%
  to 15%, so a full sweep of a repo this size fits one window with room to spare, and a delta
  sweep should cost a fraction of that.
- **Conjugar, full sweep:** about 8,400 non-header comment lines in 25 batches of 280 to 425
  lines (23 Strict, one Permissive, one Docs), five waves of 2, 6, 6, 6, and 5 Sonnet agents. A
  batch cost about 0.5 points. The whole run went from 16% to 39%, so Phase 2 and Phase 3 came to
  roughly 10: the diff was 2,766 lines out, and the orchestrator read the engine, game, and
  linguistic-test deletions in full and restored about a dozen comments. Briefing each agent
  through a file in the scratchpad ("your brief is in …") kept the orchestrator's context small.
- **Conjuguer, full sweep:** about 4,460 non-header comment lines in 13 batches of 240 to 680
  lines (eleven Strict, one Permissive, one Docs), three waves of 2, 6, and 5 Sonnet agents. The
  first wave cost under a point for both batches; the six-agent wave, with the orchestrator
  reading wave 1's diff meanwhile, about 5. The diff was 620 lines out and 333 in. The whole run,
  Phase 3's rulings and their application included, went from 43% to 55%. Reading the
  diff as each wave finished, rather than all at once in Phase 2, kept that step bounded: six
  comments came back, and nine corrections were checked against code or data.

## Procedure

### Phase 0: Orient (orchestrator)

1. **Read** the swept repo's `CLAUDE.md` § Comments and its version-control and prose rules, this
   plan, and the repo's test conventions: `ls */CLAUDE.md .claude/rules/ 2>/dev/null`.
2. **Start from a clean tree.** `git status` must show no uncommitted `.swift` changes, so that the
   checker's diff is the sweep and nothing else. Ask Josh about anything unexpected rather than
   stashing it. Do not run the sweep while another session is editing the repo.
3. **Find the baseline.** Every sweep commit carries a `Comment-Sweep:` trailer (Phase 4), so the
   last one is the baseline:

   ```bash
   BASE=$(git log -1 --format=%h --grep='^Comment-Sweep:')
   ```

   **If that is empty, do a full sweep**, judging every comment. That is every app's first run
   under this plan: the sweeps before it predate the trailer, were judged under older policies,
   and did not check old comments for truth. Josh may also name a baseline, or ask for a full
   sweep at any time.
4. **Find the source roots and assign tiers:**

   ```bash
   git ls-files '*.swift' '*.py' '*.sh' | cut -d/ -f1 | sort | uniq -c
   rg -l 'enabled\(if: ProcessInfo' -g '*Tests/**' .  # environment-gated harnesses: Permissive
   ```

5. **Inventory the added comments, per file:**

   ```bash
   git diff -U0 "$BASE" HEAD -- '*.swift' \
     | awk '/^\+\+\+ b\//{f=substr($0,7)} /^\+.*\/\//{c[f]++} END{for(k in c) print c[k], k}' \
     | sort -rn
   ```

   The awk counts lines with `//` anywhere, so deeplink strings inflate it slightly. It is a sizing
   tool, not a verdict. **For a full sweep**, size by the comment lines below each file's header
   instead: file headers run five to ten lines each and would otherwise double the count.
6. **Find the drifted comments**: those older than `BASE` whose code, in the five lines below,
   changed since. Save the [drift finder](#the-drift-finder) to the scratchpad and run
   `python3 <scratchpad>/drift_finder.py "$BASE"` from the repo root. Each line it prints is a
   comment to check for truth (see Correct). Expect a few dozen to about a hundred and twenty.
7. **Scan the whole tree for provenance**, regardless of `BASE`, because a citation is clutter
   whenever it was written:

   ```bash
   rg -n -g '*.swift' -e 'Phase [0-9]' -e 'Stage [0-9]' \
     -e '\b(Decision|Suggestion|item|finding) #?[0-9]' -e '\b[TMEKC][0-9]+(\.[0-9]+)?\b' \
     -e '§' -e 'plans/' -e '\b(browse|pedagogy|the) plan\b' -e '\bbook\b' \
     -e 'Conjugar|Conjuguer|Konjugieren' \
     -e 'previously|used to|no longer|now that|legacy|migration|ported|mirrors' \
     . | rg '//'
   ```

   **Keep the trailing `.`:** without a path, `rg` reads stdin whenever stdin is not a terminal, as
   under Claude's Bash tool, and hangs. The same applies to every bare `rg` in this plan. Ignore hits
   on the swept repo's own name (file headers) and on string literals. Add the files with real hits
   to the batches even if they have no comments since `BASE`.
   A heuristic count of comment lines inflates shell scripts (Conjuguer's `take_screenshots.sh`
   counted 317), so size Permissive batches by eye. A file with only a header has nothing to
   sweep below it, and an inventory that skips headers leaves it out; that is correct.
8. **Batch.** Partition the files into disjoint batches of roughly **300 to 400 comment lines to
   judge** each (added, drifted, and provenance hits; in a full sweep, all of them). Keep a directory together where you can. Give Permissive files their own batch,
   since their brief differs. A single file over 400 lines gets an agent to itself. Add one batch
   for the Docs tier if the provenance scan, run over `docs/` with `-g '*.md'`, finds hits there.
9. **Probe the window** (see [Budget](#budget-the-five-hour-window)). If [Calibration](#calibration)
   has a batch cost, estimate whether every batch fits below 60%; if not, tell Josh how many parts
   to expect. If a resume note (`plans/comment_sweep_resume.md`) exists in the swept repo, this is a
   later part: take `BASE`, the batches, and the drift list from it instead of steps 3 to 8.

### Phase 1: Sweep (Sonnet subagents)

Spawn one agent per batch with the Agent tool (`subagent_type: "general-purpose"`,
`model: "sonnet"`), each wave's agents **in one message**: two agents in the first wave, then
waves sized by the [Budget](#budget-the-five-hour-window) arithmetic, at most six at a time. Probe
between waves. All agents work in the same working tree on disjoint files, so no worktrees are
needed. Fill in the brief below for each; it points the agent at this plan rather than restating
it.

```
You are sweeping comments in <SWEPT REPO PATH> as one of several agents working in
parallel. Other agents are editing other files in this same working tree right now.

Read first: ~/Desktop/workspace/Konjugieren/plans/comment_sweep.md, the opening notes
and the sections "Principles", "Tiers", "Classes and verdicts", and "Standing rulings"
(the rulings for all three apps and those for <APP>; ignore the other apps' rulings and
conventions). Then read <SWEPT REPO>/CLAUDE.md § Comments and, if any of your files are
tests, <TEST CONVENTIONS FILE>.

Your files, with their tiers:
<file>: <tier>
...

Baseline: <BASE>. Judge the comments that `git diff -U0 <BASE> HEAD -- <file>` shows as
added. Comments older than that survived an earlier sweep; leave them, except that you
strip provenance and sibling-app references wherever they appear in your files. Also
check each of these older comments for truth, since the code under each has changed:
<DRIFTED LINES FOR THESE FILES, OR "none">
<FOR A FULL SWEEP, REPLACE THIS PARAGRAPH WITH: Judge every comment in your files, and
check each one's claims against the code and data it describes.>

Rules:
- Edit only your files. Change only comments, and collapse the blank lines a deletion
  leaves: no two blank lines in a row, none right after `{` or right before `}`.
- Never change code, string literals (`//` inside a string is code), or user-facing copy.
- Read the code under each comment before deciding. Lean toward deletion.
- Write no new comments. When trimming, follow <PROSE RULES>: no em dash between clauses.
  Rewrap a trimmed comment to the file's width (about 100 columns).
- Do not soften a specific figure into a vague one ("eleven" into "several"): keep it if it
  is still true, or delete the sentence.
- In tests, a note saying which sense of a verb a test pins, or why an expected form is
  surprising (a divergence between two tenses, a control case, a doubled letter), is a
  linguistic keep even when the expected value sits beside it. A test name rarely holds it.
- Correct a linguistic claim only with evidence from the engine or its data, never from your
  own sense of the spelling. An accent that looks wrong may mark a hiatus.
- Do not move comments between declarations. A doc stacked above the wrong one is deleted
  and listed under UNCERTAIN with the declaration it describes, so the orchestrator can move it.
- When a trim drops a "so that …" clause as history, check that the why survives: restate it
  as the current reason rather than lose it.
- Run no git command that changes the tree or index (no checkout, restore, stash, add,
  commit), and do not build or test. The orchestrator does both once, after all agents.
- Ignore SourceKit diagnostics such as "Cannot find type X in scope"; a comment edit
  cannot cause them.

Final message, plain text, in this shape:
FILES: <file>: deleted N, trimmed N, kept N   (one line per file)
EDITS: <file>:<line> | trim or correction | before | after   (every one, in full; for a
       correction, also the code or data that shows the old comment was false)
NOTABLE KEEPS: up to 10 keeps a skeptical reviewer might question, each with its reason
UNCERTAIN: <file>:<line> | <comment text> | <class> | <your recommendation>
```

The Docs-tier agent gets the same brief with its tier's narrower mandate, and is told to leave
`docs/blog_notes.md` alone. It is also told which docs are records of their day (research
reports, audits), which leave a phase that names a live pipeline's stage alone, and, where the
repo has a doc checker (Konjugieren's `scripts/check_docs.py`, which verifies the commit hashes
`roadmap.md` cites), to run it before and after.

### Phase 2: Verify (orchestrator)

Sonnet's judgment is good and its lean toward deletion is what Josh wants, so the risk to guard
against is a lost *why*, not a surviving label.

1. **Prove comment-only.** Run the [checker](#the-comment-only-checker) against `HEAD`. For each
   file it flags, find the code change with `git diff` and undo it with Edit. For a changed `.py`
   file, compare `ast.dump` of both copies with every docstring blanked; for a `.sh` file, compare
   the lines that are not `#` comments. Equal means comment-only.
2. **Read the deletions yourself**, root by root (`git diff -- <root>`), with the most attention on
   the engine, model files, and tests with linguistic content. **Read the diff, not the reports:**
   an agent can leave a deletion out of its report, and in Konjugieren's first run one omitted
   the deletion of the ge- placement rule above `perfektpartizipWithGeAndPrefix`, the very kind of
   comment CLAUDE.md names as the model keep. Restore any deleted comment that
   passes the governing test. Read every EDIT in the reports for quality and style, and verify
   each correction against the code or data it cites, since a wrong correction is worse than the
   stale comment it replaced. In Conjugar's first run three of some twenty corrections were
   wrong: a count of ten tenses "corrected" to eleven (the -ra and -se forms are one tense), a
   correct linguistic term struck as wrong, and dated measurements recomputed from another file.
3. **Rescan for provenance** with the Phase 0 command. Hits that remain should each be a deliberate
   keep.
4. **Lint, build, and test** with the repo's commands from its `CLAUDE.md`. SwiftLint catches the
   whitespace a deletion leaves behind. A comment-only change must build and pass identically;
   read the test count, not just the exit status.

### Phase 3: Ask Josh (orchestrator)

Merge the agents' UNCERTAIN lists and group them by class. Put them to Josh in **one** round: an
AskUserQuestion call for up to four classes, each with your recommendation first and a
representative example in the question, or a numbered list in chat if there are more. Apply his
answers, and add each one that generalizes to [Standing rulings](#standing-rulings), under all
three apps or under the swept one, and to the taxonomy if it names a new class.

### Phase 4: Close (orchestrator)

1. **Commit** the sweep as the swept repo's `CLAUDE.md` directs, since the three repos' commit rules
   differ. Where that file forbids the session to commit (Conjugar's does), leave the sweep in the
   working tree and give Josh the full commit message, trailer included, for his own commit. One commit, subject
   `Sweep comments added since <BASE short hash>` (or `Sweep every comment` for a full sweep). The
   body gives the counts by class (deleted, trimmed, provenance stripped, kept with a reason) and
   names any Standing ruling added. **End the body with the trailer** that the next run finds,
   on its own line before the co-author line:

   ```
   Comment-Sweep: since <BASE short hash>
   ```

   For a full sweep, write `Comment-Sweep: full`.

   **A run in parts** commits each part as `Sweep comments, part N` **without** the trailer, so
   that a later run never takes a partial sweep as its baseline. Each part's commit also writes
   `plans/comment_sweep_resume.md` in the swept repo: `BASE` (or "full"), the batches done and
   pending with their files, the drifted lines still unchecked, and the reset time from the last
   probe. Only the last part carries the trailer, and its commit deletes the resume note.
2. **Journal it** in the swept repo's `docs/blog_notes.md`: what the sweep found that this plan did
   not anticipate, and what Josh ruled.
3. **Improve this plan.** A new class, a new ruling, a new false positive, a brief that misled an
   agent, or a measured cost for [Calibration](#calibration) belongs here, so that the next run, in any of the three repos, starts smarter. Because this
   file lives in Konjugieren, commit a change to it there, by itself
   (`git -C ~/Desktop/workspace/Konjugieren commit -m "…" -- plans/comment_sweep.md`), even when the
   sweep ran elsewhere. The pathspec keeps any other session's staged work in Konjugieren out of
   that commit.

## The comment-only checker

Save this to the session's scratchpad (not the repo) and run it from the swept repo's root:
`python3 <scratchpad>/comment_only_check.py` (optional argument: the base to compare against,
default `HEAD`). It strips comments from both copies of each changed Swift file, understanding
nested `/* */`, escapes, `\(interpolation)`, `"""` blocks, and `#"raw"#` strings, then drops blank
lines and trailing whitespace and compares what is left. Exit 0 means comment-only. A change
inside a string literal or a `"""` block is caught; a deleted trailing comment, MARK, or nested
block comment passes. Run over a whole Swift tree, it leaves no stray `//` line.

```python
#!/usr/bin/env python3
"""Prove that the working tree's changes to Swift files touch only comments and blank lines."""
import subprocess
import sys


def strip_comments(src: str) -> str:
    out = []
    i, n = 0, len(src)
    # Stack of contexts: ("code", paren_depth) or ("str", hashes, is_multiline).
    stack = [("code", 0)]
    while i < n:
        ctx = stack[-1]
        c = src[i]
        if ctx[0] == "code":
            if src.startswith("//", i):
                while i < n and src[i] != "\n":
                    i += 1
                continue
            if src.startswith("/*", i):
                depth, i = 1, i + 2
                while i < n and depth:
                    if src.startswith("/*", i):
                        depth, i = depth + 1, i + 2
                    elif src.startswith("*/", i):
                        depth, i = depth - 1, i + 2
                    else:
                        out.append("\n" if src[i] == "\n" else "")
                        i += 1
                continue
            hashes = 0
            while i + hashes < n and src[i + hashes] == "#":
                hashes += 1
            j = i + hashes
            if j < n and src[j] == '"':
                multiline = src.startswith('"""', j)
                opener = src[i:j + (3 if multiline else 1)]
                out.append(opener)
                i += len(opener)
                stack.append(("str", hashes, multiline))
                continue
            if c == "(" and len(stack) > 1:
                stack[-1] = ("code", ctx[1] + 1)
            elif c == ")" and len(stack) > 1:
                if ctx[1] == 0:
                    stack.pop()
                else:
                    stack[-1] = ("code", ctx[1] - 1)
            out.append(c)
            i += 1
        else:
            _, hashes, multiline = ctx
            escape = "\\" + "#" * hashes
            if src.startswith(escape + "(", i):
                out.append(escape + "(")
                i += len(escape) + 1
                stack.append(("code", 0))
                continue
            if src.startswith(escape, i) and i + len(escape) < n:
                out.append(src[i:i + len(escape) + 1])
                i += len(escape) + 1
                continue
            closer = ('"""' if multiline else '"') + "#" * hashes
            if src.startswith(closer, i):
                out.append(closer)
                i += len(closer)
                stack.pop()
                continue
            out.append(c)
            i += 1
    lines = "".join(out).splitlines()
    return "\n".join(line.rstrip() for line in lines if line.strip())


def git(*args: str) -> str:
    return subprocess.run(["git", *args], capture_output=True, text=True, check=True).stdout


def main() -> int:
    base = sys.argv[1] if len(sys.argv) > 1 else "HEAD"
    names = [p for p in git("diff", "--name-only", "-z", base).split("\0") if p]
    changed = [p for p in names if p.endswith(".swift")]
    bad = []
    for path in changed:
        old = git("show", f"{base}:{path}")
        try:
            new = open(path, encoding="utf-8").read()
        except FileNotFoundError:
            bad.append(f"{path} (deleted)")
            continue
        if strip_comments(old) != strip_comments(new):
            bad.append(path)
    print(f"{len(changed)} Swift file(s) changed; {len(bad)} with code changes.")
    for path in bad:
        print(f"  CODE CHANGED: {path}")
    for path in names:
        if not path.endswith(".swift"):
            print(f"  not checked (not Swift): {path}")
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main())
```

## The drift finder

Save this to the scratchpad and run it from the swept repo's root with the baseline as its
argument. It blames every Swift file, skips each file's leading header block, and prints each
comment line that predates `BASE` and has a line of code within the five lines below it that
changed after `BASE`. It reads paths with `-z`, so non-ASCII names such as
`NousPrésentStemTests.swift` survive. Blaming every file takes a minute or two.

```python
#!/usr/bin/env python3
"""List comments older than BASE whose code changed since BASE: the comments a delta sweep would skip."""
import re
import subprocess
import sys


def git(*args: str) -> str:
    return subprocess.run(["git", *args], capture_output=True, text=True, check=True).stdout


def main() -> int:
    base = sys.argv[1]
    old = set(git("rev-list", base).split())
    for path in filter(None, git("ls-files", "-z", "*.swift").split("\0")):
        lines, commit = [], None
        for row in git("blame", "--line-porcelain", "HEAD", "--", path).split("\n"):
            if re.match(r"^[0-9a-f]{40} ", row):
                commit = row[:40]
            elif row.startswith("\t"):
                lines.append((commit, row[1:].strip()))
        header = 0
        while header < len(lines) and (lines[header][1].startswith("//") or not lines[header][1]):
            header += 1
        for i, (commit, text) in enumerate(lines):
            if i < header or not text.startswith("//") or commit not in old:
                continue
            below = [c for c, t in lines[i + 1:i + 6] if t and not t.startswith("//")]
            if any(c not in old for c in below):
                print(f"{path}:{i + 1}: {text}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
```
