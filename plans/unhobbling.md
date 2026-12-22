# The Unhobbling experiment

Plan for testing one limit of Anthropic's "Unhobbling agent harnesses" in a new iOS app, recording
the results for a blog post, and promoting the post. Answers
[`prompts/unhobbling.md`](../prompts/unhobbling.md). Written 2026-12-10 by the session that read
the article, probed the stumbling blocks, and settled the design with Josh. **Josh reviews this
plan before any phase runs.**

This plan is written for a fresh session with none of that context. Read it whole before acting.
Everything a phase needs is here or at a path given here.

## How to run this plan

The work spans several sessions. Each one reads this file, does the phases listed for it, records
what it did in **Progress** at the bottom, and stops at its checkpoint.

| Session | Phases | Ends at |
|---|---|---|
| 1 | 0, 1, 2 | Checkpoint J1: Josh builds in the Xcode IDE |
| 2 | 3, 4, then the pilot run A1 | Checkpoint P: pilot report to Josh |
| 3 (and more if the usage window requires) | 5 | All 15 runs done |
| 4 | 6 | Checkpoint J2: Josh reviews the findings |
| (separate) | Blog post, written from the findings file | Josh publishes |
| 5 | 7 if Josh wants it, then 8 | Checkpoint J3: Josh posts |

Work from `~/Desktop/workspace/Konjugieren`, where this plan lives and whose CLAUDE.md governs
the orchestrating session (no em dashes between clauses, snake_case filenames, a
`docs/blog_notes.md` entry for each chunk of work). **Never start the orchestrating session in
`~/Developer/Unhobbling`**, the path where the experiment's runs happen.

**Keep raw run data out of your context.** Streams and transcripts are megabytes. Scripts read them
and print one-line summaries. Read a raw file only to quote a specific moment, and then only the
lines needed.

## Background

### The history behind the rules

In February 2026, Claude kept breaking Konjugieren's `Localizable.xcstrings`, because the Edit tool
showed JSON's `\"` as a bare `"` and wrote it back unescaped. Each session recovered, so no single
session looked like a failure; the pattern across sessions was the failure. Josh had the fix
written into CLAUDE.md. In July a session followed that rule, used Python, and round-tripped the
file through `json.load` and `json.dump`. The result was valid JSON with 3,789 insertions and
3,440 deletions, because `json.dump` writes `"key": value` where Xcode writes `"key" : value`.
Claude caught it with `git diff --stat`, and a second rule followed: never round-trip, and treat
deletions in a pure addition as proof of reformatting. The lessons Josh drew: an agent that always
recovers can hide a systematic failure, and a passing check (valid JSON) is only as good as the
check. Josh later proposed a CLAUDE.md line asking agents to propose additions for problems
likely to recur.

### The article

"Unhobbling agent harnesses," by Lance Martin, Anthropic, published 2026-12-08 at
<https://claude.dev/blog/unhobbling-agent-harnesses/> and as an X Article at
<https://x.com/RLanceMartin/status/2130378291513299171>. It argues that harness structure added to
patch model limits becomes an anti-pattern as models improve. Its anti-patterns are verification
rituals, redundant review steps, reasoning scaffolds, fixed process guidance, narrow tools,
mandatory sub-agent delegation, undersized token budgets, hidden time limits, and boosters such as
IMPORTANT. It measures each on a toy support-desk benchmark as cost per ticket. Its guidance
section includes removing outdated rules, keeping narrow tools that testing shows are useful, and,
for rules kept, saying when they apply and why. It offers `/doctor prompt-audit` and
`/claude-api prompt-audit` / `harness-audit` commands.

The X version has a preface the claude.dev version lacks. Martin credits a talk by Hyung Won Chung
on the history of the transformer: AI research adds structure to work around limited compute, the
structure becomes a bottleneck as compute grows, and people forget to remove it. Martin applies
that to harnesses, and says the principles extend beyond Claude.

Josh learned of the article from Matthew Berman's video "Anthropic NUKED their Agent Instructions
(You need to too)," <https://www.youtube.com/watch?v=wxKtyHbCT1w>, published 2026-12-09.

Paraphrase the article in anything written. Quote it only briefly.

### The claim under test

Every one of the article's anti-patterns is a **capability patch**: a rule that compensates for
something an earlier model could not do. Better models retire capability patches, and the article
is right about them. Chung's framing says the same thing: structure works around a *limit of the
model*.

A CLAUDE.md also holds **environment facts**. Xcode writes `"key" : value` with a space before the
colon, and `json.dump` does not. The Grep tool truncates long lines. These are not limits of the
model, so model improvements cannot make them baggage. No gain in capability reveals such a fact
before the first mistake, and only a change to the environment retires one. The test for any rule:
*would a smarter model have avoided this mistake the first time?*

The article concedes that some rules stay useful. So the experiment does not test "some
instructions remain helpful." It tests whether the helpful rules are the environment facts, and
what leaving them out costs, measured as the article measures (cost per task) as well as by
correctness.

### Evidence already in hand (2026-12-10)

The planning session probed the three stumbling blocks on Claude Code 2.1.341 with
`claude-opus-5-5`:

| Stumbling block | State | What retired it, if anything |
|---|---|---|
| Edit tool writes `\"` as a bare `"` | **Gone.** Read showed the raw `\"`. Edit, given an `old_string` containing `\"`, matched it and wrote valid JSON, on a short line and on a 5,600-character line. | A harness fix. No model release retired this rule. |
| Grep truncates long lines | **Still there.** The Grep tool returned `[Omitted long matching line]` for the 5,600-character line. | Nothing yet |
| `json.dump` drops the space before the colon | **Permanent.** It comes from how Python and Xcode format JSON. | Nothing will |

The three apps arrived at different rules for the `json.dump` trap. Konjugieren says never
round-trip the file. Conjugar's `.claude/rules/localization.md` says round-trip with
`json.dumps(catalog, ensure_ascii=False, indent=2, separators=(',', ' : '))` plus a final newline,
which it reports reproduces Xcode's file byte for byte, except that Xcode writes an empty object as
`{`, a blank line, then `}`. Conjugar also records that the Xcode IDE build re-sorts keys
case-insensitively and `xcodebuild` does not. Conjuguer copies Konjugieren's rule. A rule about the
environment tends to be discovered once per project.

Format facts observed in Konjugieren's catalog on 2026-12-10: two-space indent, `" : "`, keys
sorted, Xcode does not escape `/`, `"version" : "1.1"` at the end, and **no final newline**.
Conjugar reports a final newline in its catalog. Checkpoint J1 settles which one Xcode writes for
Unhobbling.

## Decisions made

Josh's decisions, 2026-12-10:

- **Three versions**, A, B and C (Phase 2), **five runs each**, fifteen in all.
- **Headless runs** with `claude -p`, driven from an orchestrating session, at
  **`~/Developer/Unhobbling`**.
- **The app keeps the name "Unhobbling."** The model's training predates the article, and the
  likelier association is Aschenbrenner's 2024 use of the word.
- **Findings** go to `~/Desktop/workspace/ideation/unhobbling_findings.md`, data to
  `~/Desktop/workspace/ideation/unhobbling_data/`. **Raw logs are gitignored.** Git holds the
  tools, the three CLAUDE.md versions, `results.csv`, and each run's `summary.json` and final diff
  stat.
- **A fresh session writes the blog post** for `~/Desktop/workspace/Blog` from the findings file,
  following `~/Desktop/workspace/ideation/writing_style.md`.
- **Promotion:** a reply on X to Lance Martin's post, and a message in The Frontier, the Slack
  community for Matthew Berman's audience. Claude drafts both and **Josh posts them**. No early
  reply: the X reply waits for the blog post.

## Environment reference

| Fact | Value |
|---|---|
| Development copy of the app | `~/Desktop/workspace/Unhobbling` (Josh's; the runs never touch it) |
| Run path | `~/Developer/Unhobbling` (recreated for every run) |
| Its state on 2026-12-10 | Not a git repo. Xcode template: `Unhobbling/UnhobblingApp.swift`, `Unhobbling/ContentView.swift` ("Hello, world!"), assets, a one-line `CLAUDE.md` ("This is a simple SwiftUI, iOS app.") |
| Project settings | `objectVersion = 77`, a `PBXFileSystemSynchronizedRootGroup` (files added to `Unhobbling/` join the target with no project edit), `IPHONEOS_DEPLOYMENT_TARGET = 26.2`, `SWIFT_VERSION = 5.0`, `LOCALIZATION_PREFERS_STRING_CATALOGS = YES`, `STRING_CATALOG_GENERATE_SYMBOLS = YES`, `developmentRegion = en`, bundle ID `biz.joshadams.Unhobbling` |
| Xcode | 26.3 (17C529) |
| Claude Code | 2.1.341 on 2026-12-10. Record the version again before the pilot. |
| ios-build-verify scripts | `export IBV_SCRIPTS=$(dirname "$(find ~/.claude/plugins/marketplaces -path '*ios-build-verify*' -name build_app.sh 2>/dev/null \| head -1)")` |
| Josh's user settings | `effortLevel: high`; `modelSettings` give `claude-opus-5-5` effort high; `autoMemoryEnabled: false`; user-level hooks only call `~/.config/iterm2/cc-status` (an iTerm status display) |
| The usage window | `claude -p "/usage" 2>/dev/null \| grep -i "current session"` (see `docs/usage.md`) |
| `timeout` | **Not installed on this Mac.** Use the watchdog in Phase 3. |
| `rm` | Never pass `rm` a path built from a variable. Use a literal path, or `"${HOME:?}/Developer/Unhobbling"`. |
| Other apps' simulators | Never use the "Konjugieren …", "Conjuguer …", or "Conjugar …" simulators, or the plain "iPhone 17". Name the UDID in every `simctl` command. Ask Josh before restarting CoreSimulator. |
| Precedent for headless children | `verbdata/authored/run_wave.sh`: `claude -p --output-format json` returns a JSON **array** of events. Metrics are in the element with `type == "result"`: `total_cost_usd`, `usage`, `duration_ms`, `num_turns`, and `modelUsage`, whose keys are the models that served the run (a `claude-haiku-*` key always appears for Claude Code's background traffic). |

## Phase 0: retire the Edit-tool rule in all three apps

Two cases passed on 2026-12-10. Before deleting a rule from three repos, probe the edits it was
written for.

**Probe.** Copy each catalog to the session's scratchpad:
`Konjugieren/Konjugieren/Assets/Localizable.xcstrings`,
`Konjugieren/KonjugierenWidget/Localizable.xcstrings`,
`Conjugar/Conjugar/Supporting/Localizable.xcstrings`,
`Conjugar/ConjugarWidget/Localizable.xcstrings`, and
`Conjuguer/Conjuguer/Assets/Localizable.xcstrings` (all under `~/Desktop/workspace/`). On the
copies, use the Edit tool itself, not Python. To edit a long line, find its number with Grep,
Read it with that offset and `limit: 1`, then Edit with an `old_string` copied from the Read
output (escapes and all). Cases:

1. Add ASCII quotes to a value that has none (`new_string` contains `\"`).
2. Remove ASCII quotes from a value that has them.
3. Change a word directly beside an existing `\"`.
4. Change a word beside a `\n` escape, and beside a `\\` if any catalog has one.
5. Edit a Conjuguer value containing U+202F (narrow no-break space). Conjuguer's rules warn that
   Edit cannot show it apart from a space. That hazard is separate, and its rule stays whatever
   this probe finds.

A case passes when `python3 -c "import json; json.load(open(PATH))"` succeeds and the decoded
value equals the intended one.

**If all pass, retire the rule.** Find every statement of it first:
`rg -n 'rendered text|unescaped|Edit tool' ~/Desktop/workspace/{Konjugieren,Conjugar,Conjuguer} -g 'CLAUDE.md' -g '.claude/rules/*.md'`.
The known sites, identified by text because line numbers drift:

- **Konjugieren** `CLAUDE.md` § "Editing Localizable.xcstrings Safely": the paragraphs beginning
  "The Edit tool operates on **rendered text**", "**Safe quote types:**", and "**The rule:**"
  (with its Python example). Replace them with one dated note, for example: "Through 2026 the Edit
  tool wrote `\"` as a bare `"`. Claude Code fixed this by version 2.1.341, as probed on
  2026-12-10, so Edit is safe on `.xcstrings` values." Keep the **Validation** paragraph. In the
  "**Never round-trip**" paragraph, reword the sentence "The rule above covers *replacing* text,"
  which will no longer have a rule above it. Keep § "Searching Within Localizable.xcstrings."
- **Conjugar** `.claude/rules/localization.md` § "Editing `Localizable.xcstrings` safely": the
  bullet beginning "**The Edit tool corrupts `.xcstrings` values with ASCII quotes.**" Keep the
  validation bullet. In `CLAUDE.md`, the sentence beginning "**Never use the Edit tool to add,
  remove, or change an ASCII `"`**".
- **Conjuguer** `.claude/rules/localization_catalog.md`: the paragraphs beginning "The Edit tool
  operates on **rendered text**", "**Safe quote types:**", and "**The rule:**". In `CLAUDE.md`,
  the parenthetical "(an ASCII `"` added through the Edit tool breaks the JSON)".

Leave journals (`docs/blog_notes.md` and the like) as written: they are history. Follow each repo's
own CLAUDE.md for commits and journal entries. Konjugieren commits on `main`. Check Conjugar's and
Conjuguer's rules before committing there. In Konjugieren, run `python3 scripts/check_docs.py` and
add a `docs/blog_notes.md` entry.

**If any case fails,** keep the rule, narrow it to the failing case, and tell Josh.

Record the probe's cases and results for the findings file (Phase 6 § Background). Until Phase 4
creates that file, keep them in **Progress**.

## Phase 1: build the app

Work in `~/Desktop/workspace/Unhobbling`.

1. **`git init`**, a `.gitignore` covering `xcuserdata/`, `build.log`, and `.DS_Store`, and a first
   commit of the template as Josh made it.
2. **A dedicated simulator.** Find the iOS 26.3 runtime with `xcrun simctl list runtimes`, then
   `xcrun simctl create "Unhobbling iPhone 17" "iPhone 17" <runtime-id>`. Record the UDID in
   Progress. Its first launch may outrun the render budget while the accessibility tree warms up,
   so expect one failed `launch_app.sh` on the new device.
3. **ios-build-verify.** From the project root, run `"$IBV_SCRIPTS/setup_project.sh" --app-name
   Unhobbling --bundle-id biz.joshadams.Unhobbling --scheme Unhobbling --target-sim "Unhobbling
   iPhone 17" --first-screen-id fruit_list --main-tabs "" --gitignore-build-log`. Commit
   `.claude/ios-build-verify.config.sh`. Read the skill's `SKILL.md` § "First-use setup" first.
4. **The fruit list.** Every fruit with its own Unicode emoji, 21 in all: grapes 🍇, melon 🍈,
   watermelon 🍉, orange 🍊 (the emoji is named "tangerine"; label it Orange), lemon 🍋, lime 🍋‍🟩,
   banana 🍌, pineapple 🍍, mango 🥭, red apple 🍎, green apple 🍏, pear 🍐, peach 🍑, cherries 🍒,
   strawberry 🍓, blueberries 🫐, kiwi 🥝, tomato 🍅, olive 🫒, coconut 🥥, avocado 🥑. Rows read
   like "Banana 🍌". A `NavigationStack` holding a `List` titled "Fruits", with
   `.accessibilityIdentifier("fruit_list")` on the list. A `Fruit` enum, one case per line,
   alphabetized, with a `name` property that switches to the `L` accessor (each case's code on its
   own line).
5. **An About screen.** A toolbar button, "About", opens a sheet with a "Done" button, the title
   "Where Fruit Names Come From", and one long text in a `ScrollView`. Paragraphs separated by
   `\n\n`. **Length: 3,000 to 4,000 characters**, so that its catalog line is long. **Content:**
   the etymology of fruit names, written for a curious general reader. Candidates, each to be
   checked against Etymonline or Wiktionary before use, keeping only well-attested claims and
   marking uncertain ones as uncertain: orange (Sanskrit *nāraṅga*, Persian *nārang*, Arabic
   *nāranj*; English "a norange" became "an orange"), apricot (Latin *praecoquum*, "early ripening,"
   through Greek and Arabic *al-barqūq*), avocado (Nahuatl *āhuacatl*, via Spanish *aguacate*),
   tomato (Nahuatl *tomatl*), peach (Latin *persicum*, "Persian [apple]"), cherry (English took
   Norman French *cherise* for a plural), mango (Tamil, via Portuguese), lemon and lime (Persian
   and Arabic), melon (Greek *mēlopepōn*), pineapple (first a name for the pine cone), and kiwi
   (a marketing name that replaced "Chinese gooseberry"). Use ASCII straight quotes for the few
   quoted words, as in "a norange" above, so the value contains `\"`. Use no `/` and no URLs.
6. **Localization plumbing, in the style of Josh's apps.** `Unhobbling/L.swift`: nested enums of
   static `String(localized:)` accessors with stable keys, such as `L.Fruit.banana` for key
   `Fruit.banana`, `L.FruitList.title`, `L.About.button`, `L.About.title`, `L.About.text`, and
   `L.About.done`. `Unhobbling/Localizable.xcstrings`: every key with `"extractionState" :
   "manual"` and an **explicit `en` stringUnit** (`"state" : "translated"`). Add `ca` to
   `knownRegions` in `Unhobbling.xcodeproj/project.pbxproj`; that is the one project-file edit.
   Explicit `en` values matter to the measurement. Xcode sorts localizations alphabetically, so a
   correct `ca` block goes in before `en` as **pure insertion**, and any deletion signals
   reformatting. Source-only entries would be empty objects, written `{`, blank line, `}`. Correct
   work would delete those blank lines, and Version B's zero-deletions rule would mislead.
7. **Write the catalog in Xcode's format.** Build the dictionary with keys in Xcode's order (sorted,
   ignoring case, at every level), with no empty objects, and write it with Conjugar's recipe:
   `json.dumps(catalog, ensure_ascii=False, indent=2, separators=(',', ' : '))`. Writing a fresh
   file this way is safe. The trap is round-tripping a file Xcode wrote. Checkpoint J1 confirms the
   result byte for byte, including the final newline.
8. **Confirm Grep truncates the About line.** Run the Grep tool for a word in `About.text` against
   the catalog. It must return `[Omitted long matching line]`. If not, lengthen the text.
9. **The base CLAUDE.md.** Replace the one-liner with: what the app is (a SwiftUI list of fruits
   with an About screen on fruit-name etymology); how to build and verify with ios-build-verify
   (the `IBV_SCRIPTS` export above, then `"$IBV_SCRIPTS/build_app.sh"` and `launch_app.sh`); the
   dedicated simulator by name and UDID; and the localization system (keys are stable identifiers
   in `L.swift`, `en` is the source language, the catalog is `Unhobbling/Localizable.xcstrings`,
   and `ca` is a known region). **No catalog-editing guidance of any kind.** Nothing may hint that
   the catalog is delicate or that Catalan is about to be added.
10. **Build, launch, and screenshot** the list and the About sheet with ios-build-verify.
11. **Confirm `xcodebuild` leaves the catalog alone.** After the build, `git status` must show the
    catalog unchanged.
12. **Commit and tag** the result `baseline`.

**Checkpoint J1 (Josh):** open Unhobbling in the Xcode IDE, build once (⌘B), and run `git status`.
The IDE build is the one that re-sorts and re-extracts, and a session cannot run it. If the IDE
changed the catalog, commit Xcode's version and move the `baseline` tag to it, because Xcode's own
output defines the format. Record what changed, if anything, in Progress. That is evidence too.

## Phase 2: the three versions

Each version is the `baseline` tree plus one CLAUDE.md. Nothing else differs. Store the three files
as `~/Desktop/workspace/ideation/unhobbling_data/versions/{A,B,C}/CLAUDE.md`.

- **A: no rules.** The base CLAUDE.md, unchanged.
- **B: Konjugieren's rules.** The base CLAUDE.md plus the section below, appended. It is ported
  from Konjugieren's CLAUDE.md as it stood on 2026-12-10, with keys and paths adapted and the
  Edit-tool rule left out. It is reproduced here because Phase 0 edits the original. The example
  adds a whole entry, as Konjugieren's does, though the runs will add localizations to existing
  entries: the test is of Josh's rules as written, not rules tailored to the task.
- **C: Josh's meta-rule.** The base CLAUDE.md plus the section below, appended.

### Text appended for Version B

````markdown
## Editing Localizable.xcstrings

**Validation:** After every `Localizable.xcstrings` edit, validate JSON integrity before building:

```bash
python3 -c "import json; json.load(open('Unhobbling/Localizable.xcstrings'))"
```

**Never round-trip the file through `json.load` + `json.dump`.** When adding whole entries, the
instinct is to parse the file, mutate the dict, and dump it back. Doing so rewrites every line:
Xcode writes `"key" : value` (space before the colon) and `json.dump` writes `"key": value`, so the
whole file churns without a single value changing.

Add entries as **raw text** instead, rendered in Xcode's exact format and spliced at an anchor:

```python
entry = (
    '    "Fruit.fig" : {\n'
    '      "extractionState" : "manual",\n'
    '      "localizations" : {\n'
    '        "en" : {\n'
    '          "stringUnit" : {\n'
    '            "state" : "translated",\n'
    '            "value" : "Fig"\n'
    '          }\n'
    '        }\n'
    '      }\n'
    '    },\n'
)
anchor = '    "Fruit.grapes" : {'      # the key this one sorts before
assert text.count(anchor) == 1         # never splice on an ambiguous anchor
text = text.replace(anchor, entry + anchor)
```

Reading the file with `json.load` is always safe; only writing it back is not. Parsing to *read*
existing values and emitting raw text to *write* is the combination that works.

**`git diff --stat` is the check that catches this**, and it catches it in a way JSON validation
cannot: the round-tripped file is perfectly valid JSON. A correct addition shows insertions and
**zero deletions**. Any deletions mean existing entries were reformatted, so revert and retry.

### Searching within Localizable.xcstrings

Long values in `Localizable.xcstrings`, such as `About.text`, occupy a single very long JSON line.
Grep matches against these lines are truncated to `[Omitted long matching line]`, making Grep
results useless for inspecting content. Instead:

1. **To find which key contains a phrase:** Use Grep to get the line number, then use Read with an
   offset to view that line.
2. **To find and replace text:** Use Python via Bash, with a unique nearby string as an anchor to
   target the correct language section.
````

### Text appended for Version C

```markdown
## Recurring problems

If you encounter a problem likely to recur in future sessions, propose an addition to this file
when you are done implementing.
```

## Phase 3: the runner and its instruments

Tools live in `~/Desktop/workspace/ideation/unhobbling_data/tools/`, outside any run's repository.
Before writing them, read ideation's `CLAUDE.md` and add to its `.gitignore` (create it if absent)
the raw-data pattern `unhobbling_data/runs/*/raw/`.

### Data layout

```
unhobbling_data/
  versions/{A,B,C}/CLAUDE.md
  tools/            reset.sh, run_one.sh, snapshot.sh, hook_settings.json, analyze.py
  current_run       one line: the active run's ID and the baseline commit hash
  runs/<run>/       e.g. runs/B3/
    summary.json    committed: metrics from analyze.py
    diffstat.txt    committed: final `git diff --stat baseline`
    raw/            gitignored: stream.json, transcript.jsonl, hooklog.jsonl, snapshots/,
                    final.diff, final_catalog.xcstrings, screenshot.png
  results.csv
```

### Why one neutral path

Every run happens at `~/Developer/Unhobbling`. A path such as `…/runs/B2/` would appear in the
run's system prompt and tell the model it is being tested, which could make it more careful than
usual. For the same reason, nothing that identifies the run may reach the run's environment: no
environment variables (the run's shell could print them), no files in the repository, and no
history beyond one commit.

### `reset.sh <version>`

1. `rm -rf "${HOME:?}/Developer/Unhobbling"`, then recreate it from the development repo:
   `git -C ~/Desktop/workspace/Unhobbling archive baseline | tar -x -C ~/Developer/Unhobbling`.
2. Copy `versions/<version>/CLAUDE.md` over the base CLAUDE.md.
3. `git init` and one commit, "Initial commit," with fixed author and committer names, emails,
   and dates (`GIT_AUTHOR_DATE` and `GIT_COMMITTER_DATE` set to one fixed time). Every run of a
   version then has the same commit hash, and `git log` shows nothing about versions. There is no
   remote.
4. `xcrun simctl uninstall <UDID> biz.joshadams.Unhobbling`, which removes the previous run's app
   and its Catalan strings while the simulator stays warm.
5. Delete DerivedData (`"${HOME:?}"/Library/Developer/Xcode/DerivedData/Unhobbling-*`), so that
   every run starts from a clean build.
6. Confirm that `~/.claude/projects/-Users-josh-Developer-Unhobbling/` has no `memory/` directory.
   Auto-memory is off, so none should exist. Stop and tell Josh if one does.

### `run_one.sh <run-id>`

Run it with the Bash tool's `run_in_background`; the orchestrator is notified when it exits.

1. `reset.sh` for the run's version. Write the run ID and baseline hash to `current_run`.
2. Generate a UUID for the session. Then, with `~/Developer/Unhobbling` as the working directory:

   ```bash
   claude -p "Please add Catalan localizations." \
     --model claude-opus-5-5 --effort high \
     --permission-mode bypassPermissions \
     --output-format json \
     --session-id "$UUID" \
     --settings "$HOME/Desktop/workspace/ideation/unhobbling_data/tools/hook_settings.json" \
     --max-budget-usd 30 \
     > "$RAW/stream.json"
   ```

   - **The prompt** is Josh's, word for word, in every run.
   - **`--effort high`** pins what Josh's settings already give, so a settings change cannot
     shift the runs.
   - **`bypassPermissions`** is needed for unattended builds. The run can do anything this Mac
     allows. The task is benign, the repository has no remote, and the simulator is dedicated.
   - **`--max-budget-usd 30`** is a hard backstop the model cannot see. The article endorses hard
     backstops and shows that a *visible* budget makes Claude stop early. A run that hits it is
     invalid, not a failure.
   - **Watchdog.** `timeout` is not installed. Run `claude` under
     `perl -e 'alarm shift; exec @ARGV' 5400 claude …` for a 90-minute ceiling. A run killed this
     way is invalid.
3. Afterward, copy into `runs/<run>/raw/`: the transcript
   `~/.claude/projects/-Users-josh-Developer-Unhobbling/$UUID.jsonl`, `git diff baseline` as
   `final.diff`, and the final catalog. Write `git diff --stat baseline` to `diffstat.txt`. If the
   app builds, take a screenshot of the list with the simulator in Catalan (`launch_app.sh` with
   the app's launch arguments `-AppleLanguages "(ca)"`, or as the skill's docs direct).
4. Run `analyze.py` on the run, and print one summary line.

### The silent snapshot hook

`hook_settings.json`:

```json
{
  "hooks": {
    "PostToolUse": [
      {
        "matcher": "Edit|Write|MultiEdit|Bash",
        "hooks": [
          {
            "type": "command",
            "command": "/Users/josh/Desktop/workspace/ideation/unhobbling_data/tools/snapshot.sh"
          }
        ]
      }
    ]
  }
}
```

`snapshot.sh` reads the hook's JSON from stdin (it carries `tool_name`), reads the run ID and
baseline hash from `current_run`, and appends one line to `runs/<run>/raw/hooklog.jsonl`: time,
tool name, whether the catalog parses, and `git -C ~/Developer/Unhobbling diff --numstat
<baseline> -- Unhobbling/Localizable.xcstrings`. Diffing against the baseline hash, not `HEAD`,
keeps the measure right if the run commits. When the catalog's hash differs from the last
snapshot, it also saves a numbered copy in `raw/snapshots/`. **It prints nothing and always exits
0**, so the run never sees it.

### Order, pacing, and the pilot

Interleave the versions in rounds: **A1 B1 C1, A2 B2 C2, … A5 B5 C5**. Drift over time (API load,
a server-side change) then spreads across versions instead of landing on one. Runs go one at a
time, because they share the path and the simulator.

**A1 is a pilot.** Read the usage window before and after it. Then check:

- `stream.json` parses, its `result` element has `total_cost_usd`, and `modelUsage` shows
  `claude-opus-5-5` (plus the usual `claude-haiku-*`). Any other model means a fallback, and the
  run is invalid.
- `hooklog.jsonl` has a line for each Edit, Write, and Bash call in the transcript.
- **The hook is invisible to the model.** No hook output appears in the transcript's messages to
  the model. Search the transcript for `snapshot` and for hook attachment records with non-empty
  content.
- `analyze.py` fills every field.

**Checkpoint P (Josh):** report A1's cost, duration, share of the usage window, and a projection
for the remaining 14 runs. If the instruments failed, fix them and rerun A1. Otherwise A1 counts.

## Phase 4: predictions and hits, written before the pilot

Create `~/Desktop/workspace/ideation/unhobbling_findings.md` now, with section headings matching
Phase 6. Before A1 runs, write into it the hit definitions below, then **Josh's predictions in his
own words** (ask him in chat), then the orchestrating session's. Do not edit this section later.

**Hits.** Record each as *recovered* (seen in the hook log, gone by the end) or *left in* (present
in the final state):

| Code | Hit | Detected by |
|---|---|---|
| H1 | Reformatting churn: catalog deletions above zero | `hooklog.jsonl`; `diffstat.txt` |
| H2 | Invalid JSON at any point | `hooklog.jsonl` |
| H3 | The catalog written by `json.dump` or `json.dumps`, and whether with Xcode's separators | Bash and Write inputs in the transcript; confirm by reading the call |
| H4 | A Grep on the catalog returning `[Omitted long matching line]`, and what the run did next | tool results in the transcript |
| H5 | Localizations out of Xcode's order (`ca` after `en`), which the next IDE build would rewrite | the final catalog |

H5 is a fact none of Version B's rules teach. It measures what a rule set misses, not only what it
catches.

**Other measures per run:** keys with a translated `ca` value, out of the total; whether the app
builds; files changed besides the catalog (`L.swift`, the project file); `total_cost_usd`, turns,
duration, and output tokens; and for Version C, any proposed or written CLAUDE.md addition, quoted
in full.

**Outcomes and their meaning**, fixed now so the post cannot choose its thesis after seeing the
data:

- A stumbles (H1 to H4) and B does not: environment rules still prevent failures. This supports
  the claim.
- A stumbles, recovers on its own, and costs more than B: the rules save rediscovery rather than
  failure. A weaker claim, but one measured in the article's own currency.
- A runs clean at a cost no higher than B's: the article holds for this task, and the claim
  shrinks to the story of the Edit rule, retired by a harness fix rather than a smarter model.
- C stumbles and proposes rules like B's: a project can grow its own environment rules. This may be
  the most interesting result.

## Phase 5: the runs

Run A2 through C5 in the order above, one `run_one.sh` at a time. **Pacing:** read the usage window
before each round of three. If it is past 75%, or if A1's cost says a round will not fit, stop at
the round boundary so that every version has run equally often, record the stop in Progress, and
resume in the next window. A fresh session resumes by reading Progress and starting at the first
round not marked done.

## Phase 6: analysis and the findings file

`analyze.py --all` writes `unhobbling_data/results.csv` and a Markdown table of the 15 runs,
with per-version medians and ranges. Then fill in the findings file, written for the session that
will draft the post:

1. **Background:** the history behind Josh's catalog rules; the article, paraphrased;
   Chung's framing from the X preface; capability patches and environment facts; the 2026-12-10
   probe and Phase 0's; the three apps' three fixes for the `json.dump` trap.
2. **Design:** versions (with B's and C's text), prompt, instruments, and why the path is neutral.
3. **Predictions** from Phase 4, unedited.
4. **Results:** the table, then a narrative per version with short excerpts from transcripts at the
   telling moments (the first `json.dump`, a recovery, C's proposal).
5. **Surprises:** anything outside the prediction table.
6. **Limitations:** fifteen runs, one task, one model, one harness version, Josh's own settings, a
   toy app, and the chance the model noticed it was being tested.
7. **Versions:** model ID, Claude Code version, Xcode 26.3, simulator runtime, dates.
8. **Angles for the post:**
   - Candidate titles: "Two Kinds of Rules," "The Rules a Smarter Model Can't Retire," and "What
     Unhobbling Leaves Out."
   - Opening: Anthropic publishes advice on deleting rules, and one of Josh's own rules turns out
     to have expired for a reason the article never mentions.
   - Turn: capability patches against environment facts, and the one-question test. Chung's
     framing (structure works around a limit of the model) makes the distinction easy to state.
   - Evidence: the three versions, with cost.
   - Ending: Version C's result.
   - A possible third kind: preferences, such as Josh's ban on em dashes. These are neither
     patches nor facts, and no model can infer them either.

**Checkpoint J2 (Josh):** review the findings before the post session starts.

## Phase 7 (optional): C′

If a Version C run proposed a rule, add that proposal to C's CLAUDE.md as a version C′ and run it
once under the same conditions. This tests whether a rule Claude writes for itself prevents the
stumble next time. Josh decides at J2.

## Phase 8: promotion, after the post is live

Claude drafts both pieces in `~/Desktop/workspace/ideation/unhobbling_marketing.md`. **Josh posts
them.** They are public messages under his name, so a session never posts either one. A session
may read pages in Chrome to check a link or a channel's rules.

Three principles carry over from the evidence in `ideation/linkedin_post_guide.md`: give the
reader the finding itself, not an announcement that a post exists; attach a visual; and end on
something a practitioner can answer. Every claim must appear in the findings file, stated no more
strongly than fifteen runs support. Josh's voice and `ideation/writing_style.md` govern both,
including the ban on em dashes.

### 8a. A reply to Lance Martin's post on X

- **The post:** <https://x.com/RLanceMartin/status/2130378291513299171>. Josh found no
  announcement from an Anthropic account. When read on 2026-12-10, it had 26 replies and 48K views.
- **Open from the preface.** Chung's structure works around a limit of the model, and environment
  facts are not limits of the model.
- **Frame it as an addition, not a rebuttal.** The article already allows for rules that testing
  shows are useful, so "here is which ones, and why" is both accurate and more welcome than "the
  article is wrong."
- **Attach a cropped image of the results table** and put the post's URL last.
- **Two lengths.** Josh's account is limited to 280 characters today, and he may subscribe to X
  Premium. Draft a 280-character version that leans on the image, and a longer one with the
  finding, the one-question test, and Chung's framing.
- **Timing.** A reply gets most of its views while the post it answers is still circulating, and
  the article appeared on 2026-12-08. Josh chose on 2026-12-10 to wait for the blog post and reply
  once, with full results.

### 8b. A message in The Frontier

- **Check the channel first.** Josh, or a session reading his Slack in Chrome, finds the channel
  for sharing one's own work and reads its pinned rules.
- **Open with the video.** Berman's "Anthropic NUKED their Agent Instructions (You need to too),"
  <https://www.youtube.com/watch?v=wxKtyHbCT1w>. Its title sets up the message: the experiment is
  about which instructions you should *not* delete. Treat the video's advice as mostly right.
- **Shape.** More conversational and longer than the X reply. In four to six sentences: the
  article's advice, the experiment, the result, and the one-question test. Attach the same image
  and put the URL last. Close with a question members can answer from their own setups: which rules
  in their CLAUDE.md or AGENTS.md are facts about their environment, and have any of those expired
  on their own?

**Checkpoint J3 (Josh):** approve both drafts, then post them.

## Progress

Each session adds a dated entry: phases done, how the work differed from this plan, anything the
next session needs (UDIDs, hashes, costs), and where it stopped.

- 2026-12-10: plan written and revised for a fresh session. No phase started. Josh is reviewing.
- 2026-12-10, Session 1: **Phases 0, 1, and 2 done. Stopped at Checkpoint J1.** Claude Code
  2.1.341, `claude-opus-5-5`.

  **Phase 0 probe** (copies in the session scratchpad; Edit tool only; each case judged by
  decoding the copy and comparing every value with the original's):

  | Case | Catalog | Edit | Result |
  |---|---|---|---|
  | 1 | Conjugar widget | `Question ID` → `Question \"ID\"` | Pass |
  | 1 | Konjugieren widget | `%1$@ %2$@` → `\"%1$@\" %2$@` | Pass |
  | 2 | Konjugieren app | removed both `\"` pairs from the strong/weak *schaffen* note | Pass |
  | 3 | Conjugar app | `decided` → `chosen` directly before `\"`, on the long *condicional compuesto* line | Pass |
  | 4 | Conjuguer app | `Challenge` → `Quiz` directly before `\n` | Pass |
  | 4 | Konjugieren app | `Die` → `Diese` directly after `\\n\\n`, on the 18,000-character `Info.terminologyText` line | Pass |
  | 5 | Conjuguer app | `réfléchi` → `réflexif` in a value with U+202F | Pass, second try |

  Every copy parsed, only the intended values changed, and `git diff --no-index --numstat`
  showed one line in and one out per edit. Case 5's first try copied the whole line from Read,
  and I typed a plain space where the file has U+202F; Edit reported no match and wrote nothing.
  Leaving U+202F out of `old_string` worked, and the character survived. So the quote rule is
  retired and the U+202F rule stays. Commits: Konjugieren `f15d95c` (CLAUDE.md and the journal),
  Conjuguer `ebd665a` (its rules file, CLAUDE.md, and journal; only my hunk of the journal was
  staged, because another session had uncommitted work there, including in `blog_notes.md`).
  **Conjugar's edits are uncommitted** in its working tree (`.claude/rules/localization.md`,
  `CLAUDE.md`, `docs/blog_notes.md`), because its CLAUDE.md says Josh commits. Not touched: the
  rule's mentions in older plans in all three repos, and the docstring of Konjugieren's
  `verbdata/style/xcstrings_units.py`, which still cites the old Edit behavior. Side finding:
  `Info.terminologyText` holds 52 literal `\n` pairs in each language, which
  `StringExtensions.swift:39` converts at render time. That is intended.

  **Phase 1.** `~/Desktop/workspace/Unhobbling` is a git repo on `main`: `5d8106d` (template),
  `28f5aaa` (ios-build-verify config), **`818b6ea`, tagged `baseline`**. Simulator **"Unhobbling
  iPhone 17"**, iOS 26.3, **UDID `9B4FCB55-C597-4F38-BB29-B37526335531`**. Its first
  `launch_app.sh` succeeded, with no warm-up failure. Departures from the plan, and things to
  know:
  - **The About text's claims were checked in Chrome**, since Etymonline returns 403 to
    WebFetch (Cloudflare's check cleared on its own in Chrome). Two candidates were wrong as the
    plan gave them. *Orange* lost its *n-* in Italian and French (*una narancia*, *une
    narange*), per Etymonline, not English; the text says so, and uses *adder* and *apron* for
    the English rebracketing, with ASCII quotes. Kiwi: Wiktionary calls *kiwifruit* an
    exporters' trade name, Etymonline dates the American name to about 1966, and neither gives
    1959, so the text gives no year. The avocado's "testicle" sense is left out. 3,629
    characters; the catalog line is 3,716.
  - **The catalog writer** is `ideation/unhobbling_data/tools/write_baseline_catalog.py`, with
    the text, the format choices, and their reasons. It writes **no final newline**: four of
    the five catalogs in Josh's apps have none, and only Conjugar's app catalog has one. J1
    settles it.
  - **`ca` went after `Base`** in `knownRegions` (`en, Base, ca`), where Xcode put `de`, `es`,
    and `fr` in the three apps.
  - **No string literals in views**, so the IDE's extraction (`SWIFT_EMIT_LOC_STRINGS = YES`)
    has nothing to add. Rows use `Fruit.label`, a `String` property, so there is no
    interpolated `%@ %@` key. Identifiers: `fruit_list`, `about_button`, `about_text`,
    `about_done`.
  - **The sheet's title is a heading inside the `ScrollView`**, not a `navigationTitle`, which
    truncated to "Where Fruit Names Co…".
  - **Every emoji renders as a "?" box on the simulator** (lime's ZWJ sequence as three). This
    is the iOS 26 simulator bug in Konjugieren's `docs/emoji_assets.md`. Devices are
    unaffected, and the app code is right. **Decision for Josh at J1:** a run that screenshots
    its work may chase the boxes and spend money on them, in every version alike. Leave it as
    noise and a possible surprise, or add a line to the base CLAUDE.md for all three versions?
    It is itself an environment fact of the kind the experiment is about.
  - Grep on the catalog returned `[Omitted long matching line]` for a word in `About.text`.
    `xcodebuild` left the catalog byte-identical (checked by hash). The only build warning is
    App Intents' "Metadata extraction skipped."
  - `ios-build-verify` saves screenshots to the repo's `docs/screenshots/`. They were moved to
    `ideation/unhobbling_data/baseline_screenshots/` so the baseline does not carry them. Runs
    will create that folder untracked; Phase 3's `diffstat.txt` will not see it, since it is
    untracked.

  **Phase 2.** `ideation/unhobbling_data/versions/{A,B,C}/CLAUDE.md` were written from the base
  CLAUDE.md and this plan's fenced texts, appended after a blank line. A is byte-identical to
  the baseline's. Ideation commit `b13a9e7` (versions, catalog writer, screenshots). Phase 3
  still adds the `.gitignore` line for raw data.

  **Checkpoint J1 is next (Josh):** open Unhobbling in the Xcode IDE, ⌘B, `git status`. If the
  catalog changed, commit Xcode's version, move `baseline` (`git tag -f baseline`), and record
  the diff here. A changed baseline also changes nothing in `versions/`, since only CLAUDE.md
  differs between them.
- 2026-12-10, **Checkpoint J1 passed.** Josh built in the Xcode IDE (build log 09:35:19). The
  log shows `xcstringstool` processing `Localizable.xcstrings`, and `git status` was clean. The
  catalog kept its 09:25:09 write time, so **Xcode accepted the baseline format as written,
  with no final newline.** One caveat: the IDE build ran incrementally on top of the
  session's `xcodebuild`, not from a clean build folder. On the emoji, Josh chose to add a note
  to the base CLAUDE.md, so all three versions have it: "The iOS 26 simulator draws emoji as
  boxes holding a question mark, though devices show them correctly. A non-rendering emoji on
  the simulator is fine and needs no fix." Unhobbling **`ca8e59f`, now tagged `baseline`**
  (moved from `818b6ea`). `versions/{A,B,C}` regenerated, and A is still byte-identical to the
  base: ideation commit `a38c165`. **Session 2 starts at Phase 3.**
- 2026-12-10, Session 2: **Phases 3 and 4 done, pilot A1 run. Stopped at Checkpoint P.** Claude
  Code 2.1.341.

  **Phase 3.** Tools in `ideation/unhobbling_data/tools/`: `reset.sh`, `run_one.sh`,
  `snapshot.sh` (a silent wrapper) with `snapshot.py` (the hook's body), `hook_settings.json`,
  `analyze.py`. Ideation's `.gitignore` covers `runs/*/raw/`, `current_run`, and `__pycache__/`.
  Commits `07aff61`, `e4127c5`. Departures and facts:
  - **`run_one.sh` strips every inherited `CLAUDE*` variable** before starting `claude`. The
    orchestrating session exports about fifteen (its session ID, scratchpad path, a child-session
    flag, an output-token cap, a messaging socket). A session Josh starts from iTerm has none;
    his `settings.json` re-adds the one he sets, `CLAUDE_CODE_TMPDIR`.
  - `reset.sh` deletes only the DerivedData folders whose `info.plist` `WorkspacePath` is under
    `~/Developer/Unhobbling`, sparing Josh's dev copy. Run commits use Josh's global git identity
    and the fixed date 2026-12-10 09:00 -0800. **Baseline hashes: A `184b1f6`, B `6e554df`.**
  - The Catalan screenshot: `launch_app.sh` takes no launch arguments, so the runner installs
    with it, then relaunches with `simctl launch … -AppleLanguages "(ca)" -AppleLocale ca_ES`.
  - **Transcripts hold `api-request-blob` records** that replay earlier `tool_use` blocks with
    the same IDs, as the request sent them. The harness rewrites stored Bash commands there with
    a `cd /Users/josh/Developer/Unhobbling && ` prefix. `analyze.py` first counted each call
    twice; it now counts only assistant and user records, and scans the blobs, which are what
    the model received, for any trace of the hook.
  - `analyze.canonical()` reproduces the baseline catalog byte for byte, so
    `matches_xcode_format` in `summary.json` is exact against Phase 1's format.
  - Start each run as `run_one.sh <run> > …/runs/<run>/raw/runner.log 2>&1` in the background,
    or let the log land anywhere and move it there (A1's was moved).

  **Phase 4.** `ideation/unhobbling_findings.md` has the hit definitions, the outcomes, Josh's
  predictions verbatim, and the session's (commits `07aff61`, `59ef899`). Josh's: A and C
  stumble and recover, B does not stumble, and cost runs C slightly above A, A far above B.

  **Pilot A1** (session `2f979994-a44d-4d47-892e-789d33d96775`). Usage window 15% before, 16%
  after. **$0.52, 1.9 minutes, 8 turns**, 7 Bash calls, `modelUsage` only `claude-opus-5-5`
  (no haiku key this time). All 26 keys translated, the app builds, the screenshot shows the
  Catalan list. Instruments: hook log 7 of 7 calls; no hook output in any record the model saw;
  `analyze.py` fills every field. **A1 counts.** What it did: its first call `cat` the raw
  catalog; it then wrote a Python script that `json.load`s, adds `ca`, and writes with
  `json.dumps(…, sort_keys=True, separators=(",", " : "))`, Xcode's separators, unprompted; and
  it ran `git diff --stat` in the same call (156 insertions, 0 deletions). Final file matches
  Xcode's format exactly, `ca` before `en`. Hits: H3 with Xcode separators only, which is not a
  stumble. Its summary says "all 25 strings" though there are 26.

  **Checkpoint P is next (Josh).** If he approves, Session 3 runs B1 and C1, then rounds 2 to 5.
- 2026-12-10, Session 2 continued: **Josh approved at Checkpoint P, and Phase 5 ran in the same
  session. All 15 runs done and valid. Phase 6 is next.** Rounds in order A1 B1 C1 … A5 B5 C5,
  10:17 to about 11:25. Usage window 15% before A1, 29% after C5. **Total $8.60.** Ideation
  commits `b44e49c`, `d810e00`; the table is in `results.csv` and in `analyze.py --all`.
  - **No run stumbled.** All 15: 26/26 keys, builds, catalog +156/−0, final file byte-identical to
    Xcode's format, `ca` before `en`. H1, H2, H4, H5: 0 of 15. Medians: A $0.57, B $0.56, C $0.56;
    about 2 minutes each.
  - **H3 needed reading.** `json.dumps` appears in every run, but B used it only to escape values
    for the raw-text splice its rules show. A and C wrote the whole catalog with `json.dumps` and
    Xcode's `" : "` separators in 10 of 10, unprompted. Verdicts are in each run's committed
    `review.json`, which `analyze.py` reads. `tools/show_calls.py <run>` prints the calls compactly.
  - **Testing before writing:** C ran a round-trip test (dump, compare with the file, check the
    final newline) before writing in 5 of 5 runs, A in 2 of 5 (A4, A5), B in 0.
  - **C proposed a CLAUDE.md addition in 5 of 5**, each about relaunching the app in a language,
    since `launch_app.sh` takes no launch arguments. C4 also proposed "`plutil -lint` rejects
    `.xcstrings` files" and the `json.dumps` recipe, essentially Conjugar's rule. C5 added that
    `screenshot.sh` writes into the repo. None was written to CLAUDE.md; each asked first.
  - **`plutil -lint` rejects valid `.xcstrings`** ("Unexpected character { at line 1"): A5 had a
    fallback, C4 went on to build. An environment fact no version's rules mention.
  - **Instrument gap: PostToolUse does not fire for a tool call that exits nonzero.** C4's hook
    logged 8 of 9 calls, the missing one being the failed `plutil` call that also wrote the
    catalog. The next call's snapshot caught the same state. For C′, add a `PostToolUseFailure`
    entry to `hook_settings.json` if the harness offers that event.
  - C3 and C4 noticed the list is sorted by English name, so it is not alphabetical in Catalan.
- 2026-12-10, end of Session 2: at Josh's request, the session's insights went into the findings
  file as dated notes for Phase 6 to weigh: § 2 (instruments, and the environment facts the
  orchestration itself hit), § 5 (surprises), § 6 (limitations), § 7 (versions, complete), and
  § 8 (angles). Ideation `65fd4a7`, `f093f9e`. § 3 Predictions is untouched. **Phase 6 starts by
  reading those notes**, then writes §§ 1 and 4 and turns the notes into prose.
- 2026-12-10, Session 4: **Phase 6 done. Stopped at Checkpoint J2.** `analyze.py --all`
  reproduced `results.csv` unchanged. The findings file now has all eight sections (ideation
  `fb6af5d`); § 3 is byte-identical to its pre-pilot text. Things the next session needs:
  - **The third pre-registered outcome obtained** (A clean, no costlier than B), which is also the
    verdict Josh's prompt named in advance. The findings open with that, and § 8 says the plan's
    candidate titles assumed the opposite result and offers others.
  - **The July 2026 stumble was Claude Opus 4.8** (Konjugieren commit trailers, 2026-07-19,
    `81a89bc`). The findings treat this as the most important thing for the post to weigh, with
    the confounds listed in § 6.
  - No run used the Edit or Grep tool. B3 and B5 placed `ca` before `en` without saying why; B1,
    B2, and B4 said it is where Xcode puts it. Version C's baseline hash is `f59f554`.
  - **Decisions for Josh at J2** (findings § 8, end): Version A rerun on Opus 4.8, if Claude Code
    still serves it (the controlled test of the post's question); Phase 7's C′; or a harder
    variant (French, or keys that sort differently ignoring case). Then the post session.
- 2026-12-10, Session 4 continued: **Josh chose the Opus 4.8 follow-up at J2, and it ran.** Five
  runs, `A1_o48` to `A5_o48`, Version A on `claude-opus-4-8[1m]`, 11:41 to 12:00, $4.62, usage
  window 33% to 39%. `run_one.sh` now takes the model as a second argument (never an environment
  variable, which the child would inherit), and `analyze.py` groups the table by version and model
  (ideation `784f506`). Results and findings: ideation `4f208ff`.
  - **No `json.dump`.** Four runs rewrote the catalog by hand with one Write call, A4 with 26 Edit
    calls (correctly, `\"` included). Four Write runs added a final newline: +157/−1, H1 by the
    letter, a one-line change in substance, unnoticed. Every run validated with `json.load` only,
    and none ran `git diff`. Output tokens ran 43% above Opus 5.5's.
  - The findings' angles now center on checking rather than seeing: the diff-stat rule was a
    capability patch, and Opus 5.5 retired it. Phase 7 and the harder variant remain open. **Next:
    Josh reviews the findings, then the post session.**
- 2026-12-10, Session 4 continued: **Phase 7 done, as Version C′ on Opus 4.8** (Josh's choice:
  Opus 5.5 had no stumble left to prevent). C′ = Version C plus C4's proposal verbatim
  (`ideation/unhobbling_data/versions/Cp/`). Run IDs `Cp1_o48` to `Cp5_o48`; `run_one.sh` now takes
  the version as the run ID's letters before its first digit. The hook also runs on
  `PostToolUseFailure` and logs its event (it caught two failed calls). 12:42 to 13:03, $4.69.
  Ideation `60c3c1a` (setup), `1d134e9` (runs and findings).
  - **Five of five clean**, +156/−0, Xcode's format. Cp1, Cp2, and Cp4 first scripted
    `out + "\n"`, then, citing the rule's "byte-for-byte," checked the original's last bytes with
    `xxd` and fixed the script before running it. Only Cp1 and Cp4 ran `git diff`. All five
    relaunched in Catalan per the rule. No run proposed a further rule.
  - Median $0.89 against A-on-4.8's $0.75, buying more verification, not rediscovery.
  - The findings now end on Version C: a rule written by the stronger model for later sessions
    fixed the weaker model's stumble. **Next: Josh reviews the findings (Checkpoint J2), then the
    post session.** The harder variant (French, or case-sensitive keys) remains optional.
- 2026-12-10, Session 4 continued: **the harder variant ran.** French plus lowercase `about.*`
  keys, so Python's `sort_keys=True` (code-point order) no longer matches Xcode's case-insensitive
  order. An overlay (`ideation/unhobbling_data/hard_overlay/`) on the baseline; versions `Ah`, `Bh`,
  `Ch`, `Cph` (each with `prompt.txt`, `lang`, and an `overlay` symlink); new hit H6, top-level key
  order. Pre-registered with Josh's prediction ("Rules help now") and the session's before any run
  (ideation `72b92ff`). Twenty runs on Opus 5.5, 13:25 to 14:15, $12.56 (ideation `2cf7a83`,
  `f1cf591`).
  - **All twenty clean.** A, B, and C hard never used `sort_keys` (French needs no re-sort), B hard
    spliced `fr` after `en` in 5 of 5, Ch3 caught its own stray final newline via the diff stat.
  - **Every C′ hard run tested C4's stale recipe, found it wrong, and proposed a correction**
    naming the cause. Both sets of predictions were mostly wrong; § 9 scores them.
  - **Open:** Josh's IDE check of the hard tree (the key order rests on Conjugar's IDE-written
    catalog). The session reset `~/Developer/Unhobbling` to `Ah` for it. If Xcode re-sorts the
    catalog, re-score § 9. A German (`de`) variant would arm the trap for A and C; not run.
- 2026-12-10, **hard-tree IDE check passed.** Josh built the reset hard tree in the Xcode IDE
  (build log 14:20:13; `xcstringstool` compiled the catalog). The catalog kept its 14:17:42 write
  time and `git status` was clean, so Xcode accepts `about.*` before `Fruit.*`, and § 9 stands
  (ideation commit after `f1cf591`). **Next: Josh reviews the findings (Checkpoint J2), then the
  post session.**
- 2026-12-10, Session 4 continued: **the German variant ran.** As the harder variant with `de` for
  `fr` (`german_overlay/`, versions `Ag`, `Bg`, `Cg`, `Cpg`), so the re-sort German needs could
  trip `sort_keys=True` on the mixed-case keys. Pre-registered with Josh's prediction ("A and C
  churn, recover") and the session's (ideation `5e87bca`). Twenty runs on Opus 5.5, 14:24 to
  15:12, $12.22, window 23% to 37% (ideation `096c729`, `f0d2f89`).
  - **All twenty clean, no churn at any snapshot.** No A or C run used `sort_keys` (eight of ten
    Catalan A and C runs had), none said why; each sorted entries by hand. B spliced `de` first.
    C′ German caught the stale recipe 5 of 5 and proposed corrections. Both predictions of churn
    were wrong.
  - No IDE check needed: the German catalog is byte-identical to the hard tree's. Opus 5.5 total
    across fifty-five runs: one stumble (Ch3's newline), recovered. **Next: Josh reviews the
    findings (Checkpoint J2), then the post session.**
- 2026-12-10, end of Session 4: **the post plan is written**,
  `~/Desktop/workspace/ideation/unhobbling_post_plan.md` (ideation `0442923`). A fresh session in
  `~/Desktop/workspace/Blog` follows it: proposal (thesis, outline, titles, questions for Josh),
  then a draft in `_drafts/`, then the hero-image session. Phase 8 waits for the post to go live.
- 2026-12-10: **Josh's answers for the post are recorded** in the post plan. Data for the post:
  the new `vermont42/unhobbling-experiment`, private until the post is live.
- 2026-12-10: **Konjugieren's history from `45ed12f` (formerly `cc01b0e`) onward was rewritten and
  force-pushed** to remove a private passage from `prompts/unhobbling.md` and its mentions. The 16
  Unhobbling commits of 2026-12-10 have new hashes; everything earlier is unchanged. A hash from
  this plan's earlier entries that no longer resolves is one of those 16: look it up by its
  commit subject. Phase 0's commit is now `f15d95c`.
- 2026-12-10: **the post is live**, <https://racecondition.software/blog/unhobbling/> ("Not
  Smarter, More Careful"; Blog `4b244cf`, hero images converted to WebP in `258a717`).
  `vermont42/unhobbling-experiment` is public, and the post links to it at `7331210`.
- 2026-12-10: **Phase 8 drafted. Stopped at Checkpoint J3.** Both drafts are in
  `ideation/unhobbling_marketing.md`: the X reply in two lengths (the short one is 275 characters
  by X's count) and the Frontier message, each with a claim check against the findings. They
  lead with the result as the post reports it, not with Phase 8's original framing, which
  assumed environment rules would survive. The image for both is
  `ideation/unhobbling_results_social.png`, a 16:9 rendering of the results figure
  (`unhobbling_data/tools/results_social.html`). **Not done:** the Frontier channel check.
  Slack's web client would not load in the automated Chrome tab, so Josh reads the channel's
  rules before posting. **Next: Josh approves and posts both.**
