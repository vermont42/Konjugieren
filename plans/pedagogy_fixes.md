# Plan: Fix What the Pedagogy Review Found

**For:** a series of fresh Claude Code sessions, one phase per session as a rule. **Kind of work:**
quiz logic, the practice record, analytics, staged privacy text, tests, and prose. **Written:**
2026-11-27, in answer to [`prompts/pedagogy_review.md`](../prompts/pedagogy_review.md). Josh answered
its fifteen decisions the same day, and each answer is recorded under its decision.

This file is both the review and the plan. There is no separate review document, so the findings
are here in full: each has a label, its file and line, its evidence, how it was verified, and a
suggested fix. The phases at the end cite findings by label.

**Subject:** the code that [`plans/pedagogy_implementation.md`](pedagogy_implementation.md) built
from [`docs/pedagogy_research.md`](../docs/pedagogy_research.md), in 24 phases and a Closing, from
`e385749` through `4d22060`. **Reviewed at:** `8f0c3db`, so the review covers the code as it
stands on `main`, including what [`verb_browse_fixes.md`](verb_browse_fixes.md) changed afterward.
Nothing was fixed in the review itself. The fourteen phases since fixed every finding but one
ruled (P4), one partly (S1, its submit paths left), and one step of another (P8's closed enum), and
the Closing (2026-11-29) found each one carrying its line. **Line numbers are those of `8f0c3db`
and will drift as phases land, so find code by the type and function each finding names.**

## Status

**Finished 2026-11-29.** Every phase and the Closing are done; what stays open is in
[`docs/roadmap.md`](../docs/roadmap.md) § Left by the pedagogy fix plan.

Each session that finishes a phase fills in its row, then writes a **How it differed** note under
that phase's heading. **Every phase waits for Josh before git.** A finished phase is "Awaiting
Josh", with the Commit cell empty, until he has tried the change and said to commit.

| Phase | Status | Date | Commit | Findings | Decisions, all answered 2026-11-27 |
|---:|---|---|---|---|---|
| 1 | Done | 2026-11-28 | `a46579b` | L4 (but its ending rules), L20, L21, S4 | None |
| 2 | Done | 2026-11-28 | `a46579b`, `8efe47a` (the doublets) | L8, L4 (the ending rules) | D4, D8. The Duden list ([`pedagogy_phase2_doublet_audit.md`](pedagogy_phase2_doublet_audit.md)) and the three lines were settled by the session at Josh's request |
| 3 | Done | 2026-11-28 | `852649d` | L2, L3, L5, C6 | D2, D3, D5 |
| 4 | Done | 2026-11-28 | `b9cf1ee` | L6, L7, L19, P9, G4 (the schedule's comment, Mastery's intro, and the Speed Round's) | D6, D7 |
| 5 | Done | 2026-11-28 | `f7179a4`, `5e91b6b` (the impersonal marks) | L1 | D1. Josh ruled on the list the same day ([`pedagogy_phase5_impersonal_audit.md`](pedagogy_phase5_impersonal_audit.md)) |
| 6 | Done | 2026-11-28 | `27e4343` | L9, L10, L11, L16, T1, S5 (what a level asks) | D9, D10 |
| 7 | Done | 2026-11-29 | `05b24be` | L12, L13, L14, C7, T2, G4 (the challenge's comment) | D10, D11, D12 |
| 8 | Done | 2026-11-29 | `ef881d8` | L15, L17, C1, C2, C3 | D13 |
| 9 | Done | 2026-11-29 | `89d9ebe` | P1, P2, P3, P4, P8 (its first step), P10 | D14, extended by Josh on 2026-11-29 to a later round's quit and abandonment |
| 10 | Done | 2026-11-29 | `0e9396c` | P5, P6, P7, G1 (already done by Phases 6 and 7), G2, G3; and `viewCollection`'s one-verb groups, which the audit raised | None; Josh reads the staged text, and left `viewCollection` to the session (2026-11-29) |
| 11 | Done | 2026-11-29 | `b30236f` | C4, C5, C8, C9, L18; and the custom quiz's launch crash, which the device check found | D15 |
| 12 | Done | 2026-11-29 | `e09cc9c` | S1 (the scope, the draw, the prompt, and the files; not one submit path), S3, S6, S8 (but its guard, which Phase 14 adds) | None |
| 13 | Done | 2026-11-29 | `6c0ff81` | S2, S7, S5 (the rest), and the rest of C7's stale row | None |
| 14 | Done | 2026-11-29 | `7a3a30e` | T3, T4, T5, T6, T7, T8, T9, G5, and S8's guard | None |
| Closing | Done | 2026-11-29 | `2f9c909` | The audit; P8's third step, adapted; G4's last line | None |

## Verdict

The work is sound in its construction. The tree is green: the run of `xcodebuild -testLanguage en` reports 1,062 tests in 107 suites
passed, two of them the environment-gated harnesses, which skip. SwiftLint reports 0 violations, and `check_docs.py` reports 0 problems. The phase notes are honest about what was
decided in a session rather than by Josh, which is what made most of the findings below findable.
No finding is a crash or a loss of data that a learner would meet.

What the review found is mostly of one kind. **Each feature was built to its phase, and several
later phases changed what an earlier one meant without revisiting it.** The second attempt was
built for a typing slip and then given to grammatical errors. The box of the ladder was built to
schedule reviews and then read as mastery, achievements, and the Speed Round's entry. The re-ask
was built before My Mistakes existed. Seven things deserve attention before the 2027 release, in
this order:

1. **The quiz asks for conjugations German does not have** ([L1](#l1)). Half of all Beginner
   rounds ask the Imperativ of a modal verb and expect "könn" or "müss".
2. **My Mistakes is emptied by the quiz's own re-ask** ([L2](#l2)). A missed question returns
   three questions later with its answer just shown, and a right answer there takes the miss off
   the list.
3. **A real error, once repaired, counts as known** ([L3](#l3), [L4](#l4)). "gehte", then "ging"
   after being told gehen is strong, moves the item up the ladder. "sung" for sang is called a
   typing slip.
4. **Mastery can be reached without producing the conjugation** ([L5](#l5), [L6](#l6)): by
   answering "wir fahren" for fährt, or by tapping Reveal on the review card twice.
5. **Opening a verb's page erases its mastery** ([L7](#l7)), from any screen, the correction's
   own link included.
6. **A signal names the verb asked** ([P1](#p1)) for a quiz over any of the 18 ablaut groups that
   hold one verb, and the browse fix for a correction's link left a second path open
   ([P2](#p2)).
7. **Several tests pass because of their seed** ([T1](#t1), [T3](#t3)): two assert a guarantee
   the code no longer makes, and five would pass more than half the time with their guarantee
   deleted.

The rest is edge cases, staged prose that the code has made untrue, duplication, and two files
that have grown past what one reader can hold.

## Method

I read `Quiz.swift`, `QuizView.swift`, the practice record (`PracticeRecord`, `ReviewSchedule`,
`PracticeStore`, `PracticeItemMapping`), the draw (`QuizDraw`, `QuizLevel`, `QuizDueItems`,
`QuizRecordSession`), and Verb Essentials' part of `Quiz` myself. Six Opus subagents each reviewed
one area independently, with no view of my conclusions: grading and feedback; levels, the draw,
and scope; the practice record and what reads it; the new exercises; analytics, privacy, and the
docs; and the tests. I then ran or re-read the code behind every finding of theirs that I ranked
above "small". Each finding carries one of these labels:

| Label | Meaning |
|---|---|
| **Run** | Confirmed by running code: a temporary probe suite of 19 tests (since deleted), or a reviewer's Python over the bundled JSON and `Verbs.xml`. |
| **Read** | I traced it in the code myself. |
| **Reviewer** | A subagent reported it with file and line; I did not re-trace it. |
| **Suspected** | Plausible from the code, with the unchecked step named. |

What ran: the full suite as a baseline, and the probe suite, which drew 4,000 default rounds,
graded 40 wrong answers, drove quizzes through misses, re-asks, repairs, and a quit challenge,
moved items through the record with injected dates, and printed what each signal carried.

**Not covered:** the app was not launched. Every finding here comes from code and probes, so
layout, VoiceOver by ear, a real device, a real day passing, and the Tutor's surfaces (which this
Intel host cannot render) were not examined. The 736 sentences and 40 choice items were checked
mechanically, not read for idiom. `GameCenterReal`'s threading was read only at its call sites.

## What Holds Up

So that a later session knows what was examined and found sound:

- **Grading.** Pronoun stripping cannot cut into a verb or accept another person. Digraph
  expansion runs from umlaut to digraph only, so "baü" stays wrong. The second attempt shows only
  its one line: the marked difference and the right answer appear with the correction alone. A
  question gets one second attempt at most, and no question can score above 10.
- **The ladder.** A right answer climbs only when due. A wrong one restarts. A right re-ask leaves
  the item in the first box. No item can climb twice in a day, and none can be stranded: an item
  the level will not ask still reaches Review.
- **The re-ask's bookkeeping.** Nothing is skipped or asked a third time, and `questionReached`
  still excludes re-asks, so the Closing's privacy fix holds.
- **The floors of the mix.** "At least two core verbs" and "at least one prefixed verb" never
  failed in 20,000 simulated rounds a level.
- **Ranking.** What posts is the first ten questions of a default quiz's first round, to the
  level fixed at the start. The leaderboard and achievement IDs match
  `GameCenterResources.gamekit` and `docs/game_center_setup.md`.
- **The streak**, traced through consecutive days, a missed day with one and with two sessions,
  two missed days, and a clock set back.
- **Analytics.** No signal sends typed text, an answer, a score, a count of right or wrong
  answers, or a search query. Every signal, key, and value is staged somewhere, apart from the
  findings under Privacy.
- **Determinism inside a process.** No `Set` or `Dictionary` order reaches a seeded draw.
  `SeededRNG` is SplitMix64 with the standard constants, and its first outputs for seed 0 match
  the reference values.
- **Content.** 736 sentences with the distribution the plan claims, every verb in the corpus, no
  duplicates, and every blank checked against the conjugator by `GapSentenceTests`. The 40 choice
  items are consistent, and the right sentence's place is random.

## Findings

Severity is my judgment: **High** is wrong behavior a learner would meet or a promise broken,
**Medium** is wrong in an edge case or a real hazard for maintenance, and **Low** is tidying.

## What the Learner Is Taught

These are the places where a built feature undercuts the aim its suggestion stated.

<a id="l1"></a>
### L1. The quiz asks for conjugations German does not have (Run, High)

The app has no notion of a defective verb. `Conjugator` builds an Imperativ for every verb and
every person of every verb, and no pool entry excludes any (`QuizLevel.pool`,
`QuizLevel.swift:52-100`, where the Imperativ entries take `verbs: .all`). Phase 6 then made the
worst case common: `QuizDraw.mixedQuestions` (`QuizDraw.swift:210-278`) guarantees two questions
on sein, haben, werden, or a modal, six of those nine verbs are modals, and at Beginner two of the
pool's five weights are the Imperativ.

The probe drew 1,000 default rounds a level:

| Level | Rounds asking a modal's Imperativ | Rounds asking an impersonal verb in a person it lacks |
|---|---:|---:|
| Beginner | 509 | 62 |
| Elementary | 93 | 57 |
| Intermediate | 84 | 27 |
| Advanced | 95 | 25 |

The expected answers are "könn" (or "könne"), "müss", "dürf", "soll", "woll", and "mög". The
impersonal column counted only gelingen (rank 84, so in the Beginner band), geschehen, regnen,
schneien, passieren, misslingen, and glücken: the quiz asks "ich gelinge" and "geling!".
The daily challenge inherits it. The probe's draw for 2026-11-15 opens the Beginner challenge
with sollen's ihr Imperativ, which is also what the quiz widget shows that day, and gives
Intermediate können's wir Imperativ.

The research report criticized Conjuguer for exactly this ("it can ask for the imperative of
faillir and for persons of falloir that do not exist"), and `docs/feature_architecture.md:1164`
uses "the Imperativ of the modal verbs" as its example of a practice set.

**Fix.** Give the corpus a way to say which cells a reading lacks, and have the draw refuse them
everywhere a question is drawn (`QuizDraw.questions`, `recordQuestions`, the Speed Round's draw,
and so the challenge and the widget). A `QuizVerbs` case is the smallest change for the modals.
A marker on the reading in `Verbs.xml` is the durable one, since the list of impersonal verbs is a
fact about each verb. See [D1](#d1).

**Fixed on `main`, 2026-11-28, Phase 5,** as suggested: `lk` on the reading, `Reading.has(_:)`, and
every draw refusing a lacked cell. The modals are marked, and 68 impersonal readings, as Josh ruled
on [`pedagogy_phase5_impersonal_audit.md`](pedagogy_phase5_impersonal_audit.md). schneien,
misslingen, and glücken are not in the corpus, so the impersonal column above counts three verbs
the quiz could never ask.

<a id="l2"></a>
### L2. A right re-ask takes the miss out of My Mistakes (Run, High)

`PracticeRecord.recordAnswer` (`Shared/PracticeRecord.swift:130-136`) sets
`entry.lastAnswerWasRight = isCorrect` on every answer, and `missedItems()` (`:179-191`) keeps
only entries where it is false. `Quiz.holdCorrection` (`Quiz.swift:428-442`) inserts a re-ask of
every missed question, `reaskGap` questions later, and `submitAnswer` records the re-ask's answer
like any other (`:298-300`).

The probe missed the first question of a Beginner quiz. `missedItems()` held its item. It
answered the next three right, then the re-ask at index 4, and `missedItems()` was empty, with
the item in box 0. So a learner who finishes her rounds finds My Mistakes almost always empty:
only a miss whose re-ask is also missed, a quit before the re-ask, or a challenge question stays.
The worst case is the round's last question, whose re-ask is the very next thing asked (index 9
missed, index 10 its re-ask), one tap after the correction showed the answer.

Josh's rule of 2026-11-13 is "an item leaves the list once answered right". Phase 12 took that
literally and never tried it with a re-ask: its device check found two misses waiting only
because that quiz was quit, and `aMistakeLeavesOnceAnsweredRight` involves no re-ask.

**Fix.** Tell `recordAnswer` what kind of answer it is. A right re-ask, and a right second
attempt ([L3](#l3)), leave `lastAnswerWasRight` alone. See [D2](#d2).

**Fixed on `main` (2026-11-28, Phase 3)**, as suggested: `PracticeRecord.Answer`, read from
`QuizItem.practiceAnswer`. A right re-ask moves neither the box nor the list, even when the quiz
has crossed midnight and the item is due.

<a id="l3"></a>
### L3. A diagnosed error, once repaired, counts as right in the record (Run, High)

`Quiz.submitAnswer` gives a second attempt to a slip or to any diagnosed error
(`Quiz.swift:285-296`), and the final answer goes to `recordPractice(of:isCorrect:)` with no
word of how it was reached (`:298-300`, `:444-454`). The comment there gives Phase 11's reason:
"A slip's right second attempt counts as right, since one letter was all that stood between the
learner and the conjugation." Phase 14 then routed every diagnosis through the same second
attempt, and the comment is no longer the whole truth.

The probe typed "gehte" for gehen's Präteritum, was told "That is a weak verb's conjugation, and
gehen is strong. Try once more.", and typed "ging". The item went to box 1 with
`lastAnswerWasRight == true`, and nothing reached My Mistakes or `QuizErrorHistory`. With the item
due in box 1, the same exchange would have made it mastered. "hat gegangen", then "ist gegangen"
after "the auxiliary is sein, not haben", takes the same path, and that line states the answer.

**Fix.** Record a repaired diagnosis as something other than right. See [D3](#d3). Correct the
comment on `recordPractice` either way.

**Fixed on `main` (2026-11-28, Phase 3)**, as [D3](#d3) (a): `.repairedDiagnosis` starts the item
over and puts it on My Mistakes, with the half points kept. `QuizErrorHistory` still records only
a wrong final answer.

<a id="l4"></a>
### L4. The slip rule calls grammatical errors typing slips (Run, High)

`QuizItem.isSlip` (`AnswerSlip.swift:37-49`) calls an answer a slip when it is one edit from an
accepted spelling and is not itself another cell of the verb. Four kinds of real error get
through, each of which earns "Almost! Try once more." and, repaired, half points and a right
answer in the record.

- **The stem vowel is one letter.** For a strong verb the vowel is the lesson, and a wrong one is
  a single substitution. The probe: "sung" for sang, "gesangen" for gesungen, "gehelfen" for
  geholfen, "gefinden" for gefunden, "trunk" for trank, "sproch" for sprach, "nohm" for nahm,
  "geschreiben" for geschrieben, "gebleiben" for geblieben, and "kame" for käme are all slips.
- **The cell check does not know the spellings grading accepts.** `Verb.conjugations(matching:)`
  (`ConjugationMatch.swift:25-55`) compares with the conjugator's own cells only, without
  digraphs or `StandardVariants`. So "fährt" for du fährst is named ("That is the conjugation for
  er."), while the same error typed "faehrt" is a slip. Likewise "laeuft" for läufst, "stünden"
  for ich stände (the wir conjugation under an accepted variant), and "kämt" for du kämest. A
  learner who writes digraphs, which Phase 1 invited, never has a person error caught.
- **Ending rules.** "arbeitst" for arbeitest and "reisst" for reist are slips. Both are rules of
  the conjugation (`Conjugator.needsEpentheticE`, the s-stem's du), not of typing.
- **The four-letter minimum is measured on the digraph spelling.** `AnswerSlip.isSlip`
  (`AnswerSlip.swift:15-20`) counts the target's letters, and the targets include digraph
  expansions. "neh" for näh is a slip, because "naeh" has four letters. That is the vowel error
  the minimum exists to exclude.

**Fix.** Three changes, the first two with no decision to make.

1. One function gives a cell's lenient spellings (every region, both clauses, variants,
   digraphs), and `makeQuizItem`, the cell check, and `AnswerDiagnoser` all call it. This also
   removes [S4](#s4)'s third copy of the region-by-clause loop.
2. An edit that falls inside the letters the conjugator marks as irregular is not a slip. The
   conjugator already writes sAng and gesUngen, with the changed letters in capitals, so the slip
   check can ask it rather than guess. A wrong letter elsewhere ("sanf") stays a slip. Count the
   minimum on the conjugation's own spelling.
3. The ending rules need a ruling. See [D4](#d4).

**Fixed on `main` (2026-11-28, Phase 1), except the ending rules, which are Phase 2's.** As
suggested, with one widening: the capital rule also covers the missing-umlaut path, so kame is no
slip, and an insertion counts as inside the capitals only when it falls between two of them. weis
for wEIẞ is now no slip either, since the conjugator marks the ß.

**The ending rules fixed on `main` (2026-11-28, Phase 2)**, as [D4](#d4) (b): arbeitst and its
kin get `AnswerDiagnosis.epentheticE`, and reisst gets `.sibilantSecondSingular`. `QuizItem.isSlip` now refuses any answer a diagnosis names.

<a id="l5"></a>
### L5. An answer credits a key conjugation it never showed (Run, Medium)

`PracticeItem.Stem.init?(_ table:)` (`PracticeItemMapping.swift:65-76`) maps every cell of the
Präsens Indikativ, the Imperativ, the Präsens Konjunktiv I, and the Präsenspartizip to the
Präsens key conjugation, and every Perfekt and Plusquamperfekt cell, with the bare participle, to
the Perfekt one. Phase 11's note names the cost on the miss side only ("a slip in wir fahren
counts against fährt").

The probe answered "wir fahren" on day 0 and the ihr Imperativ "fahrt" on day 3. fährt was then
mastered, in box 2, and among the Speed Round's items. The learner never wrote the ä. At
Beginner only two of the six Präsens persons, and none of the three Imperativ persons asked, show
fahren's vowel. The same holds for the participle: "geblieben" right twice masters "ist
geblieben", though that question never asks for the auxiliary. The Präsenspartizip shows as
little of a strong verb as the Futur does, which the code already makes a pattern for that
reason.

**Fix.** See [D5](#d5). The option I would choose: a cell that does not show what the key
conjugation shows can demote the item but not promote it.

**Fixed on `main` (2026-11-28, Phase 3)**, as [D5](#d5) (a), through a new `PracticeExercise`
beside `PracticeItem.exercised`, which still returns the item alone. A Präsens cell raises when
its finite verb has the conjugator's capitals, or when the key conjugation has none; a Perfekt
cell raises when its table is compound.

<a id="l6"></a>
### L6. Revealing the review card twice masters a verb never typed (Run, Medium)

`ReviewCardHost.reveal()` (`ReviewCardHost.swift:81-91`) calls `practice.recordReview`, which
moves every due item of the card up a box (`PracticeRecord.swift:154-156`,
`ReviewSchedule.reviewed`). There is no step at which the learner says whether he knew them.

The probe looked bleiben up on day 1, revealed its card on day 2, and revealed it again on day 5.
`Mastery.isFullyMastered` was true, the Speed Round had three more items, and the Ten Strong
achievement stood at 1 of 10. Fifty Strong can therefore be earned by opening fifty verb pages
and tapping Reveal a hundred times, typing nothing. Phase 17 decided that recognizing fuhr "is
not evidence of producing it" and moves nothing. A reveal is weaker evidence than that. The
card's rule comes from browse Phase 15, before the box meant anything but a due date.

**Fix.** See [D6](#d6).

**Fixed on `main` (2026-11-28, Phase 4)**, as [D6](#d6) (a): `ReviewSchedule.revealed` replaces
`reviewed` for the card, raising box 0 to 1 and rescheduling any higher box at its own interval. A
reveal no longer reports achievements, since it cannot reach the third box.

<a id="l7"></a>
### L7. Opening a verb's page erases what the quiz recorded about it (Run, Medium)

`VerbVisitTracker.begin()` (`VerbVisitTracker.swift:87-100`) calls `practice.recordLookup` for
every visit that is not a return to the same page, and `PracticeStore.recordLookup`
(`PracticeStore.swift:63-70`) sends all of the verb's key conjugations back to the first box
unless the source is the review card. The probe put gehen's Präteritum in box 3 and opened the
page from a correction, the widget, and search: box 0 each time.

Josh set "a later lookup sends a verb back to the first box" on 2026-11-13 and kept it for the
widget on 2026-11-25. Both rulings predate, or did not weigh, what now reads the box. The
consequences as built:

- A mastered verb opened from My Verbs to read its etymology loses its mastery, leaves the Speed
  Round (which can lock again below five items), and needs two right answers a stem over four or
  more days to return.
- A miss of fuhr already resets that stem. Tapping the correction's own link to the verb then
  resets fährt and ist gefahren as well.
- Test Me can never promote. Opening the page puts the items in box 0, due tomorrow, so the three
  right answers find nothing due and change nothing.
- Phase 20 knew the mechanism and removed the Mastery page's links because of it. The other ways
  in were not reconsidered.

**Fix.** See [D7](#d7).

**Fixed on `main` (2026-11-28, Phase 4)**, as [D7](#d7) (b): `LookupRoute.isSearch` names the
routes in one exhaustive switch, and only `lookup`, `search`, and `searchGuess` reschedule. The
Mastery page's verbs link again, with a new `mastery` source.

<a id="l8"></a>
### L8. Some diagnoses are untrue, and one hides the commonest modal error (Run, Medium)

Phase 14's rule was "a wrong diagnosis is worse than none". `AnswerDiagnoser.weakConjugation()`
(`AnswerDiagnosis.swift:286-307`) conjugates the asked cell as if the reading were weak and, on a
match, says so. It is checked before `otherCell()`.

- **könnte for konnte** gets "That is a weak verb's conjugation, and können is mixed: its stem
  changes too." It is the Präteritum Konjunktiv II, the confusion the research report itself
  uses as its example, and the line never says so. The same for müsste and dürfte.
- **solle for ich soll** gets the same line. solle is the Konjunktiv I, and sollen's stem does
  not change.
- **gehaut and gebackt** get "its stem changes too". hauen's and backen's stems never change:
  only the participle's ending differs.
- **webte, saugte, glimmte** get "…and weben is strong." The corpus has these three as strong
  only. Duden, as I recall it, gives webte as the ordinary Präteritum with wob elevated, and
  saugte and glimmte as standard beside sog and glomm. If so, the quiz marks the commoner
  conjugation wrong and then explains why. **The Duden entries are from memory and were not
  checked**, which is why Phase 1's audit left these verbs open.
- **A smaller point.** `otherCell()` names the first matching conjugationgroup in page order, not
  the nearest one. "fahre" for er führe is called the Präsens Indikativ of ich, where the
  Konjunktiv I of er is the nearer error.

**Fix.** Skip `weakConjugation()` when the weak cell is itself a real cell of the reading, so
that `otherCell()` names it, which is certain. Say "its stem changes too" only where the asked
cell's stem changes. Prefer a group whose persons include the asked one. The doublets and the
ending-only line need rulings: see [D8](#d8).

**Fixed on `main` (2026-11-28, Phase 2).** The doublets were ruled from
[`pedagogy_phase2_doublet_audit.md`](pedagogy_phase2_doublet_audit.md), whose recommendations
Josh let stand, so webte, saugte, and glimmte are now accepted. As suggested, with one
consequence the finding did not name: fahrt for er fährt, also ihr's Präsens, is now "That is the
conjugation for ihr." rather than the weak-verb line. kennte for kannte is named the Konjunktiv II
too. hauen and backen get the new `participleEndsInEn` line.

<a id="l9"></a>
### L9. A round can ask the same question twice (Run, Medium)

Nothing in `QuizDraw.questions` (the unmixed path, `QuizDraw.swift:74-77`) or `mixedQuestions`
(`:266-277`) keeps a round's questions distinct, and `Quiz.continueSession` (`Quiz.swift:229`)
excludes only record items, sentences, and choices. The probe counted rounds of ten that repeat
a verb, cell, and reading:

| Scope | Rounds with a repeat |
|---|---:|
| Default quiz, Beginner | 18 of 300 |
| Default quiz, Elementary | 8 of 300 |
| The modals collection, at Beginner | 65 of 100 |
| A one-verb ablaut group (bitten), at Beginner | 50 of 50 |

A repeat follows its first asking closely, so it tests short-term memory, and the re-ask can add
a third. `DailyChallenge.draw(for:)` retries until no verb repeats, so Phase 24 treated a repeat
as a defect where it noticed one.

**Fix.** Draw without replacement over verb, cell, and reading within a round, and across a
session's rounds while unasked questions remain. What a scope with fewer than ten distinct
questions should do is [D9](#d9).

**Fixed on `main` 2026-11-28 (Phase 6)** as suggested, with D9 (a): `QuizDraw.questions` draws without replacement over `QuizQuestionKey`, Ten More passes the session's questions as `excluding`, and `canContinue` asks `QuizScope.asksAnything(level:excluding:)`. The daily session's draw also avoids its own due questions.

<a id="l10"></a>
### L10. A custom quiz that chooses only verbs still lifts the level's restrictions (Run, Medium)

`Quiz.generateQuestions` passes `relaxesRestrictions: scope.custom != nil` (`Quiz.swift:667`),
and `QuizDraw.questions` then asks a restricted kind of every verb when none of the scope's
verbs qualifies (`QuizDraw.swift:60-63`). The doc comment and Phase 9's note both describe the
relaxation as being for a conjugationgroup the learner chose.

With a custom quiz of singen's ablaut group alone, at Elementary, the probe's 20 rounds asked 32
Präteritum Indikativ questions of 200. Elementary keeps the Präteritum to sein, haben, and the
modals. The same group started as a collection asked none. By the same path a weak-only list at
Advanced is asked machte as a Konjunktiv II, which Josh ruled out on 2026-11-13. Practice sets
inherit it. `aVerbSetAloneAsksTheLevelsTables` runs only at Beginner, which restricts nothing.

**Fix.** Relax only where the learner chose the conjugationgroup:
`scope.custom?.tables.isEmpty == false`. Better, mark the relaxation on the `QuizPoolEntry` that
`CustomQuiz.pool` builds from a chosen table, so the draw takes no flag.

**Fixed on `main` 2026-11-28 (Phase 6)** by the better of the two fixes: `CustomQuiz.pool` marks each chosen table's kind (`QuizPoolEntry.isChosen`), and the draw relaxes only a chosen kind, so `relaxesRestrictions` is gone. `asksAnything` relaxes by the same rule.

<a id="l11"></a>
### L11. The mix is guaranteed for the questions drawn, not for the round (Run, Medium)

`generateQuestions` draws `scope.questionCount - due.count - (choice == nil ? 0 : 1)` mixed
questions (`Quiz.swift:660-670`), and `mixedQuestions` makes `count / 2` of them strong
(`QuizDraw.swift:259`). From Elementary up every default round has a choice question, so the
draw is nine and the guarantee is four. The probe's 200 rounds a level:

| Level | 4 strong | 5 strong | 6 strong |
|---|---:|---:|---:|
| Beginner | 0 | 200 | 0 |
| Elementary | 47 | 153 | 0 |
| Intermediate | 74 | 126 | 0 |
| Advanced | 57 | 141 | 2 |

Phase 11's note covers what due items do to the mix. Nothing covers the choice question, and
`docs/pedagogy_research.md:756-759` still says, without qualification, that half of each quiz's
questions ask a strong or mixed reading and that exactly one to three ask a rare prefixed verb.
Two tests assert the five ([T1](#t1)).

**Fix.** See [D10](#d10), then correct the report's paragraph to say what holds.

**Fixed on `main` 2026-11-28 (Phase 6)**, with D10 (a), by counting the joined questions before the slots get their roles rather than letting them take slots afterward: see Phase 6's note. `QuizDraw.defaultRound` composes the round, and the report's paragraph now says what holds.

<a id="l12"></a>
### L12. A quit challenge can be taken again with its answers seen (Run, Medium)

`PracticeStore.recordChallenge` is called only from `finishQuiz` (`Quiz.swift:1180-1182`), so
`Quiz.quit()` leaves no trace of a challenge, and the hub's row offers it again
(`QuizView.challengeRow`, `:1080-1105`). The draw depends on the key alone. The probe answered
four of five questions wrongly, each correction showing its answer, and quit. No result was kept,
and the second start asked the same four questions in the same order. The shared text then
reports 50 of 50.

Josh's rule is that a challenge is taken once (2026-11-15). Phase 24's note lists "a quit
challenge keeps nothing and can be started again" under "decided in the session, not asked", and
`aQuitChallengeKeepsNothing` pins it.

A related point, by design: the quiz widget shows the challenge's first question, with its
answer among three, before the challenge asks it typed. Josh kept it on 2026-11-27: the widget is
the challenge's invitation, and choosing among three is not typing.

**Fix.** See [D11](#d11).

**Fixed on `main` (2026-11-29, Phase 7).** Every answer keeps the challenge's result, with the
questions not yet answered counted wrong, and `Quiz.start` starts no challenge already taken. A
challenge quit before any answer is not taken.

<a id="l13"></a>
### L13. "The same on every device" holds within one build and one corpus (Read, Medium)

`DailyChallenge.draw(for:)` (`DailyChallenge.swift:144-156`) seeds `SeededRNG` from the day and
the level and then runs the default draw. Two things besides the seed decide the questions: the
corpus, since any verb import re-ranks the bands, and the standard library's `Int.random`,
`randomElement`, and `shuffled`, whose use of a generator Swift does not promise to keep.
`VerbDraw.swift:64-65` already avoids the library's sampling for this reason, so the two daily
draws follow different policies.

Phase 24's note says all of this. The report does not: its paragraph says "the same on every
device on the same date" and "a link that opens the same challenge"
(`docs/pedagogy_research.md:1041-1046`). After the release, two friends on different versions
will open one link, be asked different questions, and compare scores over them. Nothing in the
link says which corpus it came from.

**Fix.** See [D11](#d11). Whatever he chooses, write a bounded-integer pick, a shuffle, and an
element pick over `SeededRNG.next()` and use them on the challenge's path, so that a toolchain
cannot move the draw.

**Fixed on `main` (2026-11-29, Phase 7).** `Shared/SeededRNG.swift` holds the generator and
`Int.stableRandom`, `stableRandomElement`, and `stableShuffled`, which all of `QuizDraw`'s core
draw now uses. The link carries `DailyChallenge.contentVersion(for:)`, a hash of what the draw
reads, and a link from another version says so before Start. The report says "within one version".

<a id="l14"></a>
### L14. The choice question: a coin flip in the ranked score, and English that answers it (Read, Low)

- **The score.** A choice question counts toward `firstRoundScore` (`Quiz.swift:90-92`), the
  leaderboard, and the level's best. It is one of two, from a bank of 12 at Elementary, and
  nothing remembers across sessions which items were asked, so a returning learner soon knows
  them. That is 10 of a ranked round's 100 points. Phase 19 decided "a ranked round still scores
  out of 100". See [D10](#d10).
- **The English** (Reviewer). `ChoiceQuestionView` shows the sentence's English before the
  choice (`ChoiceQuestionView.swift:27-33`). For several items it gives the answer: "Have you
  read the book yet?" points at the Perfekt, "Could you help me, please?" at könntest, and the
  Konjunktiv I items' English is backshifted where the Indikativ items' is not. One distractor,
  "Last du das Buch schon?", differs in meaning, not register. See [D12](#d12).
- **What was checked and is fine.** The probe looked for a choice card showing the answer to a
  question typed later in its round. Of 900 rounds, 50 asked the choice's verb again, and none
  asked either of its two cells.

**Fixed on `main` (2026-11-29, Phase 7), the English.** It shows below the reason once a sentence
is chosen. `lesen.perfekt.1` now asks "Hast du das Buch am Wochenende gelesen?" over "Last du das
Buch am Wochenende?", "Did you read the book over the weekend?", the same question in another
register. The points stay ([D10](#d10)).

<a id="l15"></a>
### L15. The Speed Round's clock counts ticks, not time (Read; the scrolling part Suspected, Medium)

`Quiz.startTimer` (`Quiz.swift:1083-1089`) schedules a repeating one-second `Timer`, and
`clockTicked` adds one to `elapsedSeconds` (`:1093-1108`). The round ends when sixty ticks have
arrived.

- **Pausing** (Read). `QuizView` pauses the timer when the scene is inactive or in the background
  and resumes it when active (`QuizView.swift:224-233`). So pulling down Control Center stops the
  clock with the question still in view, and leaving the app to look an answer up costs nothing.
  Each resume also starts a fresh second.
- **Scrolling** (Suspected). `Timer.scheduledTimer` runs in the run loop's default mode, which
  does not fire while a scroll view is being dragged, and the question sits in a `ScrollView`.
  The unchecked step is holding a finger on the card during a round and watching Time Left.

Only the Speed Round's best is at stake, and it stays on the device. But the round is "the one
place where the clock counts".

**Fix.** Keep a deadline as a `Date` and compute the seconds left from the injected clock. Let
the timer only refresh the display, added in the common run-loop modes. What backgrounding should
do is [D13](#d13).

**Fixed on `main` 2026-11-29 (Phase 8)**, as suggested, with D13 (a). The scrolling part was
confirmed first: on the simulator, a 12-second drag on the quiz card advanced the clock 7 seconds
over 14, and it ran true when idle. The clock is now the injected `now` read in stretches, not a
count of ticks; the timer, in the common modes, only refreshes it four times a second.

<a id="l16"></a>
### L16. A ranked round mixes in the learner's own due items (Read, Low)

`QuizScope.isRanked` and `mixesDueItems` are the same test (`Quiz.swift:1476-1500`). A learner
with three items due answers three of her own weak points in place of three balanced draws, in
the round that posts to the level's board and sets her best. The comment at `Quiz.swift:655-656`
says the choice question is always there "so that every ranked round of a level asks the same
mix". See [D10](#d10).

**Fixed on `main` 2026-11-28 (Phase 6)**, with D10 (b): a default quiz's first round asks no due items, and Ten More asks up to three, none the session has exercised.

<a id="l17"></a>
### L17. The reminder counts items its session will not ask (Run, Low)

`DailyReminderPlan.reminders` (`DailyReminder.swift:44-63`) puts
`record.dueItems(at: date).filter(\.isAskable).count` into the reminder's body. The daily session
asks only what the level's pool and band admit (`QuizDraw.dailyQuestions`, through
`dueQuestions(pool:verbs:)`). The probe had a Beginner look up bleiben, fahren, geben, and
nehmen. The next day's reminder read "Your daily session is ready, with 15 conjugations due for
review.", and a Beginner session asks 5 of them.

**Fix.** Give the plan the level and count with the session's own admissibility, capped at the
session's length. A helper that answers "would the level ask this item" needs no generator and
serves [S5](#s5) too.

**Fixed on `main` 2026-11-29 (Phase 8).** `QuizDraw.askedItems(of:level:verbs:)` names the items
`recordQuestions` would ask, through one `RecordItemAsker` that both share, so no fourth copy of the
test was written. The plan takes the level and counts at most ten. The probe's Beginner is now told
5.

<a id="l18"></a>
### L18. Small points in the sentences (Reviewer, Low)

- `bringen.imperativ.1`, "{Bring} mir bitte ein Glas Wasser!", has the English "Please bring me
  a glass of water!", which is the answer but for its capital.
- 359 of the 736 sentences ask er, sie, or es, and 523 ask the Perfekt or the Präsens. That
  follows what short sentences say most easily. It is recorded here so that the next batch can
  lean the other way.

**Fixed on `main` (2026-11-29, Phase 11)**: the English now reads "Please get me a glass of
water!" `noEnglishSentenceHoldsItsAnswer` checks every sentence for an English word that is a
blank's answer, and this was the only one of the 736. The second point is a note for the next
batch and needs no fix.

<a id="l19"></a>
### L19. Dismissing the review card hides its items from today's Review (Read, Low)

`ReviewCardHost.dismiss()` snoozes an unrevealed card's items to tomorrow
(`ReviewCardHost.swift:95-105`, `PracticeRecord.snooze`). The items leave today's Review count
and today's daily session with it. Browse Phase 15 wrote the rule when the card was the items'
only reader. See [D6](#d6).

**Fixed on `main` (2026-11-28, Phase 4)**, as [D6](#d6) (i): `PracticeStore.dismissCard` keeps
the day under `reviewCardDismissal`, `cardOffer` offers nothing that day, and the snooze is gone.

<a id="l20"></a>
### L20. The correction marks an accepted digraph as a wrong letter (Run, Low)

`QuizItem.difference(from:)` (`AnswerDifference.swift:101-122`) aligns the answer with the
conjugation as the conjugator spells it. The probe compared "faehrts" with fährst: the a and the
e are marked along with the swapped letters, and VoiceOver would read the ä among the letters
that differ. The learner is told that a spelling grading accepts was part of her error. The same
for ss in Germany.

**Fix.** Before aligning, rewrite a digraph or ss in the given answer that sits where the target
has ä, ö, ü, or ß.

**Fixed on `main` (2026-11-28, Phase 1)**, in the alignment rather than by rewriting the answer:
a digraph or ss in the answer matches its umlaut or ß at no cost, and ß matches a Swiss ss, so
the correction still shows the letters the learner typed.

<a id="l21"></a>
### L21. The frame's own word, typed into the blank, is wrong (Run, Low)

For a Sie Imperativ the frame supplies "Sie" after the blank
(`AnswerFrame.quizFrame`, `AnswerFrame.swift:145`). A learner who types "gehen Sie" has "gehen
Sie Sie" graded (`answer(filling:)`, `:36-54`): wrong, not a slip, no diagnosis. A finite cell
forgives the same habit, since "ihr kommt an" in the blank is accepted. A trailing "!" copied
from the frame is not stripped either: "komm!" is a slip and "geh!" is wrong outright.

**Fix.** In `answer(filling:)`, drop a blank's last word when it equals the word that follows the
blank. Strip a trailing "!" or "." in `AnswerSpelling.normalized`.

**Fixed on `main` (2026-11-28, Phase 1)**, as suggested, and also a blank's first word when it
equals the word before the blank (Sie um, typed into the blank after Sie).

## Correctness

<a id="c1"></a>
### C1. Each reschedule of the reminder runs as its own unordered task (Suspected, Medium)

`ReminderSchedulerReal.schedule` (`ReminderSchedulerReal.swift:27-51`) starts a `Task` that
fetches the pending requests, removes the reminder's, and adds the new ones, awaiting between
steps. The time picker's setter, the On and Off switch, and scene changes each call it, so two
tasks can interleave: an older plan's `add` can land after a newer plan's removal. On then
quickly Off can leave reminders scheduled while the setting reads Off. The unchecked step is the
order in which the notification center completes the calls, which I did not observe.

**Fix.** The identifiers are deterministic (`identifierPrefix` plus the day key), so remove them
by name without the fetch, or keep one stored task and cancel it before starting the next.

**Fixed on `main` 2026-11-29 (Phase 8)**, by the second way and more: each reschedule waits for the
one before to return, which it cancels between calls. Removing by name alone would not have done,
since an older task's `add` could still land after it. Confirmed with a fake notification center
that holds the first plan's first `add`: the old code, turned On and at once Off, left all 14
reminders scheduled. The real notification center's order was still not observed.

<a id="c2"></a>
### C2. The store keeps the calendar of the moment it was made (Read; the effect Suspected, Low)

`PracticeStore.init(getterSetter:calendar: = .current)` (`PracticeStore.swift:37-39`) stores a
snapshot, and `Current.practice` lives for the process. `DailyReminderPlan`
(`DailyReminder.swift:44`) and the scheduler (`ReminderSchedulerReal.swift:34`) read
`Calendar.current` afresh. After a change of time zone with the app suspended, the streak's days
and the reminder's days can disagree until the next launch.

**Fix.** Store `Calendar.autoupdatingCurrent`, and pass the store's calendar to the plan and the
scheduler.

**Fixed on `main` 2026-11-29 (Phase 8)**, as suggested. `PracticeStore.calendar` is no longer
private, `DailyReminderPlan.reminders` takes the calendar without a default, and
`ReminderScheduler.schedule(_:calendar:)` sets the trigger's components in it. The effect of a time
zone changed while suspended was not reproduced; the fix holds by construction.

<a id="c3"></a>
### C3. A daily session that crosses midnight counts for the day it ends (Read, Low)

`finishQuiz` records the session at `now()` (`Quiz.swift:1173-1177`). A session begun at 23:58
and finished at 00:02 is keyed to the new day, so the day it was begun on reads as missed and the
hub says one more session will save the streak.

**Fix.** Record the session for the day it began.

**Fixed on `main` 2026-11-29 (Phase 8)**, as suggested: `PracticeStore.recordDailySession(begunAt:at:)`
records the day of `Quiz.startDate` and returns the streak at the finish.

<a id="c4"></a>
### C4. In the Swiss region, Name the Conjugation misses the other verbs that write its prompt (Run, Low)

`RecognitionQuestion.cells(writing:asked:map:)` (`Recognition.swift:124-143`) looks the prompt up
in the conjugation map, whose keys keep ß (`ConjugationMap.swift:173-175`), while the prompt is
spelled for the learner's region. The probe asked wissen's ich Präsens. In the north the prompt
"weiß" is right for wissen and for weißen. In Switzerland the prompt "weiss" is right for wissen
alone, so "weißen, Imperativ, du" is graded wrong. Phase 17 claimed that every cell of every verb
that writes the prompt is right.

**Fix.** Fold ß to ss on both sides of the lookup in `ConjugationMap.entries(for:)`.

**Fixed on `main` (2026-11-29, Phase 11)**, not in `entries(for:)` but beside it. Search calls
`entries(for:)` with keys it has already folded through `ConjugationIndex`, and it marks a match
folded or literal by the key it came from, so folding inside that method would have mislabeled
search's matches. `entriesInEitherSpellingOfSharpS(for:)` folds both sides, and
`RecognitionQuestion.cells(writing:asked:map:)` uses it.

<a id="c5"></a>
### C5. A record that fails to decode is replaced by an empty one (Read, Low)

`PracticeStore.init` falls back to `PracticeRecord()` when `PracticeRecord.init?(json:)` returns
nil (`PracticeStore.swift:40`), and the next answer saves over the stored JSON
(`save()`, `:202-206`). The record's own comment warns that a new field that is not optional
would fail every older record. `DailyStreak`, the level bests, and the last result behave alike
through `getCodable`. Nothing has shipped, so nothing is at risk today.

**Fix.** On a failed decode, copy the stored string to a second key before anything writes, and
log it. Add a test that decodes a pinned JSON string of today's format, so that a change to the
format fails a test rather than a learner.

**Fixed on `main` (2026-11-29, Phase 11)**, for all seven values `PracticeStore` loads, the Speed
Round's best and the card's dismissal included. A value that does not decode is copied to its key
plus `.undecodable` and logged before anything can save over it. Reset Practice removes the copies
of what it clears and keeps the challenge results'.

<a id="c6"></a>
### C6. The quiz's injected clock reaches only the streak (Run, Medium)

`Quiz` takes `now: () -> Date` and uses it for the daily session's due items and its streak
(`Quiz.swift:623`, `:1174-1177`). Everything else reads the wall clock: `recordPractice` (`:447`,
through `recordAnswer(at: .now)`), the default round's `dueItems()` (`:653`), a record session's
items (`:609`), `canContinue` (`:122`), `startDate` (`:200`), and the error history's timestamp
(`:321`). The probe gave a quiz a clock of 2026-11-02 and missed a question: the miss was
recorded on 2026-11-27.

In the app the two clocks agree. In a test they do not, so no test can ask "is a miss on day 0
due in day 1's session". `aStreakIsRepairedAcrossDays` passes only because every answer in it is
right, and `aShortReviewAsksWhatIsDueAndDoesNotContinue` would ask three questions rather than
two if its run crossed midnight.

**Fix.** Pass `now()` to every one of those calls. The fixes for [L2](#l2), [L3](#l3), and
[L5](#l5) need this to be tested honestly, so it belongs to their phase.

**Fixed on `main` (2026-11-28, Phase 3)**, as suggested, the quit's duration and the last result's
date included. `PracticeStore.recordAnswer` lost its `.now` default, so no caller can forget a
date.

<a id="c7"></a>
### C7. Smaller holes in the daily challenge (Reviewer; the first two Read, Low)

- **Twelve results.** `DailyChallengeResult.keptCount` is 12 (`DailyChallenge.swift:164`).
  Twelve challenges taken from links, of any date and level, push today's result out, and today's
  can then be taken again.
- **Future dates.** `Key(dayString:level:)` accepts any date (`:37-42`), so a hand-made link
  previews tomorrow's challenge, and tomorrow's widget question, and marks it taken.
- **A stale row.** The hub computes the key from `.now` when it renders
  (`QuizView.challengeRow`). Left open across midnight, the row starts yesterday's challenge. The
  hub's due counts and streak go stale the same way.
- **A silent link.** A link to a challenge already taken, other than today's at the learner's
  level, opens the hub and shows nothing about it.

**Fix.** Keep results by key with a cap far above what links can fill. Refuse a date after
today. Compute the key at the tap, and refresh the hub when the day changes. Show a taken
challenge's result when its link is opened.

**Fixed on `main` (2026-11-29, Phase 7)**, with one change: the date refused is one after today
everywhere on Earth (UTC+14), not after the learner's today, since a friend across the date line
can share a challenge dated the learner's tomorrow. Results are kept one a key, 120 at most, the
oldest day dropped first, which with that refusal leaves today's whatever links fill.

The stale row's rest, the hub's due counts and streak, which still read `.now` beneath Phase 7's
redraw at midnight, was settled on `main` 2026-11-29 by Phase 13's `QuizHubModel`, which reads one
date that a change of day replaces.

<a id="c8"></a>
### C8. The cap on a shared list does not keep its QR code coarse (Reviewer, Low)

`PracticeSet.maximumListCount` is 100, "to keep a projected QR code coarse enough to scan from
the back of a classroom" (`PracticeSet.swift:31-32`). A reviewer measured the links: the 100
longest infinitives with every conjugationgroup make 2,213 bytes, which needs the largest code
there is (177 modules a side) and sits within 5% of its capacity at the correction level the app
uses. A typical 100-verb list is about 1,230 bytes, a code of about 135 modules. Neither is
coarse, and a corpus with longer infinitives can pass the capacity, at which `QRCode.image(for:)`
returns nil. `theLongestListFitsACode` checks only that an image came back. See [D15](#d15).

**Fixed on `main` (2026-11-29, Phase 11)**, as [D15](#d15) rules. Measured by its length in a
link, the worst case had already passed the capacity: the hundred densest infinitives made 2,390
bytes and no code at all. The old test ranked infinitives by letters, not by their percent-encoded
bytes, and so passed.

<a id="c9"></a>
### C9. A shared My Verbs carries the sharer's recent lookups (Read, Low)

`PracticeSet.init(sharing:level:myVerbs:)` (`PracticeSet.swift:22-29`) shares the first 100 of
My Verbs, and `LearnerVerbs.myVerbs` is the starred verbs followed by up to 20 opened lately and
not starred (`Shared/LearnerVerbs.swift:83-85`). A teacher who starred this week's verbs also
hands the class whatever else she looked up, and the share menu says only "My Verbs". Beyond 100
the oldest stars are dropped without a word. See [D15](#d15).

**Fixed on `main` (2026-11-29, Phase 11)**, as [D15](#d15) rules. The menu's header also says
when more than 100 are starred ("Shares the latest 100 of your 120 starred verbs") and when none
is, since the level then chooses the verbs.

## Privacy

Decision 5: no signal may carry an answer, a score, an accuracy, or a verb.

<a id="p1"></a>
### P1. A quiz over a one-verb ablaut group sends the verb it asks (Run, Medium)

`Quiz.start` puts `scope.collectionKey` into `startQuiz` (`Quiz.swift:212-214`), and an ablaut
group's key is `ablaut-` plus its exemplar verb (`VerbCollection.key`,
`VerbCollection.swift:28-29`). Eighteen groups hold one verb: bitten, erscheinen, essen, gebären,
gelingen, gewinnen, können, müssen, schlafen, schreiten, sein, sieden, sollen, tun, verlieren,
werden, wissen, and wollen. `CustomQuizAblautGroupList` offers each of them
(`CustomQuizView.swift:123`).

The probe started a custom quiz over bitten's group. Every question asked bitten, and `startQuiz`
carried `collection: ablaut-bitten`, with `source: custom`. A practice set and a collection's own
quiz do the same. `tapShareCollection` sends the key too.

`docs/feature_architecture.md:1837` says "No signal carries a verb", the Closing's audit said
the same, and the staged policy says of a custom quiz "(not which)". Browse fix P1 closed this
for one signal and one source. See [D14](#d14).

**Fixed on `main` (2026-11-29, Phase 9).** `VerbCollection.signalValue(for:source:)` is the one
place a signal reads a collection: `startQuiz` and `tapShareCollection` send `ablautGroup` for any
ablaut group, and `top100`, `modals`, and `sein` keep their keys. `viewCollection` still names the
group outside a correction, as the phase said, but since Phase 10 (2026-11-29) only a group of
several verbs. A test starts a quiz over each one-verb group by
four routes (a custom quiz, a practice set, the group's own quiz, and its practice alone) and
finds the verb in no parameter of any signal.

<a id="p2"></a>
### P2. The browse fix for a correction's link left Share open (Read, Medium)

Phase 2 of the browse fixes made `VerbCollection.signalView` omit the key when the source is a
quiz correction (`VerbCollection.swift:158-166`). The page that link opens still shows the
group's bar, and `VerbCollectionBar` hides only its quiz button beneath a quiz
(`VerbCollectionView.swift:88`). Its Share button is unconditional, and `share()` sends
`tapShareCollection` with the key (`:122-125`). So after a wrong answer, the correction's link
and one tap name the group of the verb just missed, which for 18 groups is the verb. The staged
text at `docs/privacy_policy_pending.md:276-278` says the leak is closed.

**Fix.** Carry the request's source to the bar, so that the one rule (no key after a correction)
lives in one place. Hiding Share beneath a quiz, as the quiz button is hidden, would also do.

**Fixed on `main` (2026-11-29, Phase 9), as suggested.** `VerbCollectionBar` takes a `source`, and
`AblautGroupedVerbList.source(of:)` gives the group a request opened the request's source, every
other group `family`. Share beneath a correction then sends `tapShareCollection` with no
`collection`. The same source now goes with the `viewCollection` that a re-expansion of that group
sends: before, collapsing and reopening the group a correction had opened sent its key with
`source: family`, a second path the finding did not name.

<a id="p3"></a>
### P3. A second round of My Mistakes says that more than ten were missed (Read, Low)

A record session sends no counts (`QuizScope.sendsQuestionCounts`, `Quiz.swift:1522-1524`). But
`finishQuiz` sends `completeQuiz` for every round, and `canContinue` offers Ten More only while
unasked items remain (`:114-123`). A second `completeQuiz` with `source: mistakes` in one session
therefore means more than ten items were missed, and a third more than twenty. The staged text
says such a session "reports neither how many questions it asked nor how far you got". See
[D14](#d14).

**Fixed on `main` (2026-11-29, Phase 9), and further than suggested.** `QuizScope.signalsLaterRounds`
is false for a record session, so its first round alone sends `completeQuiz`. A later round's quit
sends no `quitQuiz`, and it records no `QuizAbandonment` entry, so no `abandonQuiz` either: either
would say what a second completion said (Josh, 2026-11-29).

<a id="p4"></a>
### P4. Two sources exist only after the record says something about accuracy (Read, Low)

The Speed Round's row is a button only once five items are mastered
(`QuizView.swift:1161-1172`), and an ablaut group's Mixed button only once another group is known
(`AblautPracticeCard`). So `startQuiz` with `source: speedRound` says at least five items are
mastered, and `ablautMixed` says at least one group is known. Josh ruled on 2026-11-15 that
`mistakes` and `quizCorrection` are surfaces, not counts. These two are of the same kind and were
never put to him. See [D14](#d14).

**Settled (Josh, 2026-11-27): surfaces, and they stay.** No code changed in Phase 9. Phase 10
records the ruling in the pending policy's audit section.

<a id="p5"></a>
### P5. A staged paragraph says nothing on the screen is sent (Read, Medium)

`docs/privacy_policy_pending.md:36` (English) and `:52` (German) stage this, and no later section
revises it: "A screen visit or a tap is recorded only as having happened, apart from the details
about verb pages and searches listed above. Nothing you type and nothing on the screen is sent
with any event."

Later sections add details to taps and screens that concern neither verb pages nor searches:
whether a verb was starred, which collection was shared or viewed, how a practice set was shared,
whether the reminder was turned on, and the level of a shared challenge. A collection's name, the
level, and a star are on the screen. On release day this paragraph would be pasted as written.

**Fix.** Restage it: "…recorded only as having happened, apart from the details listed above.
Nothing you type is sent with any event." Both languages.

**Fixed on `main` (2026-11-29, Phase 10), as suggested,** in a new last section of the pending file.
The lookup section's version had also dropped the published sentence about the tutor's messages,
which returns. Pointing at "the details listed above" made one omission matter: the hub's
`tapViewLeaderboard` and `tapViewAchievements` carry `source` `tab`, which no line listed, so the
taps bullet now says whether they were opened from the quiz screen or from Settings.

<a id="p6"></a>
### P6. The staged paragraph about the practice record omits what it keeps (Read, Low)

The last staged version (`docs/privacy_policy_pending.md:966`, with its German) lists what the
device keeps. It leaves out two things.

- **The wrong answers themselves.** `QuizErrorHistory` keeps up to 200 records, each with the
  verb, what was typed, and the right answer (`Quiz.swift:314-324`). The policy never says the
  app keeps what the learner typed.
- **Lookups.** Opening a verb's page puts its key conjugations into the record. The paragraph
  says "practiced in quizzes and on review cards".

Handoff has no line in the policy either: a verb page on screen, one opened from a correction
included, is offered to the learner's own devices. That predates this work.

**Fix.** A sentence for each, in both languages, for Josh to read.

**Fixed on `main` (2026-11-29, Phase 10), as suggested.** The practice-record paragraph, staged whole,
gains a sentence for the key conjugations a strong verb's page enters, and one for the 200 most
recent wrong answers kept for the tutor, which runs on the device. Handoff gets a paragraph of its
own. The review card's dismissal day, which Phase 4 asked this phase to weigh, stays out, since
the paragraphs have never listed what the device keeps for the interface's sake.

<a id="p7"></a>
### P7. "(Not which)" is untrue of a collection (Reviewer, Low)

The staged bullets for a custom quiz and a practice set say the app records that verbs were
chosen, "(not which)" (`docs/privacy_policy_pending.md:414`, `:428`, `:444`, and later copies).
A custom quiz or practice set over the modals sends `collection: modals`, which
`PracticeSetTests.startQuizNamesTheLinkAndTheSetsLevel` pins. The developer's note at `:404`
admits it, and the published bullet does not. The fix follows [P1](#p1)'s answer.

**Fixed on `main` (2026-11-29, Phase 10).** The first quiz bullet, staged whole, gives a custom quiz
and a practice set one sentence: whether it holds conjugationgroups, verbs, or both, not which,
but the modal verbs and the verbs with sein by name and an ablaut group only as one. The practice
set's clause had said nothing of `customChoice` or `collection`, which its `startQuiz` sends too.
The taps bullet's "(not which)" for sharing a practice set is true, since `tapSharePracticeSet`
carries no collection, and stays.

<a id="p8"></a>
### P8. Decision 5 is held by vigilance, not by construction (Read, Medium)

The API is `signal(name:parameters: [String: String])`, and `AnalyticsSpy` records without
checking. The tests pin particular absences at particular call sites. A new key, or an infinitive
passed as a collection, would pass every test in the suite, which is how [P1](#p1) survived two
audits.

**Fix.** In order of cost:

1. An allow-list of every parameter key and its values (integers as a pattern), with
   `AnalyticsSpy.signal` recording an issue for anything outside it. Every test that drives a
   quiz, a search, or a page then guards Decision 5 for free.
2. A closed `enum Signal` whose cases carry typed payloads and encode themselves in one file, so
   that a collection's parameter cannot be built from an ablaut group and a record session
   cannot express a count.
3. `check_docs.py` asserting that every signal name and value appears in the policy or its
   pending file.

**First step fixed on `main` (2026-11-29, Phase 9).** `AnalyticsAllowList` lists each signal's keys
and their values, and `AnalyticsSpy.signal` reports anything outside it as an issue in the running
test, through `AnalyticsViolationRecorder`, a test-target class it finds by its Objective-C name. The
list is per signal, not per key, which is what let it catch P1: `viewCollection` may carry
`ablaut-bitten` and `startQuiz` may not. Its first run, before any call site changed, failed nine
tests with 36 issues, every one `startQuiz` carrying an ablaut group's key. Six of the nine asked
nothing about analytics; of the other three, one,
`practiceAloneSignalsItsGroupAndKeepsItsResultWithoutALevel`, pinned `ablaut-singen` as right, and now
expects `ablautGroup`. The second and third steps are left for the Closing.

**The third step, adapted, done in the Closing (2026-11-29).** The policy cannot be checked for
identifiers: the published text is prose written before anything was staged, and names none of
the older signals. `check_docs.py`'s new "analytics vocabulary documented" check holds
`feature_architecture.md` § Analytics, the doc that maps each identifier to its policy line, to
naming every `AnalyticsName`, `ParameterKey`, and `AnalyticsSource` case. Its first run failed on
`completeQuiz`'s `streak`, which the section's quiz row left out, and passes now. **The second
step, the closed enum, is left**, in [`docs/roadmap.md`](../docs/roadmap.md) § Left by the
pedagogy fix plan: the allow-list already fails any test that sends what the enum would refuse
to compile.

<a id="p9"></a>
### P9. The analytics vocabulary decides what the app does (Read, Low)

`PracticeStore.recordLookup` reschedules unless the `AnalyticsSource` is `.reviewCard`
(`PracticeStore.swift:68`). `VerbVisitTracker.begin` records an open unless it is `.resume`
(`VerbVisitTracker.swift:95`). `VerbCollection.signalView` branches on `.quizCorrection`.
Renaming or splitting a reporting value would silently change review scheduling. The browse
plan's Closing met the same thing in a practice-set link.

**Fix.** Pass what the behavior depends on by name, such as whether a visit reschedules, and keep
`AnalyticsSource` for reporting. [L7](#l7)'s fix rewrites this code and should carry it.

**Fixed on `main` (2026-11-28, Phase 4), for the first two.** `PracticeStore.recordLookup` and
`VerbVisitTracker` take `reschedules`, and the tracker tests `hasVisited` rather than comparing
with `.resume`. The one place that reads a source for behavior, `LookupRoute.isSearch`, is an
exhaustive switch, so a renamed or split value fails to compile rather than changing scheduling.
`VerbCollection.signalView` is untouched: its branch decides only what `viewCollection` sends,
not what the app does, and Phase 9 rewrites that signal's privacy (P1, P2).

<a id="p10"></a>
### P10. A comment says the right answer reaches telemetry (Read, Low)

`QuizItem.correctAnswer`'s comment (`Quiz.swift:1586-1587`): "This is what reaches results,
`QuizErrorHistory`, telemetry, and the VoiceOver readout." No signal carries it. A later session
could read the comment as permission. Delete the word.

**Fixed on `main` (2026-11-29, Phase 9).**

## Gaps and Docs

<a id="g1"></a>
### G1. The report states two guarantees the code qualifies (Read, Low)

`docs/pedagogy_research.md:756-759` on the mix ([L11](#l11)) and `:1041-1046` on the challenge
([L13](#l13)). The phase notes are accurate, and the report is what a reader meets first.

**Already fixed on `main` by Phases 6 and 7** (`27e4343`, `05b24be`), each of which qualified its
paragraph of the report. Phase 10 checked both and changed nothing.

<a id="g2"></a>
### G2. `feature_architecture.md` § Analytics says things the code does not do (Read, Low)

- `:1837`: "No signal carries a verb". See [P1](#p1).
- `:1852`: a collection's key "names a fixed list, not anything the learner chose". Not so for a
  custom quiz or a practice set.
- `:1864`: the Speed Round is missing from the modes that send no counts. `questionCount` is
  given as 10, 20, 30, or 3, and it is also 5 for a challenge and 15 for Verb Essentials.
  `startQuiz`'s `collection` omits practice sets.
- `:1865`: `abandonQuiz`'s `questionNumber` is also absent for the Speed Round and a mixed ablaut
  round.

**Fixed on `main` (2026-11-29), in Phases 9 and 10.** Phase 9 settled the practice sets'
`collection` and the third row's key. Phase 10 qualified "No signal carries a verb" with
`viewCollection`'s ablaut keys, made the second row say the key names the collection the learner
opened, added the Speed Round to the modes that send no counts with the reason, gave
`questionCount` its `3`, `5`, and `15`, and gave `abandonQuiz`'s `questionNumber` all four
exceptions.

<a id="g3"></a>
### G3. `docs/release.md` lacks the Camera's QR check (Run, Low)

The plan left Josh one task on a real phone: whether the Camera app offers to open a
`konjugieren://` code (Phase 10's note, and "Tasks for Josh Outside the Code"). A search of
`docs/release.md` for "QR" and "camera" finds nothing. A development build suffices, so it need
not wait for the release.

**Fixed on `main` (2026-11-29, Phase 10).** `docs/release.md` gains "What a Development Build Can
Settle Now", whose one item walks through the check and says where to record the result.

<a id="g4"></a>
### G4. Three comments and one string say what the code does not (Read, Low)

- `ReviewSchedule`'s header (`Shared/ReviewSchedule.swift:9-10`) says an item missed late in the
  evening "waits until the next morning". It is due at midnight, so a miss at 23:58 is drawn as a
  due review by a Ten More at 00:01.
- `DailyChallenge.questions(for:)`'s comment (`DailyChallenge.swift:129-132`) says
  `DailyChallengeTests` pins the draw against a toolchain's change. The test cannot
  ([T2](#t2)). **Fixed on `main` (2026-11-29, Phase 7)**: the comment names the stable sampling
  and the pins, and says two devices agree within one content version.
- `recordPractice`'s comment gives the slip's reason for a rule that now covers diagnoses
  ([L3](#l3)).
- `Mastery.intro` (the string) says an item is mastered "once its next review is a week or more
  away". The code asks only whether the box is the third or later (`Mastery.swift:14-22`), so an
  item overdue by a month is mastered, and the string does not say that a lookup starts it over
  (Reviewer).

**Fixed on `main` (2026-11-28, Phase 4), for the first and last bullets**, and for one more that
the phase found: `SpeedRound.locked` made the same "a week or more away" claim, and now says "as
the Mastery page counts them". `docs/game_center_setup.md`'s four pattern achievements still make
it; that is App Store Connect copy, left for Josh.

**The third bullet was fixed on `main` (2026-11-28, Phase 3, `852649d`)**, which rewrote the
comment for `QuizItem.practiceAnswer` without saying so in its note: a slip's repair may raise the
item, and a diagnosis's repair counts as wrong. **The Closing (2026-11-29)** corrected the same
claim in `game_center_setup.md`'s description of the code, and put the four achievements'
descriptions in `docs/release.md` step 3 with a draft, for Josh to word before they are created.

<a id="g5"></a>
### G5. `StandardVariants`' tables are keyed by strings that nothing checks (Reviewer, Low)

`konjunktivIIVowels`, `doublets`, and `anerkennenVariants` (`StandardVariants.swift:148-196`) are
keyed by infinitive or suffix. A reviewer swept `Verbs.xml` and found every key valid today, and
every row the audit ruled is built. No test makes the same sweep, so a renamed or reclassified
verb would drop its variants silently.

**Fix.** A test that every key names a verb of the expected family.

**Fixed on `main` (2026-11-29, Phase 14)**, and more strictly: each key must name a verb whose
conjugation its row still changes, which a reclassified verb fails even where its family matches.

## Smells, Duplication, and Elegance

<a id="s1"></a>
### S1. Every mode is a parallel path through `Quiz` (Read, Medium)

`Quiz.swift` is 1,812 lines. It has four submit paths (`submitAnswer`, `submitRecognition`,
`submitChoice`, `submitSpeedRoundAnswer`), and `generateQuestions(excluding:)` is a 130-line
chain of `if scope.isX`. `QuizItem` carries `recognition`, `sentence`, `choice`, `stepID`,
`firstAttemptRecognition`, and `chosenOption`, of which at most one applies to any item. Some 280
lines are debug fixtures, and 120 are VoiceOver announcements. A new mode means edits to
`QuizScope.Kind`, each `isX`, `continues`, `sendsQuestionCounts`, `generateQuestions`,
`LastQuizResult.Kind`, `QuizView.tabSessionTitle`, and a submit path.

Most of this review's findings are of that shape: a rule written for one mode and reached by
another.

**A simpler shape.** `QuizScope.Kind` gives a mode value that answers the questions now asked by
boolean algebra: its questions, title, whether it continues, ranks, re-asks, records practice,
and sends counts. `QuizItem` takes a `Prompt` enum (a conjugation, a sentence, a recognition, a
choice) in place of its optionals, and one `grade(_:)` returns right, second attempt with its
line, or wrong with its correction, so that `Quiz` keeps one submit path over the three helpers
it already has. Short of that, moving the fixtures and the announcements to their own files
would cost an hour and take 400 lines out of the file.

**Partly fixed on `main` (2026-11-29, Phase 12).** The mode value is built on the scope's side:
every property of `QuizScope` is a switch over `Kind`, `generateQuestions` is one exhaustive
switch, `QuizItem` takes one `Prompt`, and the fixtures and announcements have files of their own.
The four submit paths remain. Phase 12's note says why and what the next step is.
**Left (Closing, 2026-11-29)**, in [`docs/roadmap.md`](../docs/roadmap.md) § Left by the
pedagogy fix plan.

<a id="s2"></a>
### S2. `QuizView` is the question, the hub, and the hub's rows (Read, Medium)

1,561 lines: the question (to about line 640), the practice hub (to 1,225), and five private
views. The hub does model work in `body`, on every render: `Mastery(level:record:)`,
`session.askableCount(from:)`, `SpeedRound.masteredItems(in:)`, `GapSentences.askable(at:)`, and
`streakStatus()`, each reading `.now` itself, which is also why the hub goes stale at midnight
([C7](#c7)). `QuizHubRow`, `LastQuizResultRow`, and `QuizFactTile` each spell out the same card
(yellow at 6%, a 16-point corner, a 25% stroke).

**Fix.** A `QuizHubView` with a small model that computes the rows from one injected date, and
one card modifier. The browse fixes did the same for `VerbBrowseView`.

**Fixed on `main` (2026-11-29, Phase 13)**, as suggested. `QuizHubView` holds the hub, and
`QuizHubModel(practice:level:at:)` computes its rows once a render from the hub's date, which a
change of day or time zone replaces. `hubCard()` is the one card. `QuizView.swift` went from 1,621
lines to 775.

<a id="s3"></a>
### S3. `QuizScope`'s kind and its stored fields can disagree (Read, Low)

Browse fix Phase 11 gave the scope a `kind` and stopped there, which was right for what it
named. What is left:

- `.collection` carries no collection: it lives in a stored optional beside the kind. `.custom`
  and `.practiceSet` carry a `CustomQuiz`, with `verbs` and `collection` stored again.
- `continues` asks `questionCount == Quiz.questionCount` to mean "not a verb page"
  (`Quiz.swift:1543-1545`), and `mixesVerbs` asks `verbs == nil`.
- `distinctCells: !scope.continues` (`:665`) ties "three distinct cells and no participle" to
  "has no Ten More". The daily session and the challenge do not continue either and are spared
  only because they return earlier in the function.

The comment on `Kind` says "each mode's own state rides in its case". Make it so, and ask the
kind, not a count.

**Fixed on `main` (2026-11-29, Phase 12)**, as suggested. A scope stores its kind, its source, and
the verbs read from the kind when it is made. `.collection`, `.custom`, `.practiceSet`, `.myVerbs`,
`.verbEssentials`, and `.verbPage` carry their state, and `continues`, `mixesVerbs`,
`asksDistinctCells`, and the rest switch over the kind.

<a id="s4"></a>
### S4. One spelling rule, written four times (Read, Low)

Four tables map umlauts: `AnswerSpelling.digraphs`, `AnswerSpelling.orthographicKey`,
`AnswerSlip.bareSpelling`, and `VerbSearch`'s fold. Each differs on purpose. The loop over every
region and clause appears three times, in `makeQuizItem`, `Verb.conjugations(matching:)`, and
`AnswerDiagnoser`, and the difference between them is [L4](#l4). `diagnosis(of:)` also runs twice
on every wrong final answer (`Quiz.swift:289`, `:310`).

**Fix.** One type that names the maps, one function for a cell's lenient spellings, and the
diagnosis passed along once computed.

**Fixed on `main` (2026-11-28, Phase 1)**, as suggested: `Umlaut`, `AnswerSpelling.cellSpellings`,
and one `diagnosis(of:)` per wrong answer in `Quiz.submitAnswer`.

<a id="s5"></a>
### S5. "Would this level ask it", "is it due", "is it mastered", each answered more than once (Read, Low)

- **What a level asks:** `recordQuestions`' `admits` (`QuizDueItems.swift:39-44`),
  `GapSentence.isAskable(at:)`, and `Mastery.stems(askedAt:)` each write
  `pool.contains { $0.cells.contains(cell) && $0.verbs.admits(verb, reading:) }`. The reminder
  needs a fourth ([L17](#l17)).
- **Mastered:** `MasteryState.init` and `SpeedRound.masteredItems` restate the test on the box.
  The Speed Round's lock counts every mastered entry of any level, so "3 of 5 mastered" can sit
  beside a Mastery row reading 0.
- **Days:** `DailyStreak.dayNumber` and `PracticeRecord.daysBetween` are two helpers for the
  same arithmetic.
- `QuizDraw.questions(level:…)` (`QuizDraw.swift:93-103`) has no caller outside the tests.

**What a level asks: fixed on `main` 2026-11-28 (Phase 6).** `QuizLevel.asks(_:of:reading:withinBand:)` answers it, looked up by cell, and `recordQuestions`, `GapSentence.isAskable(at:)`, and `Mastery.stems(askedAt:)` (by each stem's key conjugation) call it. Mastered, days, and the unused `questions(level:)` remain for Phase 13. The reminder's count
([L17](#l17), Phase 8) asks the same `QuizLevel.asks` through `QuizDraw.askedItems`, which shares
`recordQuestions`' code, rather than writing a fourth test.

**Mastered, days, and `questions(level:)`: fixed on `main` 2026-11-29 (Phase 13).**
`PracticeRecord.Entry.isMastered` is the one test, which `MasteryState` and
`SpeedRound.masteredItems` read. `DailyStreak.dayNumber` and `VerbDraw.dayNumber` count by
`PracticeRecord.daysBetween`. `QuizDraw.questions(level:…)` is deleted, and its six test callers
pass `pool: level.pool`. The Speed Round's lock still counts mastered items of every level, by
design: a mastered item stays mastered when the level changes, and the round asks it whatever the
level.

<a id="s6"></a>
### S6. One set of strings holds three kinds of key (Read, Low)

`continueSession` unions practice-item keys, sentence ids, and choice ids into
`excluded: Set<String>` (`Quiz.swift:229`), and three draws each read it as their own kind.
Nothing collides today. A struct with three typed sets would make a collision impossible.

**Fixed on `main` (2026-11-29, Phase 12)**: `Quiz.Asked` holds the item keys, the sentence ids,
the choice ids, and the question keys apart, and each draw is handed its own set.

<a id="s7"></a>
### S7. `PracticeStore` holds six things, and Reset Practice lives in a view (Read, Low)

The store persists the record, the last result, the Speed Round's best, the streak, the level
bests, and the challenge results. `SettingsView.resetPractice()` (`SettingsView.swift:329-336`)
clears three stores and reschedules the reminder, and the row's condition (`:257`) restates by
hand what a reset clears. It omits first opens, so a learner who has only opened weak verbs has
collection progress and no way to reset it.

**Fix.** `Current.resetPractice()` and a `hasPracticeToReset` beside it, owned by the model.

**Fixed on `main` (2026-11-29, Phase 13)**, as suggested, in `Models/PracticeReset.swift`.
`hasPracticeToReset` asks `PracticeStore.hasAnythingToReset` (each thing its reset forgets),
`LearnerVerbStore.hasFirstOpens`, and the error history. The row had also missed a Speed Round
best, a level best, and the card's dismissal held alone, though none of those can arise without a
record today.

<a id="s8"></a>
### S8. Small things (Read, Low)

- `Quiz.finalScore` (`Quiz.swift:181-183`) returns `score`. Its comment explains a multiplier
  that no longer exists.
- `makeQuizItem` falls back to an unseeded `randomElement()` for a nil reading (`:709`). No
  seeded path reaches it, and the next caller to omit the reading would bypass the seed. Make
  the parameter required.
- `SeededRNG` now seeds the challenge and the verb of the day, and lives in
  `Shared/WidgetQuizShuffle.swift`.
- `DailyChallenge.dayFormatter` builds a `DateFormatter` on each call, and
  `LastQuizResultRow.relativeDay` a `RelativeDateTimeFormatter` on each render.
- `Quiz.submitAnswer` has no guard against a choice question (`:273-276`). The view cannot reach
  it, and several tests do ([T6](#t6)).

**Fixed on `main` (2026-11-29, Phase 12), but for the guard.** `finalScore` is gone, and the results
read `score`. `makeQuizItem`'s reading is required. `SeededRNG` had already moved to
`Shared/SeededRNG.swift` in Phase 7. `DailyChallenge` builds its two day formatters once, and sets
the local one to the time zone of each call, and `LastQuizResultRow` keeps one relative-date
formatter. The guard waits for Phase 14, which first moves the tests that rely on its absence to
`submitChoice`.

**The guard, fixed on `main` (2026-11-29, Phase 14)**, for Name the Conjugation as well as a choice.

## Tests

Josh asked whether the tests that use `SeededRNG` prove what they claim. Of 522 tests in the 29
pedagogy test files, about 172 reach a seeded generator. About 155 of those are sound, and
roughly 100 use the seed only to obtain some quiz and then check scoring, signals, or holds that
are true of any draw. `QuizVerbMixTests` and `QuizLevelTests` are the model: 40 seeds or 5,000
draws, tolerances several standard deviations wide, and guarantees that an unconstrained draw
would almost never meet. The findings are the exceptions.

<a id="t1"></a>
### T1. Two tests assert five strong questions that the code no longer guarantees (Run, High)

`QuizTests.theDefaultQuizDrawsFromTheLevelsBand` (`QuizTests.swift:65-73`, seed 11) and
`RoundTests.eachRoundOfTenMoreIsMixedLikeTheFirst` (`QuizRoundTests.swift:150-160`, seed 19)
expect `Quiz.questionCount / 2` strong questions in a round. Since Phase 19 the guarantee is four
of nine ([L11](#l11)), and the tenth is the choice item, whose verb may be weak. The probe ran
the second test's check over seeds 1 to 40: 32 pass and 8 fail (2, 4, 16, 21, 28, 32, 33, and
40). Seed 19 is among the lucky.

Because the choice is drawn from the generator before the mixed draw, adding one item to
`ChoiceQuestions.json` reshuffles every seeded default quiz, and either test can then fail with
no change to the code.

**Fix.** After [D10](#d10): assert what is guaranteed, over many seeds, on rounds from
`Quiz.start`.

**Fixed on `main` 2026-11-28 (Phase 6).** Both tests and `aTenQuestionQuizMixesToo` are deleted, and `RoundMixTests` asserts the mix on rounds from `Quiz.start` and on Ten More rounds, over 12 seeds rather than 40 (Josh, 2026-11-28: keep the run short).

<a id="t2"></a>
### T2. The determinism tests cannot see what they are said to guard (Run, Medium)

`DailyChallengeTests.theSameKeyDrawsTheSameChallenge` (`:48-55`) draws twice in one process. It
cannot detect a toolchain that samples differently, and it cannot detect the removal of `.sorted`
from `Quiz.defaultVerbs`, since a dictionary's order is fixed within a process.
`theSeedIsPinned` pins the hash of the key and not the generator's output, so a changed mixer
would move every challenge and every widget shuffle with no test failing.
`theWidgetsQuestionAgreesWithTheChallenge` compares the widget with the function the widget
calls.

**Fix.** Three pins, whose values the probe printed on this toolchain:

- `SeededRNG(seed: 0)` yields `0xE220A8397B1DCDAF`, `0x6E789E6AA1B965F4`, `0x06C45D188009454F`.
- With `SeededRNG(seed: 1)`, five calls of `Int.random(in: 0..<1_000)` give 566, 745, 971, 444,
  444, and the same generator then shuffles 0 to 9 into 7, 8, 6, 4, 1, 0, 3, 2, 9, 5. If
  [L13](#l13)'s fix replaces the library's sampling on the challenge's path, pin the replacement
  instead.
- `Quiz.defaultVerbs(for:)` is sorted, at every level.

Then pin one challenge's draw over a small made-up corpus, as `AblautPracticeTests`' `madeGroup`
builds one, so that a verb import does not break it.

**Fixed on `main` (2026-11-29, Phase 7).** The second pin is of the replacement sampling, its
values computed apart from Swift, in Python. The draw is pinned over a made-up pool as well as a
made-up corpus, so that only the draw's code can move it.

<a id="t3"></a>
### T3. Five single-seed tests would pass with their guarantee deleted (Run, Medium)

Each checks "distinct", "new", or "never twice running" on one seed against a pool large enough
that chance usually obliges. The probe modelled each draw without its guarantee, over 1,000
seeds:

| Test | Guarantee | Passes without it |
|---|---|---:|
| `SpeedRoundTests.itemsComeRoundInTurnAndNeverTwiceRunning` (`:70`) | No item twice running | 509 |
| `VerbEssentialsTests.aRoundDrawsDistinctStrongVerbsFromTheBand` (`:54`) | Five distinct verbs | 846 |
| `VerbEssentialsTests.fiveMoreVerbsAreNewWhileTheBandLasts` (`:295`) | Fresh verbs first | 600 |
| `GapSentenceTests.aRoundAsksOneSentenceAVerbWhereItCan` (`:227`) | One sentence a verb | 900 |
| `ChoiceQuestionTests.tenMoreAsksAnotherChoiceNotYetAsked` (`:354`) | A choice not yet asked | 919 |

A reviewer adds `AblautPracticeTests.practiceAloneDrawsFiveDistinctVerbsOfTheGroupInItsReadings`
(`:195`), at about 30%, whose assertion about readings cannot fail because no member of the group
it uses has a reading outside the group.

**Fix.** Loop over 100 or more seeds, or shrink the pool until chance cannot oblige: ten strong
verbs for the Essentials tests, the sentences of two verbs, every choice of the level across as
many rounds.

**Fixed on `main` (2026-11-29, Phase 14).** Each of the six now fails against its guarantee's
removal; the mutations are listed in the phase's note. The reviewer's ablaut test became two: five
distinct verbs of fahren's group over 100 seeds, and a made group whose fahren may be asked only in
its second reading.

<a id="t4"></a>
### T4. Four tests cannot fail for what their names claim (Read for the first two, Reviewer for the rest, Medium)

- `SpeedRoundTests.pausingStopsTheClock` (`:349`) ticks the clock by hand, calls `pauseTimer()`
  and `resumeTimer()`, and expects 40 seconds left. Nothing between could have moved the clock,
  so the test passes with `pauseTimer()` empty.
- `QuizPracticeTests.aDefaultRoundTakesAtMostThreeDueItems` (`:111`) checks that the quiz has ten
  questions, which holds for any number of due items, and then calls `dueQuestions` directly
  with its default limit. Passing `limit: 10` in `generateQuestions` leaves it green.
- `DailySessionTests.finishingReschedulesTheReminderWhileItIsOn` (`:318`) runs on the real
  clock. After 18:00 local time, today's reminder is absent because its time has passed, whether
  or not finishing the session removed it.
- `AblautPracticeTests.aRoundAnsweredWrongLeavesTheGroupUnknown` (`:427`) also passes if the
  round asks nothing.

**Fixed on `main` (2026-11-29, Phase 14), but for the first**, which Phase 8 had already rewritten
as `pausingStopsADefaultQuizButNotASpeedRound`. The other three now fail against the mutation each
names.

<a id="t5"></a>
### T5. Six assertions are tied to today's corpus (Reviewer, Low)

`QuizVerbMixTests.swift:37` hard-codes 3,572. `AblautPracticeTests` asserts 18 one-verb groups
(`:66`), fewer than ten verbs in singen's group (`:51`), two in werfen's (`:210`), 24 key
conjugations (`:415`), and three fresh verbs after `prefix(9)` (`:437`). The next import breaks
each. Compute the expectation, build the group with `madeGroup`, or say in a comment that the
number is a tripwire, which is the standard browse fix T4 applied.

**Fixed on `main` (2026-11-29, Phase 14)**, all six computed or built, none left as a tripwire.

<a id="t6"></a>
### T6. Shared state is set up by hand and restored unevenly (Reviewer, Low)

- `Current.practice = PracticeStore(getterSetter: GetterSetterFake())` appears 72 times,
  `freshPractice()` is defined 11 times, and the helpers for reading signals 8 times.
- `quizLevel` is left changed by several suites, one of them at Advanced.
- Suites that never reset `Current.practice` leave wrong answers in the shared store, which come
  due at the next midnight.
- `Quiz.generateQuestions` reads the `KONJUGIEREN_QUIZ_FIXTURE` default in debug builds
  (`Quiz.swift:551`), and the test host shares the simulator's defaults. The journal records a
  run that failed because "sentences" had been left set. Nothing guards against it.
- `RoundTests`' helper answers a choice item through `submitAnswer`, a path the app never takes,
  so those tests never exercise `submitChoice`.
- Three tests compare `QuizErrorHistory`'s count before and after. The history keeps 200
  records, so the count stops moving once it is full (Suspected: I did not count how many a full
  run records before them).

**Fix.** One helper file with a scoped fresh practice that restores the level, a driver that
answers each kind of question as the app would, and the signal reader. Skip the fixture switch
under `World.isRunningUnitTests`.

**Fixed on `main` (2026-11-29, Phase 14)**, in `KonjugierenTests/Utils/QuizTestSupport.swift`; the
fixture switch was Phase 12's. **The full error history was not real:** the three tests saw 39,
44, and 44 records in a full run, far from 200. The trait clears the history for each test all the
same, so the counts cannot stop moving.

<a id="t7"></a>
### T7. The suite depends on the simulator's language (Read, Low)

Five pedagogy tests assert English text, and the scheme sets no test language, which is why the
suite must be run with `-testLanguage en`. Setting the language and region on the scheme's test
action would make `run_tests.sh` right on any simulator and retire that instruction from
`CLAUDE.md`. Asserting on the `L.` accessor instead would make each of these a tautology.

**Fixed on `main` (2026-11-29, Phase 14).** The scheme's test action has `language = "en"` and
`region = "US"`. `CLAUDE.md` no longer held the instruction (Josh removed it on 2026-11-16), so it
now says what the scheme does.

<a id="t8"></a>
### T8. Both content checks fold ß on both sides (Reviewer, Low)

`GapSentenceTests.everyBlankIsTheConjugatorsConjugation` and
`ChoiceQuestionTests.bothSentencesAreTheConjugatorsConjugations` compare a folded answer with a
folded conjugation in every region. An authored "{muß}" or "{weiss}" would pass for a learner in
the north. Every ss now in the data is legitimate. The two checks are also one loop written
twice.

**Fix.** Compare the north's and Austria's spellings exactly and fold for Switzerland alone, in
one shared helper.

**Fixed on `main` (2026-11-29, Phase 14)**: `GapSentenceTests.expectConjugatorsConjugation`, which
respells for Switzerland with the app's own `inRegion`. Every bundled sentence passes.

<a id="t9"></a>
### T9. One duplicate, and what has no test (Reviewer, Low)

`QuizVerbMixTests.aTenQuestionQuizMixesToo` (`:118`) repeats two other tests' Intermediate case.
Behavior that no test reaches, by risk, beyond what the findings above name:

1. A miss, then a right re-ask, and what My Mistakes holds ([L2](#l2)).
2. A repaired diagnosis and the record ([L3](#l3)).
3. The Speed Round's no-repeat rule across a batch boundary in a running quiz.
4. The challenge's key around midnight and a change of time zone.
5. Choice exclusion across more than one Ten More, and the wrap once every choice is asked.
6. `DailyChallenge.draw` when all twenty attempts repeat a verb.
7. A mixed ablaut round when the known groups change between rounds.

**Fixed on `main` (2026-11-29, Phase 14).** The duplicate was deleted in Phase 6, and the first two
behaviors were tested in Phase 3. Phase 14 tests the other five.

## Decisions for Josh

Each was a question the code cannot settle. **Josh answered all fifteen on 2026-11-27**, and the
answer follows each decision. The options are kept so that a later reader can see what was
weighed. Build to the answer. Where an answer leaves a list or a line for Josh to review, the
phase says so, and its session brings him that before building on it.

<a id="d1"></a>
**D1. Which conjugations should the quiz never ask?** ([L1](#l1))

- (a) Neither a modal's Imperativ nor an impersonal verb's first and second persons and
  Imperativ, in any quiz, the challenge and the widget included. The corpus marks them on the
  reading, from a list Josh reviews.
- (b) The modals' Imperativ only, by a rule in the code, leaving impersonal verbs for later.
- (c) As now.

**Answered (Josh, 2026-11-27): (a).** Wollen is excluded with the other five modals, though
"wolle" survives in elevated German. The verb page is left alone: this plan changes what the
quiz asks, not what the tables show.

<a id="d2"></a>
**D2. When does a miss leave My Mistakes?** ([L2](#l2))

- (a) On a right answer that is neither a re-ask nor a repaired second attempt: in a later
  question on the same item, or in My Mistakes itself.
- (b) As now, on any right answer, the re-ask's included.

**Answered (Josh, 2026-11-27): (a).** A right re-ask and a right second attempt, a slip's
included, leave the miss on the list.

<a id="d3"></a>
**D3. What does a repaired diagnosis do to the record?** ([L3](#l3))

- (a) It counts as wrong for the record: the item starts over and enters My Mistakes. The half
  points stay.
- (b) It counts as neither: the item keeps its box and its due date, and enters My Mistakes.
- (c) As now, it counts as right.

**Answered (Josh, 2026-11-27): (a).** A slip's repair still counts as right for the box, once
[L4](#l4) has made a slip mean a typing slip. The ruling does not say whether a repaired
diagnosis goes into `QuizErrorHistory`, which today records only a wrong final answer. Leave
that as it is, and say so to Josh when the phase is handed over.

<a id="d4"></a>
**D4. Are "arbeitst" and "reisst" slips?** ([L4](#l4))

- (a) Leave them as slips. Simplest.
- (b) Name them, with two new lines for Josh to review in both languages, such as "A stem
  ending in t or d takes -est." and "After s, ß, x, or z, du adds only -t."
- (c) Wrong at once, with no second attempt.

**Answered (Josh, 2026-11-27): (b).** They prompt a repair like any diagnosis, so under
[D3](#d3) a repaired one counts as wrong for the record. Josh reviews the two lines in both
languages before they ship.

<a id="d5"></a>
**D5. Which answers may raise a strong verb's key conjugation?** ([L5](#l5))

- (a) A wrong answer on any cell of the stem still sends the item back. A right answer raises it
  only on a cell that shows what the key conjugation shows: for the Präsens, a person or
  Imperativ whose stem differs from the infinitive's, or any person where the verb has no such
  change; for the Perfekt, a cell with its auxiliary.
- (b) The cells that show nothing (the Präsenspartizip, and persons that keep the infinitive's
  vowel) become patterns, as the Futur already is.
- (c) As now.

**Answered (Josh, 2026-11-27): (a).**

<a id="d6"></a>
**D6. How far can the review card raise an item, and what does dismissing it do?**
([L6](#l6), [L19](#l19))

- (a) A reveal raises an item no further than the second box, so that only a typed answer
  reaches mastery.
- (b) After the reveal the card asks "Knew them" or "Didn't", and only the first raises.
- (c) A reveal reschedules and never raises, as Name the Conjugation moves nothing.
- (d) As now.

And for a card dismissed unrevealed: (i) hide the card for the day and leave its items due for
Review and the daily session, or (ii) as now, snooze the items.

**Answered (Josh, 2026-11-27): (a), and (i).** An item already in the second box or above is
rescheduled by a reveal at its own box. This replaces browse Phase 15's rules that a revealed
card always moves an item up and that a dismissal snoozes it.

<a id="d7"></a>
**D7. When does opening a verb's page send its key conjugations back to the first box?**
([L7](#l7))

Josh set this rule on 2026-11-13 and kept it for the widget on 2026-11-25, in both cases before
anything read the box as mastery.

- (a) Never. A lookup only enters items that are not yet in the record.
- (b) Only from search, the one route that says "I had to look this up". Not from a correction's
  link, My Verbs, a related verb, a collection, the widget, or a link.
- (c) From any route, but one box down rather than to the start.
- (d) As now.

**Answered (Josh, 2026-11-27): (b).** This replaces the rulings of 2026-11-13 and 2026-11-25,
the widget's included. Every other route enters a verb's items if they are new and demotes
nothing. The Mastery page's verbs link to their pages again, by a route that does not demote,
and Test Me's right answers can raise an item.

<a id="d8"></a>
**D8. Two rulings on the weak-verb line.** ([L8](#l8))

- **Doublets.** Should webte, saugte, and glimmte be accepted beside wob, sog, and glomm? This
  needs Duden's entries read, which the review did not do. The audit's E3 row also left open a
  weak doublet's Konjunktiv II (melkte beside mölke).
- **hauen and backen.** Their stems never change, so "its stem changes too" is false. A new line
  for a verb that is irregular only in its participle, or no line?

**Answered (Josh, 2026-11-27).** Doublets: the session reads Duden's entries and brings Josh a
list to rule on, as Phase 1 of the pedagogy plan did. Nothing about these verbs is built before
he rules. hauen and backen: a new line, such as "hauen's participle ends in -en: gehauen.",
which Josh reviews in both languages.

**Settled (2026-11-28).** Josh asked the Phase 2 session to finish using its own judgment. The
audit's recommendations stand: every row of
[`pedagogy_phase2_doublet_audit.md`](pedagogy_phase2_doublet_audit.md) is accepted except saugen's
weak Konjunktiv II. The hauen line ships as drafted, without ": gehauen".

<a id="d9"></a>
**D9. What does a round do when its scope has fewer than ten distinct questions?** ([L9](#l9))

- (a) It is shorter. A one-verb group at Beginner asks its nine.
- (b) It repeats to reach ten, with repeats as far apart as the round allows.

And should Ten More avoid the questions of the session's earlier rounds while others remain?

**Answered (Josh, 2026-11-27): (a), and yes.**

<a id="d10"></a>
**D10. What is the mix a promise about, and what does a ranked round hold?**
([L11](#l11), [L14](#l14), [L16](#l16))

- **The mix.** (a) The whole round of ten: draw ten, then let due items and the choice take
  slots of matching role and strength where they can, and count the choice's verb. (b) The drawn
  questions alone, with the report corrected to say so.
- **Due items in a ranked first round.** (a) Keep them. (b) Mix them in from Ten More on, so
  that every ranked round is the level's own mix. (c) Rank only a round with none.
- **The choice question's ten points.** (a) Keep the round out of 100, as Phase 19 decided. (b)
  Leave the choice out of the posted score and scale the nine.

**Answered (Josh, 2026-11-27): the mix (a), due items (b), the points (a).** The second answer
narrows his ruling of 2026-11-13 that a default session mixes in up to three due items: the
first round now has none, and Ten More, the daily session, and Review ask them. Where three strong
due items, two core slots, and Elementary's Präteritum leave a Ten More round six strong questions,
the due items stay (2026-11-28, left by Josh to Phase 6's judgment): practice before examination,
and Ten More is never ranked.

<a id="d11"></a>
**D11. Two rulings on the daily challenge.** ([L12](#l12), [L13](#l13))

- **A quit challenge.** (a) It is taken, with its unanswered questions counted wrong. (b) It may
  be taken again, and its result cannot be shared. (c) As now.
- **Across versions.** (a) Accept "the same within a version", say so in the report, and put a
  content version in the link, so that the app can say when a friend's link comes from another
  version. (b) Freeze a list of verbs for each level, versioned, so that an import leaves
  challenges alone. (c) Put the five questions in the link.

**Answered (Josh, 2026-11-27): (a), and (a).** A challenge is taken from its first answer, and
leaving the app during one counts as quitting it.

<a id="d12"></a>
**D12. Should a choice question's English show before the choice?** ([L14](#l14))

- (a) After it, with the reason.
- (b) As now.

**Answered (Josh, 2026-11-27): (a).**

<a id="d13"></a>
**D13. Does leaving the app pause the Speed Round?** ([L15](#l15))

- (a) No. The minute is a minute.
- (b) Yes, as now, with the clock measured in time rather than ticks.

**Answered (Josh, 2026-11-27): (a).**

<a id="d14"></a>
**D14. Three rulings under Decision 5.** ([P1](#p1), [P3](#p3), [P4](#p4))

- **An ablaut group's key.** (a) No quiz or share signal names an ablaut group. It sends the
  class, `ablautGroup`, and the three fixed lists keep their keys. (b) Only the 18 one-verb
  groups are withheld. (c) Keep the keys, and say in the docs and the policy that a group's name
  is sent.
- **A record session's rounds.** (a) One `completeQuiz` for a Review or My Mistakes session, at
  its first round. (b) Accept "more than ten" as coarse enough, and correct the staged sentence.
- **`speedRound` and `ablautMixed`.** Extend the ruling of 2026-11-15 on `mistakes` and
  `quizCorrection` to these two, as surfaces, and record it? Or stop sending them?

**Answered (Josh, 2026-11-27): (a), (a), and yes, they are surfaces.** The first answer covers
`startQuiz` and `tapShareCollection`. It was not asked of `viewCollection`, which keeps an
ablaut group's key outside a correction, as the browse plan decided. **Extended (Josh,
2026-11-29):** the second answer covers a later round's `quitQuiz` and `abandonQuiz` too, which
say as much as its `completeQuiz`. **And for a view (2026-11-29, Phase 10):** Josh left
`viewCollection`'s one-verb groups to the session's judgment, and the session applied (b) there:
a view of a group of one verb sends `ablautGroup`, and a group of several keeps its key.

<a id="d15"></a>
**D15. Two rulings on a shared practice set.** ([C8](#c8), [C9](#c9))

- **What a shared My Verbs carries.** (a) The starred verbs alone. (b) As now, with the menu
  saying how many verbs go and how many were left out.
- **The cap.** A list of 30 makes a code a classroom can scan. A list of 100 does not. Which
  matters more for a QR code, and should a link, which has no such limit, keep 100?

**Answered (Josh, 2026-11-27): (a), and 30 verbs for a QR code, 100 for a link.** The QR screen
says so when the list is longer than its code carries.

## How to Work This Plan

**Choosing a phase.** Take the lowest-numbered phase that is not done and whose dependencies
are done. Each phase names its dependencies. If a phase proves
too large for one session, split it, say so in its row, and leave the remainder "Partly done".

**Find code by name.** Every finding gives a type and a function with its line. The line is that
of `8f0c3db`.

**A finding labelled Suspected or Reviewer is not yet a fact.** Confirm it in the code, or by
running something, before fixing it. If it turns out not to be real, say so under the finding and
in **How it differed**, and move on.

**Ask Josh rather than guess.** His answers of 2026-11-27 are under Decisions for Josh, and each
phase restates the ones it builds. Where an answer does not settle a question that comes up,
ask him before building the part that depends on it, and record his answer and its date in
**How it differed** and under the decision above.

**What this plan leaves to you.** The phases say what to fix and what must hold afterward. Each
finding suggests a fix, and a better one is welcome. Record in **How it differed** anything that
departs from the phase as written. A later session relies on that note more than on the phase
text.

**Every phase finishes the same way.**

1. Each fix gets a test that fails without it, following
   [`KonjugierenTests/CLAUDE.md`](../KonjugierenTests/CLAUDE.md). Run the new test against the old
   code first and see it fail. Where a property is guaranteed by construction, test it over many
   seeds or on a pool small enough that chance cannot pass it ([T3](#t3) is what happens
   otherwise). Inject dates, and do not read the wall clock.
2. Build and run the suite with the `ios-build-verify` skill, as `CLAUDE.md` describes. The
   scheme's test action runs in English since Phase 14, so no language flag is needed.
   **Read the run's test count, not only its exit status.** The baseline at `8f0c3db` is
   1,062 tests in 107 suites, the two skipped harnesses among them.
3. Run `swiftlint` from the repo root. The tree stays at zero violations.
4. For a change a learner can see, launch the app and look, on the Konjugieren iPhone 17 in
   German and in English and on the Konjugieren iPad Pro 11, as `CLAUDE.md` § Konjugieren's own
   simulators describes. The quiz's `KONJUGIEREN_QUIZ_FIXTURE` default gives fixed questions.
   Remove the default afterward. Say in **How it differed** what was tried on each device.
5. Localize any new string in English and German, following `CLAUDE.md`'s rules for
   `Localizable.xcstrings`. A new state needs a VoiceOver announcement a learner can act on
   ([`docs/voiceover.md`](../docs/voiceover.md)).
6. A change to a signal, a parameter, or a value is staged in
   [`docs/privacy_policy_pending.md`](../docs/privacy_policy_pending.md) in both languages and
   reflected in [`docs/feature_architecture.md`](../docs/feature_architecture.md) § Analytics.
   No signal may carry an answer, a score, an accuracy, or a verb.
7. Update [`docs/project_structure.md`](../docs/project_structure.md) for new, renamed, or
   repurposed files, correct any other doc the fix makes untrue, and run
   `python3 scripts/check_docs.py`. A task left for release time goes in
   [`docs/release.md`](../docs/release.md).
8. Under each finding fixed, in this file, add a line saying it was fixed on `main`, with the
   date and the phase, and how if not as suggested. Fill in the Status row with "Awaiting Josh",
   write **How it differed**, and append a journal entry to `docs/blog_notes.md`.
9. **Stop before git.** Do not run `git add`, `git commit`, or `git push`. Tell Josh what
   changed and how to try it: which screens to open, and what to type or tap. When he says he
   has tried it and to commit, commit and push to `main`, set the row to "Done", and record the
   hash in the Commit cell with a one-line follow-up commit, since a commit cannot contain its
   own hash. This holds for every phase and the Closing (Josh, 2026-11-27).

**A probe is not a test.** A temporary suite that prints what the code does is a good way to
confirm a finding. Delete it before the phase's final run, since it changes the test count that
`check_docs.py` compares with `README.md`.

**No release before 2027.** Everything accumulates on `main`. Nothing here has reached a
learner, so no stored format needs a migration unless the code already promises one.

**Konjugieren only.** Do not port a fix to Conjuguer or Conjugar. The Closing lists what would
carry over.

## Decisions Already Made

These bound the fixes. Each is Josh's, with its date, from the pedagogy plan and the browse
fixes.

- **Practice, not examination** (Decision 2). Where a choice between the two arises, choose
  practice.
- **No signal carries an answer, a score, an accuracy, or a verb** (Decision 5). `mistakes` and
  `quizCorrection` are surfaces and stay (2026-11-15).
- **A right second attempt and a right re-ask earn half points** (T1.6, 2026-11-13). No fix here
  changes points.
- **Re-ask once, not until correct** (T3.1).
- **Every class of diagnosis prompts a repair**, and one line serves the prompt and the
  correction (2026-11-14). [D3](#d3) asks what the repair does to the record, not whether to
  prompt.
- **Levels are chosen, not earned**, and what was opened does not shape the default quiz (T2.4).
- **A challenge is taken once**, and it asks no re-ask (2026-11-15).
- **The Speed Round records nothing in the practice record** (2026-11-13, 2026-11-15).
- **Recognition and choice answers move neither the record nor the error history**
  (2026-11-15).
- **Reset Practice keeps the challenge results** and clears the error history and first opens
  (2026-11-14, 2026-11-25).
- **No "principal parts" label**, in the interface or in a code name.

Josh's fifteen answers of 2026-11-27 are under [Decisions for Josh](#decisions-for-josh). Three
of them replace an earlier ruling: [D6](#d6) the review card's, [D7](#d7) the lookup's, and
[D10](#d10) the due items' place in a default quiz's first round.

Defaults this plan chose without asking, because the review left one reasonable course. Josh may
overrule any of them:

- **[L4](#l4).** An edit inside the letters the conjugator marks irregular is not a slip. The
  cell check takes the spellings grading takes.
- **[L10](#l10).** A custom quiz relaxes a restriction only for a conjugationgroup the learner
  chose.
- **[L21](#l21).** The frame's own word, typed into the blank, is forgiven, as a pronoun is in a
  finite cell.
- **[C3](#c3).** A daily session counts for the day it began.
- **[T7](#t7).** The scheme's test action runs in English.

## Phase 1: A Slip Is a Typing Slip

**Findings:** [L4](#l4) except its ending rules, [L20](#l20), [L21](#l21), [S4](#s4).
**Depends on:** nothing. **Decisions:** none.

- One function returns a cell's lenient spellings: every region, both clauses,
  `StandardVariants`, and digraphs. `Quiz.makeQuizItem`, the cell check that `QuizItem.isSlip`
  and `AnswerDiagnoser` use, and `AnswerDiagnoser.cell(of:)` call it. `Verb.conjugations(matching:)`
  keeps its strict behavior for search, which names cells of the conjugator's own tables.
- `QuizItem.isSlip` refuses an edit that falls inside the letters the conjugator writes in
  capitals for the asked cell, and counts `AnswerSlip.minimumLetterCount` on the conjugation's
  own spelling.
- `QuizItem.difference(from:)` does not mark a digraph or ss that grading accepts.
- `AnswerFrame.answer(filling:)` drops a blank's last word when it is the word that follows the
  blank, and `AnswerSpelling.normalized` strips a trailing "!" or ".".
- Name the umlaut maps in one place, and compute a wrong answer's diagnosis once in
  `Quiz.submitAnswer`.

**Done when** tests pin, each failing on the old code: "sung", "gesangen", "gehelfen", "kame",
and "geschreiben" are not slips, and "sanf" and "komst" still are; "faehrt" for du fährst and
"laeuft" for du läufst get the diagnosis "fährt" and "läuft" get; "stünden" and "kämt" are not
slips; "neh" for näh is not a slip; "faehrts" has neither its a nor its e marked; "gehen Sie" in
a Sie Imperativ's blank and "komm!" are right. `AnswerSlipTests`, `AnswerDiagnosisTests`,
`AnswerDifferenceTests`, and `AnswerFrameTests` pass, with any changed expectation explained.

**How it differed:**

- **The shape of the one function.** `AnswerSpelling.cellSpellings(of:conjugationgroup:clauses:auxiliary:withVariants:)`
  returns a cell's spellings in mixed case, before digraphs. `AnswerSpelling.gradedSpellings(of:)`
  adds the digraphs and lowercases. Mixed case is kept because the slip check reads the
  capitals, so `QuizItem` gained `standardSpellings` (mixed case), its init takes that in place of
  `acceptableAnswers`, and `acceptableAnswers` is derived from it. The cell check is
  `Verb.conjugations(matching:spelling: .graded)`; search keeps the `.conjugator` default.
  `AnswerDiagnoser.cell(of:)` now includes `StandardVariants` as well.
- **The capital rule reaches further than the plan said.** It also governs the missing-umlaut
  path, so kame for kÄme is no slip, while ubernehme still is. An insertion counts as inside the
  capitals only when it falls between two of them, so verstandx for verstAND stays a slip.
- **Two changed expectations in `AnswerSlipTests`.** fahrst for du fährst and weis for ich weiß
  moved from `aSlipEarnsAnotherAttempt` to `notASlip`. fahrst still earns its second try, through
  the weak-conjugation diagnosis, which comes first; the learner sees no change. weis now goes
  straight to the correction, because the conjugator writes wissen's stem wEIẞ, ß included. That
  follows the rule as written. **Josh may overrule it**, for instance by forgiving s or ss for a
  marked ß as spelling.
- **[L20](#l20) in the alignment, not by rewriting the answer.** `AnswerDifference.between` gives
  a digraph or ss in the answer, against its umlaut or ß, a cost of nothing, and a ß against a
  Swiss ss the same. The correction keeps showing what the learner typed. `difference(from:)`
  picks its target by the same cost (`AnswerDifference.distance`).
- **[L21](#l21) both ways.** A blank's first word that repeats the frame word before it is
  dropped too. Trailing punctuation is stripped by a new `AnswerSpelling.spaced`, which
  `normalized` and `difference(from:)` share, so the pronoun-offset arithmetic in `difference`
  stays aligned.
- **`Umlaut.swift` joined `ConjugationMapTool`'s membership list** in `project.pbxproj`, since
  `Verb`'s fold reads it. The first build failed without it.
- **Tests.** 43 new expectations failed on the old code. The full run passed with 1,068 tests in
  108 suites, in English (`-testLanguage en`). SwiftLint: 0 violations. `check_docs.py`: 0
  problems, with README's test count raised from 1,063 to 1,068.
- **Devices.** Konjugieren iPhone 17, English, `KONJUGIEREN_QUIZ_FIXTURE slips`: fahrst gets "That is
  a weak verb's conjugation, and fahren is strong. Try once more."; faehrts then marks only the t
  and s; komst gets "Almost! Try once more."; weis and sung go straight to the correction, which
  VoiceOver reads as "Letters that differ: a" for sung. The same in German for fahrst and faehrts.
  Konjugieren iPad Pro 11, English: fahrst and faehrts as on the iPhone. `tap_id.sh` and
  `tap_label.sh` failed on the iPad with an AXe decoding error, so it was driven by coordinates.
  The fixture default and the app-level `AppleLanguages` were deleted from both devices afterward,
  and the iPad was shut down. The frame fixes were checked by tests only.

## Phase 2: Diagnoses That Are True

**Findings:** [L8](#l8), and [L4](#l4)'s ending rules. **Depends on:** Phase 1.
**Decisions:** [D4](#d4), [D8](#d8), both answered. Two things still come to Josh during the
phase: the Duden list, and three new lines.

- `AnswerDiagnoser.weakConjugation()` returns nothing when the weak cell is itself a cell of the
  reading, so that `otherCell()` names it.
- The mixed line says the stem changes only where the asked cell's stem does.
- `otherCell()` prefers a conjugationgroup whose matching persons include the asked person.
- **The ending rules ([D4](#d4)).** Two new classes of diagnosis, each an exact construction as
  `weakConjugation()` is: the asked cell conjugated without its epenthetic e (arbeitst), and
  without the s-stem's reduction (reisst). They are checked before the slip and prompt a repair.
  Draft a line for each in English and German and bring them to Josh.
- **hauen and backen ([D8](#d8)).** A third new line, for a mixed reading whose asked cell
  differs from the weak one only in the participle's ending. Bring it to Josh with the other
  two.
- **The doublets ([D8](#d8)).** Read Duden's entries for weben, saugen, and glimmen, and for a
  weak doublet's Konjunktiv II, the row the variant audit left open. Write the list beside
  [`pedagogy_phase1_variant_audit.md`](pedagogy_phase1_variant_audit.md), bring it to Josh, and
  build only what he rules standard.

**Done when** tests pin: "könnte" for konnte is named the Präteritum Konjunktiv II, and the same
for müsste and dürfte; "solle" for ich soll is named the Konjunktiv I; "gehaut" and "gebackt" get
the new line and none that says the stem changes; "fahre" for er führe is named the Konjunktiv I;
"arbeitst" and "reisst" get their lines and are not called slips; and webte, saugte, and glimmte
are graded as Josh ruled.

**How it differed:**

- **Two sittings.** The first was committed in `a46579b` with the doublets unbuilt. Josh then
  asked the session to finish using its own judgment, so the audit's recommendations became the
  rulings and the three lines ship as drafted.
- **The doublets.** The Duden list is
  [`pedagogy_phase2_doublet_audit.md`](pedagogy_phase2_doublet_audit.md), 14 rows. Duden's umlaut
  URLs return 404 and its digraph ones load (`gaeren`), which may be why the Phase 1 audit found no
  page for some verbs. weben, saugen, and glimmen have no Konjugation page, so their rows rest on
  the Rechtschreibung page's Beispiele line. Duden gives weben's weak conjugations unlabeled and
  wob as Swiss or elevated, so the verb page's wob is itself the defect, for a later session.
  Every row but S3 is built in `StandardVariants`. `Doublet` gained `hasKonjunktivII`, which
  gives a Konjunktiv II from the alternative Präteritum's stem with the same kind of ending, the
  strong one for hauen (hiebe). Derivatives share, apart from hauen's. Of the new acceptances,
  16 of 17 failed on the old code, as did the three diagnosis expectations that webte, saugte,
  and glimmte get no line. aufsaugen's "saugte auf" already passed, since the corpus has
  aufsaugen as weak. The full run then passed with 1,072 tests in 108 suites.
- **Three new lines, English and German**, shipped as drafted. Drafted without the right answer in them, since
  each also serves as the second-attempt prompt. That is why the hauen line drops D8's ": gehauen".
  - `Diagnosis.participleEndsInEn`: "With hauen, the participle ends in -en." / "Bei hauen endet
    das Partizip auf -en."
  - `Diagnosis.epentheticE`: "With arbeiten, the ending begins with an e." / "Bei arbeiten beginnt
    die Endung mit e."
  - `Diagnosis.sibilantSecondSingular`: "With reisen, du adds only -t, since the stem already ends
    in an s sound." / "Bei reisen hängt die du-Form nur -t an, denn der Stamm endet schon auf einen
    s-Laut."
- **The ending rules are constructions in the conjugator, not string surgery.**
  `Conjugator.conjugate(reading:…omitting:)` takes an optional `Conjugator.EndingRule`
  (`.epentheticE`, `.sibilantSecondSingular`), threaded through the simple, compound, participle,
  and Imperativ paths. Its default is nil, so the oracle's output is unchanged. The epenthetic class
  reaches every cell the rule does: du and er arbeitest, the weak Präteritum and participle, the
  weak du Imperativ (arbeit), atmet, and the strong ihr fandet. The s-stem class is limited to the
  Präsens's du, since the strong Präteritum's du has lasest beside last, which would make "du adds
  only -t" untrue. Neither class uses `StandardVariants`, which are built on right conjugations.
- **"The stem changes" is read from the conjugator's capitals.** A mixed verb's line says so only
  when the asked cell's verb word (the participle of a compound) has a capital outside a final
  EN. hauen's and backen's participle overrides are written gehauEN and gebackEN, so they get the
  new line. A mixed cell with no capitals gets no line, though none was found. salzen's gesalzEN
  never reaches the line, since E3 accepts gesalzt.
- **Stepping aside for a real cell** applies to the weak and the ending checks alike, through
  one `isOwnCell`. It reaches further than L8 named: fahrt for er fährt, which is also ihr's, now
  gets "That is the conjugation for ihr." rather than the weak-verb line, which changes one
  expectation in `AnswerDiagnosisTests`. **Josh may overrule it**, for instance by stepping aside
  only for a cell of another conjugationgroup, which would keep the weak line for fahrt.
- **`QuizItem.isSlip` refuses an answer a diagnosis names.** In the quiz a diagnosis was already
  checked first, so the learner saw the line either way. The guard makes "not a slip" true
  wherever `isSlip` is read, which Phase 3's record rule will rely on.
- **The diagnoses fixture** gained hauen's participle, arbeiten's and reisen's du, and können's
  ich Präteritum (könnte).
- **Tests.** 22 new expectations in `AnswerDiagnosisTests.aDiagnosableErrorIsNamed`, 3 line
  checks, 2 undiagnosable variants (fandst, find), the new `anEndingRuleIsADiagnosisNotASlip`,
  and arbeitst and reisst in `AnswerSlipTests.notASlip`. Against the old logic, run with the new
  cases present so that it compiled, 21 of the 22 and all four slip assertions failed. The one
  that passed, könnst for kannst, guards the mixed line where the stem does change. The full run
  passed with 1,069 tests in 108 suites, in English. SwiftLint: 0 violations. `check_docs.py`: 0
  problems, with README's count raised to 1,069.
- **Devices.** Konjugieren iPhone 17, `KONJUGIEREN_QUIZ_FIXTURE diagnoses`, with the four new
  questions moved to the front for the session and the order restored afterward. In English,
  gehaut, arbeitst, reisst, and könnte each drew their line and "Try once more.", and each repair
  earned half points. In German, each drew its German line. Konjugieren iPad Pro 11, English:
  gehaut drew the hauen line. AXe then dropped letters while typing on the iPad (arbeitest arrived
  as arbeit), so the iPad was not driven further. The fixture default and `AppleLanguages` were
  deleted from both devices, and the iPad was shut down.

## Phase 3: What an Answer Does to the Record

**Findings:** [L2](#l2), [L3](#l3), [L5](#l5), [C6](#c6). **Depends on:** Phase 1, which decides
what a slip is. It does not wait for Phase 2: a diagnosis class added later takes the
diagnosis's row below without further work. **Decisions:** [D2](#d2), [D3](#d3), [D5](#d5), all
answered.

- Thread `Quiz`'s injected clock to every read and write of the record first: `recordPractice`,
  the default round's due items, a record session's items, `canContinue`, `startDate`, the last
  result's date, and the error history's timestamp. The tests below need it.
- `PracticeRecord.recordAnswer` learns what kind of answer it records. What each does:

  | Answer | The box | `lastAnswerWasRight` |
  |---|---|---|
  | Right at the first attempt | Up when due, as now | True, which takes a miss off My Mistakes |
  | Wrong | Back to the first, as now | False |
  | A slip's right repair | Up when due, as now | Left as it was ([D2](#d2)) |
  | A diagnosis's right repair | Back to the first ([D3](#d3)) | False ([D3](#d3)) |
  | A right re-ask | Unchanged, as now, since the item is not due | Left as it was ([D2](#d2)) |

  A re-ask's own second attempt follows the re-ask's row when it is right. The half points are
  untouched throughout.
- `PracticeItem.exercised(by:of:readingIndex:)` says, with the item, whether a right answer on
  that cell may raise it ([D5](#d5)). A wrong answer on any cell of the stem still sends the
  item back. A right one raises it only on a cell that shows what the key conjugation shows.
  The rule should come from the conjugator, by comparing the cell's stem with the infinitive's
  and by whether the cell carries the auxiliary, and not from a list of persons.
- A right answer on a cell that may not raise the item still counts as a right first answer for
  My Mistakes.
- `QuizErrorHistory` is not covered by [D3](#d3). Leave it recording only a wrong final answer,
  and tell Josh so at the hand-over.
- Correct `recordPractice`'s comment.

**Done when** tests pin, with injected dates: a miss, then a right re-ask, leaves the item in My
Mistakes, and a right first answer on it in a later round takes it off; the same for a miss
whose re-ask is the round's last question; "gehte" then "ging" leaves the item in the first box
and in My Mistakes, with 5 points; a slip's repair raises a due item and does not clear a miss;
"wir fahren" right twice, three days apart, does not master fährt, and "er fährt" right twice
does; "geblieben" twice does not master the Perfekt item, and "ist geblieben" twice does; a
wrong "wir fahren" sends fährt back; a miss on day 0 is due in day 1's daily session.
`aShortReviewAsksWhatIsDueAndDoesNotContinue` no longer depends on the hour of the run.

**How it differed:**

- **The answer's kind.** `PracticeRecord.Answer` has five cases: `.right`, `.wrong`,
  `.repairedSlip`, `.repairedDiagnosis`, and `.rightReask`. `QuizItem.practiceAnswer` reads it from
  the question's state, a re-ask first, so a re-ask's repaired second attempt counts as the re-ask.
  `recordAnswer(_:answer:at:canRaise:calendar:)` replaces `recordAnswer(_:isCorrect:…)`, and the 64
  test calls were converted mechanically (`isCorrect: true` to `answer: .right`). No existing test
  depended on the old rules: the suite passed unchanged before the new tests were added.
- **D5's rule lives in a new `PracticeExercise`**, not in `exercised(by:of:readingIndex:)`'s return
  value. `exercised` is called for keys alone (Ten More's exclusions, the Speed Round's previous
  item, 17 test sites), and none of those needs a conjugation computed. `PracticeStore.recordAnswer`
  is the one caller of `PracticeExercise`, so the rule cannot be left out of a recording.
- **The Präsens rule reads capitals on the cell's first word**, since an Imperativ's Sie is a
  capital too. A probe over 20 verbs confirmed it: fahren raises on fährst and fährt only, geben's
  gib raises, kommen, gehen, bleiben, bringen, and tun raise on every Präsens cell, the modals only
  on their singular, and sein on every cell but the plural Imperativ and seiend. **One oddity for
  Josh:** the conjugator writes werden's ihr werdet as werdEt, so it raises wird. The rule as
  written says so; a special case was not added.
- **A cell that cannot raise, on an item not yet in the record,** enters it in the first box due
  tomorrow, as a lookup does, rather than due at once, which `ReviewSchedule.new` would have left.
  A right re-ask on an absent item does the same, though a re-ask always follows a recorded miss.
- **C6 reached two more reads than the list:** the quit's `duration` and `LastQuizResult`'s date.
  `startDate` is now set from `now()` in `init`. `PracticeStore.recordAnswer` has no default date.
- **The My Mistakes empty line was untrue** after D2, since a right re-ask no longer clears a miss.
  It now reads "A question you miss in a quiz waits here until you answer it right at the first try
  in another round." / "… bis du sie in einer anderen Runde beim ersten Versuch richtig
  beantwortest." A right first answer on the same item later in the same round also clears it,
  which "another round" understates. **Josh may reword it.**
- **`QuizErrorHistory` is unchanged**, as the phase said: a repaired diagnosis does not reach it,
  so the Tutor does not see gehte when the learner then wrote ging.
- **Tests.** `PracticeAnswerTests` (13) pins each row of the table, the raise rule over 21 cells,
  and mastery: wir fahren twice, wir fahren then the Imperativ fahrt, and a bare geblieben twice
  do not master; er fährt and ist geblieben twice do; a wrong wir fahren sends a mastered fährt
  back. Nested in `QuizTests`, `AnswerRecordTests` (4) drives real Review and My Mistakes sessions
  on injected days: a miss and its right re-ask, as the round's first question and its last,
  leaving the item on My Mistakes until a later session answers it right; gehte then ging (5
  points, box 0, on the list); a slip's repair (bliep for blieb) raising a due item and keeping
  its miss; and a miss on day 0 due on day 1 and asked by day 1's daily session.
  `aShortReviewAsksWhatIsDueAndDoesNotContinue` now runs on a fixed day. Against the old logic,
  emulated behind the new API (any answer but `.wrong` counted right, `canRaise` ignored, the
  record written on the wall clock), 11 of the 17 new tests and the short Review failed. The six
  that passed guard unchanged behavior: a right first answer, a wrong one, a slip's repair on an
  item not missed, a wrong answer on a non-raising cell, a wrong wir fahren sending fährt back, and
  the raise table, which has no old equivalent. The full run passed with 1,089 tests in 110 suites, in English. SwiftLint: 0
  violations. `check_docs.py`: 0 problems, with README's count raised to 1,089 and its "seventy
  files" and "14,000+ lines" corrected to seventy-two and 16,000+.
- **Devices.** Konjugieren iPhone 17, freshly reinstalled, English, `KONJUGIEREN_QUIZ_FIXTURE
  diagnoses`: xyz for hängen's ich hing, two right, "habe gegangen" drew "With gehen, the auxiliary
  is sein, not haben. Try once more." and "bin gegangen" earned half points, then the re-ask's hing
  was right; on quitting, My Mistakes said "2 questions you last missed" (the old code would have
  said none). Without the fixture, My Mistakes asked er hing and er ist gegangen, both answered
  right, and the row showed the new empty line, in English and then in German, where it wraps in
  four lines. Konjugieren iPad Pro 11, English: the hub's My Mistakes row renders (it holds two
  misses from earlier phases' checks). The fixture and `AppleLanguages` were deleted, and the iPad
  was shut down.

## Phase 4: Lookups and the Review Card

**Findings:** [L6](#l6), [L7](#l7), [L19](#l19), [P9](#p9), and from [G4](#g4) the schedule's
comment and Mastery's intro. **Depends on:** nothing, though it edits `PracticeRecord` as Phase 3
does, so take them in order. **Decisions:** [D6](#d6), [D7](#d7), both answered.

- `PracticeStore.recordLookup` and `VerbVisitTracker.begin` take what they need by name (whether
  this visit reschedules, whether it is a return), not an `AnalyticsSource` to compare.
- **A lookup ([D7](#d7)).** Only a verb opened from search sends its key conjugations back to
  the first box. That is the search list's result, its guess, and Look Up a Verb: name the
  routes in one place and say which count as search. Every other route enters a verb's items if
  they are new and changes nothing else. The review card's open keeps its rule.
- **A reveal ([D6](#d6)).** It raises a due item to the second box at most. An item already
  there or above is rescheduled at its own box.
- **A dismissal ([D6](#d6)).** A card dismissed unrevealed is hidden for the day, and its items
  stay due. The card must not return the same day, so the day's dismissal needs remembering
  somewhere other than the items' due dates.
- **The Mastery page's verbs link to their pages again**, by a route that does not demote.
  Phase 20 of the pedagogy plan removed the links, and its note says where they were.
- Reword `ReviewSchedule`'s header and `Mastery.intro` (both languages) to say what the code now
  does. Correct `docs/feature_architecture.md` § The Review Card and § The Practice Record, and
  the Suppress Review Card and review-card strings if any of them states the old rules.

**Done when** tests pin: a verb in the fourth box keeps its box when opened from a correction,
My Verbs, a related verb, a collection, the widget, Spotlight, and a link, and returns to the
first when opened from search; a correction's link leaves the two stems that were not missed
where they were; Test Me's right answers on a verb just opened from its page raise a due item;
a lookup and two reveals leave a verb in the second box, not mastered, and Ten Strong at 0; a
card dismissed unrevealed leaves today's Review count unchanged and does not return that day;
the Mastery page opens a verb's page without demoting it.

**How it differed:**

- **The routes live in `LookupRoute.isSearch`**, a new file, as an exhaustive switch over
  `AnalyticsSource`. Search is `search`, `searchGuess`, and `lookup`. The plan asked for the routes
  named in one place, and P9 for behavior not to hang on a reporting value; the switch is the
  compromise. A deeplink carries only its `source` query item, so Look Up a Verb's page can be
  told from a widget's only by that value, and a separate flag would have meant a new deeplink
  parameter. What the switch buys is that a new, renamed, or split value cannot compile until it
  is placed. `VerbView` passes `LookupRoute.isSearch(source)` to `VerbVisitTracker` as
  `reschedules`, and the tracker passes it on, so neither compares sources. **The verb list with
  its field empty (`browse`) and the recents (`recent`) do not count as search.** D7 named the
  search list's results, and these are the same list without a query; Josh may want `recent`
  counted, since tapping a recent verb is closer to "I had to look this up" than browsing is.
- **The review card's open and every other route now share one rule**: enter new items, move
  nothing recorded. The old `reschedules: false` was already that, so the card's rule is kept by
  construction rather than as an exception.
- **A new item still enters due tomorrow**, as before, not due at once. So Test Me on a verb never
  practiced, right after opening its page, raises nothing: the page was just read. Test Me does
  raise an item that was due when the page opened, which is what the Done-when asks.
- **The dismissal day** is a `Date` under `reviewCardDismissal` in the App Group's defaults,
  beside the record rather than in it, through `PracticeStore.dismissCard(at:)`. `cardOffer(at:)`
  returns nothing on that calendar day, so the hiding covers a relaunch and every caller, and the
  card's host needed no rule of its own. A dismissal hides every card for the day, not only that
  verb's: "the card must not return the same day" read as the card, and offering the next verb
  at once would undo the dismissal. A revealed card's dismissal records nothing, as before. Reset
  Practice forgets the day. `PracticeRecord.snooze`, `ReviewSchedule.snoozed`, and
  `PracticeStore.snooze` are gone.
- **A reveal reports no achievement.** `ReviewCardHost` lost its `reportAchievements` closure,
  since no reveal can reach the third box; it gained an injected `now` for the tests.
- **The Mastery page's rows** push a `VerbDestination` with a new `mastery` source through the
  Quiz tab's `verbPagePush`, carrying an empty `MarkedConjugations` for the row's reading, so
  fahren's second row opens fahren's second reading and nothing is marked. The infinitive and
  gloss are separate VoiceOver buttons, the verb-row pattern in `docs/voiceover.md`. Opening a
  verb never practiced turns its marks from "Not yet practiced" to "Learning", as any first open
  does. The `mastery` value is staged in `privacy_policy_pending.md` with no line changed, as
  `reviewCard` was. That section also notes, for Phase 10's P6, the dismissal day kept on the
  device.
- **Strings.** `Mastery.intro`: "An item is mastered after two right answers some days apart,
  and revealing it on a review card can stand in for the first. A wrong answer, or opening the
  verb from a search, starts it over." / "Beherrscht ist, was du zweimal im Abstand einiger Tage
  richtig beantwortet hast; das Aufdecken auf einer Wiederholungskarte kann die erste Antwort
  ersetzen. Nach einer falschen Antwort, oder wenn du das Verb über die Suche öffnest, beginnt es
  von vorn." **Beyond the phase:** `SpeedRound.locked` repeated G4's "a week or more away", and now
  reads "…, as the Mastery page counts them." / "…, wie sie die Seite „Lernstand“ zählt." The
  review-card and Suppress Review Card strings stated no old rule and are unchanged.
  `docs/game_center_setup.md`'s four pattern-achievement descriptions still say "a week or more
  away"; they are App Store Connect copy and were left for Josh. **Josh may reword any of these.**
- **Tests.** `LookupRouteTests` (new, 22 cases) drives every open through `VerbVisitTracker`:
  only search's three routes count; fahren in the fourth box keeps it from 15 other routes, the
  Mastery page's among them, and returns to the first from each of the three; a new verb enters
  the first box from the widget; a miss of fuhr then the correction's link leaves fährt and ist
  gefahren in the fourth box; and a due fährt, opened from My Verbs, is raised by a right answer.
  fahren has two strong readings, so a lookup enters six items and the tests check reading 0's
  boxes rather than full mastery. `ReviewCardHostTests` gained a dismissal that leaves all six due
  items due and hides the card across a reopening until the next day, a revealed card's dismissal
  hiding nothing, and a lookup and two reveals leaving singen in the second box, not mastered, and
  Ten Strong at 0. `PracticeRecordTests` and `ReviewScheduleTests` replace their snooze tests with
  the reveal's limits (box 0, 1, 2, and 4) and the dismissal across a relaunch. Against the old
  rules emulated behind the new API (every source but `reviewCard` rescheduling, a reveal moving
  up a box), 8 test functions failed with 41 issues. With the dismissal then disabled, both
  dismissal tests failed. The first attempt to disable it passed by accident: a `return` on its
  own line before `cardDismissal = date` parsed as `return cardDismissal = date`, which Swift
  accepts in a `Void` function, so it disabled nothing. The full run passed with
  1,097 tests in 111 suites, in English. SwiftLint: 0 violations. `check_docs.py`: 0 problems,
  with README's count raised to 1,097 and its files to seventy-three.
- **Devices.** Konjugieren iPhone 17, English: the Mastery page shows the new intro, and tapping
  sein's row opens sein's page; back on the page, sein reads Learning, and VoiceOver's tree has
  "sein" and "be" as buttons. In German, the intro wraps in six lines under Lernstand. With the
  record seeded with geben and sein overdue, the card offered geben; ✕, then a relaunch, showed no
  card, `reviewCardDismissal` held the day, every due date was unchanged, and the Quiz tab's Review
  row said "6 questions due for review" (the snooze would have left 3). The record was then
  restored from a backup, the dismissal key deleted, and `AppleLanguages` removed. Konjugieren iPad
  Pro 11, English: the Mastery page renders at its 680-point width, and a tap in the blank right
  side of geben's row opens geben's page. The iPad was shut down. `tap_id.sh` failed on the iPad
  with a decoding error (describe-ui returned an array, with the window shelf open), so it was
  driven by coordinates.

## Phase 5: Conjugations German Lacks

**Findings:** [L1](#l1). **Depends on:** nothing. **Decisions:** [D1](#d1), answered. Josh still
reviews the list of verbs.

- **What is excluded ([D1](#d1)).** The Imperativ of all six modals, wollen's included. For an
  impersonal verb, the first and second persons of every conjugationgroup and the whole
  Imperativ. The participles and the third persons stay.
- **The list.** Draft the impersonal verbs of the corpus, with the source for each, and bring
  the list to Josh before marking any. Some verbs are impersonal in one reading only, so the
  mark belongs on the reading. Start from the top 1,000, which is what three of the four levels
  ask.
- **The mark.** A new attribute on the reading in `Verbs.xml`, through its DTD and the parser,
  documented in [`docs/adding_verbs.md`](../docs/adding_verbs.md). The modals may take the same
  mark or a rule, whichever leaves one place that answers "does this reading have this cell".
- **The verb page is left alone ([D1](#d1)).** Its tables, the widget's verb, search's reverse
  lookup, and the conjugation map keep every cell the conjugator builds.
- Every draw refuses an excluded cell: `QuizDraw.questions` and `mixedQuestions`,
  `recordQuestions` (a due item whose cell the verb lacks is skipped), the Speed Round's draw, a
  custom quiz and a practice set (the Imperativ of the modals asks nothing, and the screen says
  why), the challenge, and the widget's question. Sentences and choice items are authored, so
  check that none asks an excluded cell.
- Name the Conjugation is the reverse direction. A prompt that is right only as an excluded cell
  should not be offered that cell as an answer. Say in the note what was done there.
- Correct `docs/feature_architecture.md`'s example of a practice set.

**Done when** a test draws 1,000 default rounds a level and finds no excluded cell, a custom
quiz of the Imperativ over the modals starts nothing and says so, and the challenge's draw over
60 days has none. The core guarantee still holds at Beginner: two core questions a round, the
modals' in the Präsens.

**How it differed:**

- **Two sittings.** The first was committed in `f7179a4` with the impersonal readings unmarked
  and the six modals marked `lk="i"`, which D1 settled. The draft list,
  [`pedagogy_phase5_impersonal_audit.md`](pedagogy_phase5_impersonal_audit.md), had 16 readings to
  mark in the top 1,000 and 34 beyond it, 26 borderline readings (18 leaning to mark, 8 to leave),
  and the verbs a source flags that are personal after all. **Josh ruled the same day: "A as
  drafted, B lean-mark yes, lean-leave no."** The second sitting marked those 68 readings and added
  three tests: the ruled readings are impersonal, the ruled personal ones (the split verbs' other
  readings, B's lean-leave half, and a few from C) are unmarked, and *regnet* is not accepted as
  regnen's ihr in Name the Conjugation. These three fail without the marks by construction. No
  existing test depended on an impersonal verb's first or second person. The full run passed with
  1,121 tests in 113 suites, 2 skipped, in English, and README's count was raised to match. The
  sweep (1,000 rounds a level, 60 challenge days) passed again with the marks in place.
- **The sources disagree, so the list is judgment with citations.** German Wiktionary's
  `unpersönlich=ja`, and its "—" for ich, du, and the Imperativ, were fetched for all 3,572 verbs.
  They miss gelingen, passieren, and stattfinden, and the dashes also catch verbs used only in the
  infinitive (rechtschreiben, autostoppen). Duden labels nothing *unpersönlich* and prints
  *geling[e]!*. kaikki tags single senses of personal verbs (*es gibt*). Each row of the list names
  the sources that support it and an example.
- **L1 overstated the impersonal column.** schneien, misslingen, and glücken are not in the corpus.
- **The mark is one attribute with two values**, `lk="i"` (no Imperativ) and `lk="p"` (impersonal:
  no first or second person, no Imperativ), parsed into `DefectiveCells` on `Reading`.
  `Reading.has(_:)` is the one place that answers. The enum lives in `Reading.swift` rather than a
  file of its own, since `ConjugationMapTool` compiles `Reading.swift` by an explicit membership
  list. The modals take the mark rather than a rule in code, so that the answer has one source.
- **The draw's first version was twice as slow.** Candidates had been cached per `QuizVerbs`, so a
  pool's kinds shared about three passes over the band. Keying the cache by the kind's cells made
  every kind its own pass, and a debug-build round went from about 50 ms to 110. The cache is now
  keyed by the defects a kind refuses (`QuizDraw.Admission`), which is all a kind's cells decide,
  so a pool shares a few passes again (about 68 ms a round while the suite runs in parallel).
- **What each draw does.** A reading joins a kind only when it has one of the kind's cells, and
  the cell is chosen among those it has. `recordQuestions` skips a due item whose cell its verb
  lacks, and a pattern never picks a weak verb that lacks its cell. The Speed Round filters its
  cells and patterns the same way. Verb Essentials and ablaut practice ask er cells and needed
  nothing. Sentences and choice items ask no lacked cell, which two tests check.
- **Name the Conjugation:** a lacked cell is no longer a right answer. *wollt* is wollen's ihr
  Präsens, and choosing its Imperativ is now wrong. A prompt that is right only as a lacked cell
  cannot arise, since the prompts come from the default draw.
- **A custom quiz or practice set that asks nothing.** `QuizScope.asksAnything(level:)`, through
  `QuizDraw.asksAnything`, says whether the pool draw would find a question. The hub's Start is
  disabled and its hero says "None of these verbs has a conjugation in these conjugationgroups in
  German, so there is nothing to ask. The modal verbs, for instance, have no Imperativ." / "Keines
  dieser Verben hat im Deutschen Konjugationen in diesen Conjugationgroups, also gibt es nichts
  abzufragen. Die Modalverben etwa haben keinen Imperativ." The practice set's sheet shows the
  line under its disabled Start. VoiceOver reads it as Start's hint on both. **Josh may reword
  it.** No signal changed: a quiz that asks nothing never sent `startQuiz`.
- **`CustomQuizTests.startQuizNamesTheCustomSource`** used the modals' Imperativ as its example
  and now uses their Präteritum. The doc example in `feature_architecture.md` and
  `URLExtension.swift`'s comment changed the same way.
- **Tests.** `DefectiveCellsTests` (19) and `DefectiveCellsQuizTests` (2, nested in `QuizTests`).
  A thousand default rounds a level take minutes in a debug build, so an ordinary run draws 25 a
  level and 10 challenge days, and `TEST_RUNNER_KONJUGIEREN_DRAW_SWEEP=1` asks for the Done-when's
  1,000 rounds and 60 days. The sweep passed once this session (223 s and 63 s). Two small pools,
  the modals with sein at Beginner and an impersonal verb with machen at Advanced, draw 1,000
  rounds every run, where chance cannot pass. With `DefectiveCells.lacks` made to return false,
  which emulates the old code everywhere, 17 of the 21 tests failed; the four that passed guard
  unchanged things (an unmarked reading, the parser, the authored content, the verb page). **The
  first emulation found a hole:** the sweep tests judged each question with `Reading.has`, the
  predicate being neutralized, so they passed. They now judge by D1 written out in the test. The
  full run passed with 1,118 tests in 113 suites, 2 skipped, in English. SwiftLint: 0 violations.
  `check_docs.py`: 0 problems, with README's count raised to 1,118 and its files to seventy-four.
- **Devices.** Konjugieren iPhone 17, English: the Custom segment with the Imperativ and the Modal
  Verbs chosen in the editor shows the line, Start is disabled, and its accessibility hint is the
  line. The link `quiz/set?groups=imperativ&verbs=modals` opens a practice set with Start disabled
  and the line beneath it. German: the hub's line wraps in four lines. Konjugieren iPad Pro 11,
  English: the practice set from the link, the line in three lines. A `customQuiz` value written
  into the defaults before launch was not picked up, so the editor was driven instead. The custom
  quiz and `AppleLanguages` were deleted from the iPhone afterward, and the iPad was shut down.

## Phase 6: The Draw

**Findings:** [L9](#l9), [L10](#l10), [L11](#l11), [L16](#l16), [T1](#t1), and from [S5](#s5)
one answer to "would this level ask it". **Depends on:** Phase 5, which edits the same draw.
**Decisions:** [D9](#d9), [D10](#d10), both answered.

- A custom quiz relaxes a restriction only for a chosen conjugationgroup.
- **Distinct questions ([D9](#d9)).** A round's questions are distinct in verb, cell, and
  reading. Ten More avoids the session's earlier questions while unasked ones remain, and is not
  offered once the scope has none left. A scope with fewer than ten distinct questions gets a
  shorter round. The results, the progress dots, and the Live Activity already cope with a short
  Review.
- **A short round and the signals.** `completeQuiz`'s `questionCount` can then be below ten for
  a small scope. That says how small the scope is, not how the learner did, so it is within
  Decision 5. It is a new value all the same: stage it in
  `docs/privacy_policy_pending.md` and `docs/feature_architecture.md` § Analytics.
- **The mix is of the whole round ([D10](#d10)).** Draw ten slots with their roles and
  strengths, then let the choice question and, in Ten More, the due items take slots that match
  their role and strength where they can, counting the choice's verb as strong or weak. Extract
  the default round's composition into one pure function in `QuizDraw` that tests can call.
- **Due items join from Ten More on ([D10](#d10)).** A default quiz's first round has none, so
  that every ranked round is its level's own mix. This narrows the ruling of 2026-11-13. Correct
  the comments that give that ruling's reason, `docs/feature_architecture.md`, and the report's
  "Built on `main`" paragraph for Phase 11, which says each round of ten asks up to three.
- **The choice question keeps its ten points ([D10](#d10)).** Nothing changes there.
- One `QuizLevel` function answers whether the level asks a cell of a verb's reading, with and
  without the band, and `recordQuestions`, `GapSentence.isAskable(at:)`, and
  `Mastery.stems(askedAt:)` call it. Phase 8's reminder count will too.
- Rewrite the two tests of [T1](#t1) to assert what is guaranteed, over 40 or more seeds, and
  delete `aTenQuestionQuizMixesToo`.
- Correct `docs/pedagogy_research.md`'s paragraph on the mix.

**Done when** tests pin, over many seeds: singen's group as a custom quiz at Elementary asks no
Präteritum, and a chosen Präteritum Konjunktiv II over weak verbs still asks machte; no round of
any scope repeats a question; a one-verb group at Beginner asks nine questions and offers no Ten
More; Ten More over the modals collection asks none of round one's questions while others
remain; a round from `Quiz.start` has exactly five strong questions of ten at every level,
choice included, with at least two core and the level's prefixed-verb rule intact; a first round
with items due asks none of them, and its Ten More asks up to three.

**How it differed:**

- **The mix counts the joined questions before the roles, not after.** The phase asked for ten
  slots to be drawn and then the choice and due items to take matching ones. Counting them first
  is the same promise and has no case where a joined question finds no slot: `mixedQuestions`
  takes them as `joining`, and a core verb among them lowers the core slots needed, a rare
  derivative the rare ones, a strong reading the strong half. A weak choice therefore leaves five
  strong slots of nine, and a strong one four. `QuizDraw.defaultRound` is the pure function, and
  `Quiz.generateQuestions` calls it for the default quiz alone. A choice whose question is also due
  gives way to the due item. The daily session joins its due questions the same way.
- **"Where they can" has a limit with due items.** A core slot is always strong, since every core
  verb is strong or mixed. Three strong due items, the two core slots, and Elementary's Präteritum
  make six strong questions in a Ten More round. The first test run caught it at seed 28, through
  items an earlier test had left due in the shared record. The first round has no due items, so
  the ranked round's five strong of ten always hold. **Settled 2026-11-28** (Josh left it to the
  session's judgment): Ten More keeps its due items and asks the sixth strong question. Due items
  are the learner's own weak points, Decision 2 puts practice before examination, and Ten More is
  never ranked.
- **Distinct questions** (D9). `QuizDraw.questions` draws without replacement over
  `QuizQuestionKey` (verb, cell, reading). A candidate with no unasked cell leaves the kind's
  matches, and a kind with none left leaves the draw, so a small scope gives every question it has
  rather than about as many. A slot of the mixed draw falls back to its role alone, then its kind,
  then any kind. Ten More passes the session's questions, choices included, as `excluding`, and
  skips due items the session has exercised. `canContinue` asks
  `QuizScope.asksAnything(level:excluding:)` for the scopes drawn from a pool
  (`QuizScope.drawsFromPool`). The Speed Round keeps its own rule (no question twice in a row),
  since its few mastered items must come round again. Sentences were already distinct.
- **L10 by the better fix.** `QuizPoolEntry.isChosen`, set by `CustomQuiz.pool`, replaces
  `relaxesRestrictions`, and `asksAnything` relaxes by the draw's own rule (only when the
  restriction admits no verb at all).
- **`QuizLevel.asks` is looked up by cell**, from a table built once a level, and `pool` is built
  once a level too. The first version searched the pool, and the Mastery page's stems, which the
  achievements recompute at every finished quiz, made it hot.
- **What the screen says of a short round.** A custom quiz's hero and a practice set's sheet said
  "Ten questions, and ten more whenever you like", and their Start hints "ten questions", which a
  short round makes untrue. When `QuizScope.firstRoundLength(level:)` (through
  `QuizDraw.questionCount`) is below ten, both show the new `CustomQuiz.fewQuestions`, with plural
  forms, in place of the description, and VoiceOver reads it as Start's hint: "These verbs and
  conjugationgroups hold only 9 questions, and the quiz asks each of them once." / "Diese Verben
  und Conjugationgroups enthalten nur 9 Fragen, und das Quiz stellt jede davon einmal." On the
  practice set it replaces "Someone shared this choice…" too, while the summary card beneath still
  says what was shared. **Kept as written** (Josh left the wording to the session, 2026-11-28). The
  collection page's Quiz hint, which said a 10-question quiz whatever the collection held, now
  gives the same length. The default quiz, the Daily Session, and the other modes never run short
  and keep their strings.
- **The signal.** `completeQuiz`'s `questionCount` can be 9, or 36 for the modals at Beginner. The
  staged policy's first quiz bullet said the signal tells how many rounds the quiz has reached, so
  "Shorter rounds for a small quiz (2026-11-28)" in `privacy_policy_pending.md` replaces those
  words in both languages. `feature_architecture.md` § Analytics says the same.
- **Tests, and the run's length.** `RoundMixTests` (12 functions, 27 cases, nested in `QuizTests`) pins the Done-when
  over 12 seeds, not 40, and the modals' session over 3: Josh asked mid-phase that the run not grow
  much, since the first full set of seeds made the touched suites take about ten minutes. The
  large draws that measured proportions in one call (`QuizLevelTests`' 40,000-question weights
  test, `CustomQuizTests`' 200-question draws) now draw many rounds, since one call is one round,
  and Elementary's Präteritum holds only 48 questions. The weights test draws 400 rounds of 100
  over the top 100. `aKindThatNoVerbOfTheScopeFitsIsLeftOut` now expects machen's 17 Elementary
  questions, each once, where it expected 500. `aDefaultSessionMixesInDueItems` became
  `…FromTenMore`. With the old behavior emulated (asked questions ignored, every kind relaxed,
  nothing joined counted, due items in the first round), 10 of the 12 new test functions failed;
  the two that passed check that `QuizLevel.asks` agrees with Mastery and that some choice asks a
  weak verb.
- **The full run** passed with 1,130 tests in 114 suites, 2 skipped, in English: 12 new, 3
  deleted. Testing took 245 s, and 190 s in the final run after the screen change, against 257 s
  for `HEAD` measured the same evening on a stash, so the phase adds no run time; the lookup in `QuizLevel.asks` paid for the new suite. SwiftLint: 0
  violations. `check_docs.py`: 0 problems, with README's count raised to 1,130 and its files to
  seventy-five.
- **Devices.** Konjugieren iPhone 17, English: the link
  `quiz/set?verbs=ablaut-bitten&level=beginner` opens the practice set with the short-round line in
  two lines; Start begins "Question 1 of 9" with nine dots. German: the line in two lines. Konjugieren
  iPad Pro 11, English: the same sheet, the line in two lines. The results' missing Ten More was
  left to `RoundMixTests` rather than typed through. `AppleLanguages` was deleted from the iPhone
  afterward, and the iPad was shut down.

## Phase 7: The Daily Challenge and the Choice Question

**Findings:** [L12](#l12), [L13](#l13), [L14](#l14), [C7](#c7), [T2](#t2), and from [G4](#g4)
the challenge's comment. **Depends on:** Phases 5 and 6, which change what the challenge draws.
**Decisions:** [D10](#d10) (the choice's points, which stay), [D11](#d11), [D12](#d12), all
answered.

- A bounded-integer pick, a shuffle, and an element pick over `SeededRNG.next()`, used on the
  challenge's path in place of the standard library's. `VerbDraw` has the precedent. Move
  `SeededRNG` to a file of its own.
- The three pins of [T2](#t2), and one challenge's draw pinned over a small made-up corpus.
- **A challenge is taken from its first answer ([D11](#d11)).** Keep its result as it goes. A
  quit, or the next launch after the app was left during one, closes it with the unanswered
  questions counted wrong, and that result shows on the hub and can be shared. A challenge
  started and quit before any answer is not taken.
- **A content version ([D11](#d11)).** The link carries it, and a link from another version
  opens a note saying the questions may differ, then the learner's own challenge for that day.
  A version that someone must remember to bump will be forgotten at a verb import, so derive it:
  a stable hash of what the draw reads (the band's infinitives in order) with a number for the
  draw's own code. Say in the note what was chosen and what changes it.
- Results kept by key, a date after today refused, the hub's key computed at the tap, and a
  taken challenge's result shown when its link is opened.
- **The choice's English shows after the choice ([D12](#d12))**, with the reason. VoiceOver
  reads it there too. Reword or replace `lesen.perfekt.1`'s distractor.
- The widget keeps showing the challenge's first question (Josh, 2026-11-27).
- Qualify `docs/pedagogy_research.md`'s paragraph on the challenge ("the same within a
  version"), and correct the comment on `DailyChallenge.questions(for:)`. Stage the link's new
  parameter where the shared text is described.

**Done when** tests pin: a challenge quit after one answer is taken, with four questions wrong,
and cannot be started again; one quit before any answer can; twelve challenges from links do
not reopen today's; a link dated tomorrow starts nothing; a link with another content version
is recognized; the generator's outputs; the replacement sampling's outputs; a pinned draw over
the made-up corpus; a choice card shows no English until a sentence is chosen.

**How it differed:**

- **"Left during one" read as the existing abandonment.** Josh's D11 says leaving the app during
  a challenge counts as quitting it. The phase wrote that as "the next launch after the app was
  left during one", the words `QuizAbandonment` uses for a process that ended mid-quiz, and that
  is what was built: the result is kept at every answer, so a challenge whose process ends is
  found taken at the next launch with nothing more to do. A challenge sent to the background and
  resumed in the same process carries on, as every quiz but the Speed Round does (Phase 8's D13).
  If Josh meant that backgrounding itself ends a challenge, that is a scene-phase hook in
  `QuizView` on top of this.
- **What takes a challenge.** Any answer, a first attempt that earns a second included, since the
  "almost" line has told the learner something. The result's outcomes count an unanswered question,
  and one awaiting its second attempt, as wrong. `Quiz.start` refuses a taken key, so the store's
  `recordChallenge` simply replaces a key's result: only the challenge in progress can have
  written it. The hub's description now says so: "It counts from your first answer, even if you
  quit." / "Sie zählt ab deiner ersten Antwort, auch wenn du abbrichst."
- **The content version** is eight hex digits of FNV-1a over `drawVersion`, the level's pool
  (tables, restrictions, weights, cells), and for each verb of the band in order the infinitive,
  whether it is core, whether it is in the frequent-derivative band, and each reading's family,
  prefix, and defect. That is more than the phase's "the band's infinitives in order", because a
  reclassified reading or a re-ranked derivative moves the draw without changing an infinitive.
  It is computed per level, so an import that leaves Beginner's band alone leaves Beginner's links
  alone. `drawVersion` is the one number kept by hand; `aDrawOverAMadeUpCorpusIsPinned` fails
  when the draw's code changes and its message says to raise it. A link without `version`
  (hand-made, or from before this phase) is treated as this version's.
- **A taken challenge's link, and another version's.** Both open `DailyChallengeLinkView`, a sheet
  over the Quiz tab with the date and level, the version note when it applies, and then the result
  with Share, or Start. The decision is `DailyChallengeRequest.action(level:practice:now:)`, so
  that a test can call it. The widget's request, which has no key, is unchanged: it starts today's,
  or leaves the hub showing today's result. A link to today's own challenge, once taken, shows the
  sheet too, which repeats the hub's row but is what a link should do.
- **The date refused** is one that has begun nowhere (UTC+14), not one after the learner's today.
  Refusing the learner's tomorrow would refuse a friend in Auckland's honest link for most of the
  learner's day. With that rule, at most two days a level can be on or after today, so keeping 120
  results by key, oldest day first, cannot lose today's; the cap is a month of all four levels.
- **The stable sampling covers all of `QuizDraw`'s core draw**, not the challenge alone, since the
  challenge is that draw. The default quiz's rounds therefore changed for a given seed. The extension
  draws (the choice, due items, Verb Essentials, the Speed Round) keep the standard library's,
  since nothing compares them across devices. `SeededRNG` moved to `Shared/SeededRNG.swift` with the
  sampling; the widget's answer shuffle still uses the standard library's `shuffle(using:)`, since
  the widget and the app run the same build.
- **The choice's English** moved below the reason, shown once a sentence is chosen
  (`ChoiceQuestionView.english(of:chosenOption:)`). VoiceOver reaches it after the reason, where
  focus lands, in an English voice. `lesen.perfekt.1` was reworded, not replaced, and keeps
  `reviewed: true`; **Josh should read the new pair**: "Hast du das Buch am Wochenende gelesen?" over
  "Last du das Buch am Wochenende?", "Did you read the book over the weekend?".
  `plans/choice_questions_batch_1.md` records the change.
- **Tests.** 15 new test functions, 2 replaced (`aQuitChallengeKeepsNothing`, whose rule
  changed, and `theStoreKeepsTheLatestResults`), and `finishingKeepsTheResultOnceAndRanksNothing`
  now expects a second start to be refused. With the old behavior emulated in seven places (no
  result kept before the end, no refused start, insertion-order cap of 12, every date accepted,
  versions ignored, English before the choice, the standard library's sampling), every new test of
  behavior failed; `aChallengeQuitBeforeAnyAnswerIsNotTaken` passed, as it should, since the old
  code met that half of the rule. The pins of the generator and the sampling hold values computed in
  Python; the generator's matched the review's probe.
- **The full run** passed with 1,143 tests in 114 suites, 2 skipped, in English (serial, 147 s of
  testing; the parallel run, 393 s overall, also passed). SwiftLint: 0 violations. `check_docs.py`:
  0 problems, with README's count raised to 1,143.
- **Devices.** Konjugieren iPhone 17, English: the `choices` fixture's first card showed no English,
  and after a tap, "What did you do last weekend?" under the reason. A link dated 2026-11-28 at
  Beginner with `version=00000000` showed the note and Start; Start, one wrong answer, and Quit;
  the same link then showed "You took this challenge.", five red dots, 0 / 50, and Share Result. The
  hub's row reads the new description. German: the same sheet, the note and "Diese Herausforderung
  hast du bereits angenommen." fit. Konjugieren iPad Pro 11, English: the note sheet. The fixture and
  `AppleLanguages` were deleted from the iPhone and its level set back to Beginner; it keeps the
  2026-11-28 Beginner result. The iPad was shut down.

## Phase 8: Clocks, Calendars, and the Reminder

**Findings:** [L15](#l15), [L17](#l17), [C1](#c1), [C2](#c2), [C3](#c3). **Depends on:** Phase 3
for the injected clock, and Phase 6 for the level's admissibility function.
**Decisions:** [D13](#d13), answered.

- The quiz's clock is a start date and, for the Speed Round, a deadline, read from the injected
  clock. The timer refreshes the display and runs in the common run-loop modes. Before fixing
  the scrolling part of [L15](#l15), confirm it: start a Speed Round on the simulator, hold the
  card, and watch Time Left.
- **The minute runs ([D13](#d13)).** Leaving the app does not pause a Speed Round. A round
  whose deadline passed while the app was away ends when it returns, with the question on
  screen dropped as at any time-up. Every other quiz still pauses its clock.
- The reminder's count is what the daily session would ask, capped at its length.
- `ReminderSchedulerReal.schedule` cannot be overtaken by an earlier call.
- `PracticeStore` holds `Calendar.autoupdatingCurrent`, and the reminder's plan and scheduler
  take the store's calendar.
- A daily session counts for the day it began.

**Done when** tests pin: a Speed Round ends at its deadline whatever the ticks and whatever
the scene's phase, and `pausingStopsTheClock` is rewritten to say that pausing does not stop a
Speed Round and does stop a default quiz; the reminder says 5 for the
Beginner of [L17](#l17); two plans scheduled in quick succession leave only the second's
requests (through a scheduler that the test can order); a session from 23:58 to 00:02 extends
the first day's streak.

**How it differed:**

- **The scrolling part of L15, confirmed before the fix**, with the default quiz's clock rather than
  a Speed Round's. The hub's Speed Round was locked on the Konjugieren iPhone 17, and both clocks
  shared one `Timer`. A 12-second drag on the card (`axe swipe --duration 12`) advanced "Elapsed"
  from 12 to 19 over 14 wall seconds; the next 7 idle seconds advanced it 7.
- **No separate deadline is stored.** A Speed Round's clock is never stopped mid-round, since it
  holds nothing and D13 keeps it running while away, so its time since the start is the time to its
  deadline: it ends when the clock reaches sixty seconds, and `speedRoundSecondsLeft` still derives
  from `elapsedSeconds`. Every quiz keeps one clock, `timeBeforeClockStarted` plus the stretch from
  `clockStartedAt`, read from `now`. `elapsedSeconds` stays a stored value, refreshed when the
  second changes, so that SwiftUI and the Live Activity update once a second, not four times. A Speed
  Round's is held at 60, so a round ended on return after five minutes away shows a minute. The
  warning announcement fires on crossing ten seconds left rather than on equalling it, since a
  return from the background can jump past it. The display timer's default interval went from 1 to
  0.25 seconds, so a round ends within a quarter-second of its deadline.
- **What `pausingStopsTheClock` became.** `pausingStopsADefaultQuizButNotASpeedRound`, which also
  pins a round whose deadline passed while away ending on return with its one answer kept, and
  `theRoundEndsAtItsDeadlineWhateverTheTicks`. Five `QuizTests` that pumped the run loop against the
  wall clock were rewritten on a `QuizTestClock`, since the clock no longer counts ticks:
  `theClockStopsWhileACorrectionIsHeld`, `theTimerShowsTheClocksSeconds` (was
  `timerIncrementsElapsedSeconds`), `pausingStopsTheClockUntilItResumes` (was the pair
  `pauseTimerStopsElapsedIncrement` and `resumeTimerRestartsElapsedIncrement`), and
  `resumeTimerWhenNotInProgressDoesNothing`. New: `theTimerFiresWhileAScrollViewIsDragged`, which
  runs the run loop in `.tracking`, and `theClockKeepsFractionsOfASecondAcrossAPause`.
- **The reminder's count.** The finding's 15 for 5 still holds on today's corpus: the test builds
  the probe's record (bleiben, fahren, geben, nehmen looked up) and expects 15 due and "5".
  Admissibility is settled once for every item in the record, not once per day, since it does not
  depend on the day. A change of level reaches the scheduled reminders at the next reschedule (the
  app's next activation or backgrounding), not at once; no hook was added to the level's setter.
  `askedItemsAreTheItemsASessionAsks` pins, at every level, that `askedItems` names exactly the
  items `recordQuestions` draws. The refactor keeps `recordQuestions`' generator calls in the same
  order, so every seeded draw is unchanged.
- **The scheduler** has an injectable `ReminderNotificationCenter` (`SystemNotificationCenter` in
  the app) and `finishScheduling()` for tests. The test's first version passed against the old code,
  because it asserted as soon as the second reschedule returned, before the released first one ran;
  it now yields before asserting, and both scheduler tests then failed against the old code.
- **Tests.** 10 new test functions, two old ones merged into one, and five rewritten as above, a net
  9 more, and one new suite (`Reminder Scheduler`). The Speed Round's `tick` helper now moves the
  clock and reads it once, which the tests that used it take unchanged.
  With the old `Quiz.swift` restored and the old count, scheduler, and `Calendar.current` emulated,
  every new test of behavior failed, and so did the rewritten clock tests; `askedItems…` cannot
  fail that way, since `askedItems` is new.
- **The full run** passed with 1,152 tests in 115 suites, 2 skipped, in English (serial).
  SwiftLint: 0 violations. `check_docs.py`: 0 problems, with README's count raised to 1,152.
- **Devices.** Konjugieren iPhone 17, with six mastered Präsens items written into the App Group's
  record. English: a Speed Round went from 0:58 to 0:44 across a 12-second drag and to 0:24 after 15
  seconds in Settings; 30 more seconds away, and the return showed the results, 0 / 0, the unanswered
  question dropped. German: "Restzeit" 0:45 after 14 seconds, 10 of them away. A default quiz (a
  Daily Challenge, opened by a mistapped row and quit before any answer, so not taken) read 32
  seconds elapsed after 44, 15 of them away. Konjugieren iPad Pro 11, English: 0:58, 0:49 after an
  8-second drag, 0:35 after 10 seconds away. Both devices' records and the iPhone's clock setting
  were put back; the iPad was shut down. A note for the next session: on the iPad, a record edited
  with `plutil` took only after `xcrun simctl spawn <UDID> launchctl stop com.apple.cfprefsd.xpc.daemon`,
  since the preferences daemon held the old one, and `simctl spawn … defaults write` writes a domain
  the app does not read.

## Phase 9: Privacy in the Code

**Findings:** [P1](#p1), [P2](#p2), [P3](#p3), [P4](#p4), [P8](#p8), [P10](#p10).
**Depends on:** nothing. **Decisions:** [D14](#d14), answered.

- Build the guard of [P8](#p8) first, at least its first step: the allow-list, and `AnalyticsSpy`
  recording an issue for a key or value outside it. Run the suite and see what it catches before
  changing a call site. If the suite shows the second step, the closed enum of signals, to be
  within a session's reach, take it. Otherwise leave it for the Closing to weigh.
- **No quiz or share signal names an ablaut group ([D14](#d14)).** `startQuiz` and
  `tapShareCollection` send `collection: ablautGroup` for any ablaut group, of one verb or of
  forty. `modals`, `sein`, and `top100` keep their keys. One function on `VerbCollection` gives
  the value a signal may carry, so that no call site reads `key` for a signal.
- **`viewCollection` was not part of the ruling.** It keeps an ablaut group's key outside a
  correction, as the browse plan decided. For a one-verb group that key is the verb viewed, and
  the policy says that which verb's page was opened is not recorded. If the session judges the
  two hard to hold together, ask Josh. Do not change it unasked.
- The collection bar's Share sends nothing that names the group on a page opened from a
  correction. With the ruling above it sends only the class, which settles [P2](#p2) for ablaut
  groups by itself. Carry the request's source to the bar anyway, so that the rule lives in one
  place.
- **One `completeQuiz` for a record session ([D14](#d14)),** at its first round. A later round
  of Review or My Mistakes sends none, and a quit during one still sends `quitQuiz` without a
  question number.
- **`speedRound` and `ablautMixed` are surfaces ([D14](#d14))** and stay. Phase 10 records the
  ruling in the pending policy's audit section, beside `mistakes` and `quizCorrection`.
- Delete "telemetry" from `QuizItem.correctAnswer`'s comment.

**Done when** a test starts a quiz over each one-verb ablaut group, by each route (a custom
quiz, a practice set, the collection's own quiz), and no signal's parameters contain the verb;
a test shares a group opened from a correction and finds no key; My Mistakes over two rounds
sends one `completeQuiz`; and every existing test passes under the allow-list.

**How it differed:**

- **The guard came first, and caught only P1.** `AnalyticsAllowList` (app target) lists, per
  signal, each key and its values; `AnalyticsSpy` checks every signal against it. The app target
  cannot import Testing, so the spy finds `AnalyticsViolationRecorder`, a test-target `NSObject`
  named `@objc(KonjugierenAnalyticsViolationRecorder)`, with `NSClassFromString` and calls its
  `record`, which calls `Issue.record`. Since `Current`'s spy is shared, a violation fails whichever
  test sent it. `theSpyFailsTheTestThatSendsAViolation` pins that the recorder is found, since a
  renamed class would switch the guard off silently. The list encodes D14's target state, and its
  first run, before any call site changed, failed 9 tests with 36 issues, all `startQuiz` carrying
  an ablaut key. Nothing else in the suite sent a key or value outside the list.
- **The closed enum (P8's second step) is left for the Closing.** The allow-list caught what the
  finding said it would, and the enum would rewrite 44 call sites in some twenty files for no
  finding this phase has. `AnalyticsReal` does not consult the list. Making it drop a signal outside
  the list would fail closed in a release build too; that is Josh's call, not taken here.
- **One function for a collection's value**, `VerbCollection.signalValue(for:source:)`, which
  `startQuiz`, `viewCollection` (`signalView`), and `tapShareCollection` (the new `signalShare`)
  all go through. After a correction it gives nil for every signal. `QuizScope.collectionKey`
  stays, for `LastQuizResult.subject`, which is never sent.
- **The source reaches the bar** through `AblautGroupSection`, from
  `AblautGroupedVerbList.source(of:)`. This also closed a path the finding did not name: collapsing
  and reopening the group a correction opened sent `viewCollection` with its key and `source:
  family`. It now keeps `quizCorrection`, and so sends no key.
- **A record session signals its first round alone, which departs from the phase.** The phase
  kept a later round's `quitQuiz`. Asked whether that quit, which says as much as a second
  completion, should go too, Josh said yes (2026-11-29), for the abandonment as well.
  `QuizScope.signalsLaterRounds` is false for a record session, and `Quiz.signalsThisRound` gates
  `completeQuiz`, `quitQuiz`, and the `QuizAbandonment` entry that becomes `abandonQuiz`.
- **Staged policy.** A new section in `privacy_policy_pending.md` changes, in both languages, the
  taps bullet's phrase about sharing a collection, the first quiz bullet's collection and ablaut
  clauses, and the sentence about counts. P7's "(not which)" is left to Phase 10, and so is recording
  `speedRound` and `ablautMixed` in the audit section. `feature_architecture.md` § Analytics gains
  the allow-list and the collection function, and its `viewCollection`, `tapShareCollection`, and
  quiz rows say what the code now sends. G2's four rows are Phase 10's.
- **Tests.** 10 new test functions, and one changed (`practiceAloneSignals…` now expects
  `ablautGroup`). With the old behavior emulated (`signalValue` returning the key,
  `signalsLaterRounds` (then named `signalsEveryCompletion`) always true, `source(of:)` always `family`), all five new tests of
  behavior failed: `aQuizOrAShareNamesAnAblautGroupOnlyAsOne`, `noQuizOverAOneVerbGroupNamesItsVerb`,
  `aShareFromAGroupOpenedByACorrectionNamesNoGroup`, `theGroupACorrectionOpenedKeepsItsSource`, and
  `aSessionOfTwoRoundsSendsOneCompletion` (2 against 1, for both sessions), and, with
  `signalsThisRound` always true, `aSecondRoundIsQuitAndLeftWithoutASignal`.
  `anotherQuizsSecondRoundIsQuitWithASignal` is the control and passes either way. The three allow-list
  tests test new code. A filter note: `RecordSessionTests` is declared in `extension QuizTests`, so
  its path is `KonjugierenTests/QuizTests/RecordSessionTests/…`. `KonjugierenTests/QuizRecordSessionTests`
  runs only the file's outer suite, and `…/QuizRecordSessionTests/RecordSessionTests` ran 0 tests
  and reported success.
- **The full run** passed with 1,162 tests in 115 suites, 2 skipped, in English (serial), with one known
  issue, the bridge test's deliberate violation. SwiftLint: 0 violations. `check_docs.py`: 0 problems,
  with README's count raised to 1,162.
- **Devices.** Not launched. Nothing a learner sees changed: the bar's buttons are as they were, and
  what a signal carries cannot be seen on a device without TelemetryDeck's dashboard.

## Phase 10: The Staged Policy and the Docs

**Findings:** [P5](#p5), [P6](#p6), [P7](#p7), [G1](#g1), [G2](#g2), [G3](#g3).
**Depends on:** Phase 9, since the text must say what the code then does, and Phases 6 and 7 for
[G1](#g1) if they have not already corrected the report. **Decisions:** none, but the staged
text will be published under Josh's name, so he reads every changed sentence in both languages
before the commit.

- Restage the "only as having happened" paragraph.
- The practice-record paragraph says that the app keeps the answers the learner got wrong, for
  the Tutor, and that opening a verb's page enters its conjugations in the record. One line for
  Handoff.
- The custom quiz's and practice set's bullets say what [D14](#d14) makes true: which of the
  three fixed lists, or that an ablaut group was chosen, and never which group.
- The audit section records that `speedRound` and `ablautMixed` are surfaces (Josh,
  2026-11-27), and that a Review or My Mistakes session reports its completion once.
- Correct the four rows of `docs/feature_architecture.md` § Analytics.
- Add the Camera's QR check to `docs/release.md`, under what a development build can settle.
- Re-run the Closing's audit of the pedagogy plan as a table in this phase's note: every signal,
  key, and value at HEAD, and the line of the policy or its pending file that covers it.

**Done when** every row of that table has its line in both languages, and `check_docs.py`
reports 0 problems.

**How it differed:**

- **Prose, and one change of code that the phase did not plan.** It began as prose only. Its
  audit raised `viewCollection`'s one-verb groups (the last bullet below), Josh left the call to
  the session (2026-11-29), and the session changed the signal. `VerbCollection.signalValue` now
  sends `ablautGroup` for a view of any of the eighteen groups that hold one verb
  (`VerbCollection.oneVerbAblautExemplars`), and a group of several verbs keeps its key. The allow-list
  admits `ablautGroup` for `viewCollection` and refuses a one-verb group's key there.
  `noViewOfAOneVerbGroupNamesItsVerb`, parameterized over `family`, `sharedLink`, and `deeplink`,
  failed all three cases against the old code with 105 issues, one per group and case, and passes
  now. `aQuizOrAShareNamesAnAblautGroupOnlyAsOne` and the two allow-list tests changed to match.
- **The full run** passed with 1,163 tests in 115 suites, in English (serial), with one known issue,
  the bridge test's deliberate violation. SwiftLint: 0 violations. `check_docs.py`: 0 problems, with
  README's count raised to 1,163. Not launched on a device: nothing a learner sees changed.
- **Five lines staged whole.** The pending file's new last section gives the paragraph after the
  list, the taps bullet, the collection bullet, the first quiz bullet, and the practice-record
  paragraph in full, in both languages, each replacing every earlier version. The taps bullet had reached its form through
  six phrase changes, and splicing them in order would have left "and sharing a collection" in the
  middle of the list. Josh has the whole of each to read in one place, and release day has one
  version to paste.
- **The audit found a gap the plan did not name.** `tapViewLeaderboard` and `tapViewAchievements`
  carry `source` `tab` from the hub. The practice-hub section judged "viewing the leaderboard" enough,
  which held while the paragraph after the list said only that nothing on the screen is sent. Once
  P5's version says a tap carries nothing "apart from the details listed above", the detail must be
  listed, and the taps bullet now says "and whether from the quiz screen or from Settings".
- **Two more small gaps, closed in the same bullets.** A practice set's quiz clause had never said
  that its `startQuiz` carries `customChoice` and `collection`, as a custom quiz's does. The
  lifecycle list did not name closing the app during a quiz, the `abandonQuiz` that carries the
  quiz's `source`. Only the level and progress bullets named it.
- **The tutor sentence returns.** The lookup section of 2026-11-12 restaged the paragraph after the
  list without the published "That you sent the tutor a message is recorded; the message itself is
  not." Nothing made it untrue, so P5's version keeps it.
- **G1 was already done.** Phases 6 and 7 each qualified their paragraph of
  `pedagogy_research.md`.
- **The audit, at `cc84f66`.** Every signal in `AnalyticsName`, each key and value it can carry
  (from `AnalyticsAllowList` and the call sites), and the staged or published line that covers it.
  Every line named has its English and its German. "Phase 10" means the pending file's last
  section. "Published" means `docs/privacy_policy.txt`, whose German half mirrors its English.

| Signal | Keys and values | Line |
|---|---|---|
| `viewVerbBrowseView`, `viewFamilyBrowseView`, `viewFamilyDetailView`, `viewInfoBrowseView`, `viewInfoView`, `viewQuizView`, `viewSettingsView`, `viewTutorView`, `viewMastery` | None | Screens bullet (Mastery section); paragraph after the list (Phase 10) |
| `viewVerbView` | `source`: `browse`, `control`, `deeplink`, `family`, `handoff`, `infoLink`, `list`, `lookup`, `mastery`, `myVerbs`, `quizCorrection`, `recent`, `related`, `resume`, `reviewCard`, `search`, `searchGuess`, `shortcut`, `spotlight`, `widget` | "How you reached a verb's page", which gives examples (lookup section); "which verb is not" (Phase 10) |
| `leaveVerbView` | `deepestSection`: `header`, `simple`, `compound`, `etymology`, `example`, `related`; `dwell`: `0-5s`, `5-15s`, `15-60s`, `60s+` | Scroll bullet (Related Verbs card section) |
| `finishSearch` | `source`: `tab`, `control`, `quickAction`, `lookup`, `deeplink`; `outcome`: `opened`, `abandoned`, `noResult`; `matchKind`: thirteen kinds; `queryLength`: `1-2`, `3-5`, `6-9`, `10+`; `resultCount`: `0`, `1`, `2-10`, `11+`; `resultPosition`: `1`, `2-5`, `6+`, `none` | Search bullet (lookup section) |
| `tapConjugationgroupArticle`, `tapShareVerb`, `tapTestVerb`, `tapRevealReviewCard`, `tapKeepPracticeSet`, `tapResetPractice` | None | Taps bullet (Phase 10) |
| `tapPlayGame`, `tapRateOrReview`, `tapShowOnboarding`, `tapSendTutorMessage`, `tapExplainError`, `tapDeleteChatHistory` | None | Taps bullet (Phase 10), as published; the tutor's message (Phase 10's paragraph) |
| `tapStarVerb` | `starred`: `true`, `false` | Taps bullet: "starring a verb or removing its star" |
| `tapViewLeaderboard`, `tapViewAchievements` | `source`: `tab`, or none from Settings | Taps bullet: "and whether from the quiz screen or from Settings" (new) |
| `tapShareCollection` | `collection`: `top100`, `modals`, `sein`, `ablautGroup`, or none beneath a correction | Taps bullet: "which of the three fixed lists … never which" |
| `tapSharePracticeSet` | `method`: `link`, `qrCode`; `customChoice`: `conjugationgroups`, `verbs`, `both` | Taps bullet: "as a link or a QR code, and whether it holds … (not which)" |
| `tapDailyReminder` | `enabled`: `true`, `false`, `denied` | Taps bullet: "turning the daily reminder on or off, and whether you allowed notifications" |
| `tapShareChallenge` | `level`: `beginner`, `elementary`, `intermediate`, `advanced` | Taps bullet: "and at which level" |
| `viewReviewCard` | None | Review-card bullet (review card section) |
| `viewCollection` | `collection`: `top100`, `modals`, `sein`, `ablaut-` and the exemplar of a group of several verbs, or `ablautGroup` for a group of one; none from a correction; `source`: `family`, `sharedLink`, `deeplink`, `quizCorrection` | Collection bullet (Phase 10): "an ablaut group of several verbs (a group of one verb is recorded only as an ablaut group) … in the app, from a shared link, or from another link" |
| `viewPracticeSet` | `source`: `sharedLink`, `qrCode`, `deeplink`; `outcome`: `opened`, `invalid` | Practice-set bullet (Practice sets section) |
| `startQuiz` | `source`: `tab`, `myVerbs`, `verbPage`, `list`, `custom`, `sharedLink`, `qrCode`, `review`, `mistakes`, `verbEssentials`, `ablautAlone`, `ablautMixed`, `recognition`, `sentences`, `speedRound`, `daily`, `reminder`, `challenge`, `challengeLink`, `challengeWidget`, `deeplink`; `level`; `collection`: `top100`, `modals`, `sein`, `ablautGroup`; `customChoice`: `conjugationgroups`, `verbs`, `both` | First quiz bullet (Phase 10); level bullet (Ten-question rounds section) |
| `quitQuiz` | `source`; `level`; `duration`: `0-3s`, `3-15s`, `15-40s`, `40s-2m`, `2m+`; `questionNumber`, except for `review`, `mistakes`, `ablautMixed`, and `speedRound`. None from a Review's or My Mistakes' later round | First quiz bullet; level bullet; progress bullet (Ten-question rounds section); sentence about counts (Phase 9's section) |
| `completeQuiz` | `source`; `level`; `questionCount`, with the same four exceptions; `streak`: `1`, `2-6`, `7-29`, `30+`, for a daily session. None from a later round, as for `quitQuiz` | First quiz bullet: "how many questions its rounds have asked" and the streak sentence; level bullet; sentence about counts |
| `abandonQuiz` | `source`; `level`; `questionNumber`, with the same four exceptions. None from a later round | First quiz bullet: "closing the app during a quiz" (new); level bullet; progress bullet; sentence about counts |
| `startGame`, `completeWave`, `loseGame` | None | Game bullet (published) |

- **Not covered by a line, and not untrue.** A mixed ablaut round sends no counts, and the sentence
  about counts names only a review and the Speed Round. The sentence explains a withholding rather
  than promising one, so the gap claims nothing false. It is left as it stands.
- **`viewCollection` and a one-verb group, asked and settled.** As Phase 9 noted and the plan said
  not to change unasked, `viewCollection` sent `ablaut-bitten` when bitten's group was expanded on
  the Ablaut page. The collection bullet covered it ("an ablaut group"), and the paragraph after
  the list's "which verb is not" concerns a verb's page, not a group's, so every line was literally
  true. But a reader would not guess that the group's name is its only verb. Asked whether to
  explain it in the policy or stop it in the code, Josh said to use judgment (2026-11-29). The
  session stopped it, for three reasons. Decision 5 says no signal carries a verb, without an
  exception for a view. The browse plan's reason for the key, seeing which patterns are browsed,
  holds for a group of several verbs and means nothing for a group of one, which is a single verb's
  page by another route. And a policy sentence that explains a leak is weaker than no leak.

## Phase 11: Sharing, Recognition, and the Record's Safety

**Findings:** [C4](#c4), [C5](#c5), [C8](#c8), [C9](#c9), [L18](#l18). **Depends on:** nothing.
**Decisions:** [D15](#d15), answered.

- `ConjugationMap.entries(for:)` folds ß to ss on both sides.
- A record that fails to decode is copied aside before anything overwrites it, and a test
  decodes a pinned string of today's format for the record, the streak, the level bests, the
  last result, and the challenge results.
- **A shared My Verbs is the starred verbs alone ([D15](#d15)).** The share menu and the set's
  summary say "starred verbs", so that the sharer knows what goes.
- **Two caps ([D15](#d15)).** A link carries up to 100 verbs, and a QR code the first 30. When
  the list is longer than its code carries, the QR screen says how many verbs the code holds.
  `theLongestListFitsACode` reads the densest code back and bounds its link's length.
- Reword `bringen.imperativ.1`'s English or replace the sentence, and run
  `scripts/gap_sentences.py` and `GapSentenceTests`.

**Done when** tests pin: in the Swiss region, "weiss" is right for weißen's Imperativ; a
malformed stored record leaves its bytes under the second key; a shared My Verbs holds no verb
that is not starred; a list of 40 makes a link of 40 and a code of 30; the worst-case code
decodes to its own link.

**How it differed:**

- **C4's fold is a second lookup, not a change to `entries(for:)`.** Search already folds through
  `ConjugationIndex` and tells a folded match from a literal one by the key it looked up, so a fold
  inside `entries(for:)` would have returned a ß key's entries under a literal ss key, labeled
  literal. The map now keeps the
  keys that hold ß by their Swiss spelling, and `entriesInEitherSpellingOfSharpS(for:)` serves
  Name the Conjugation. `inSwitzerlandWeissBelongsToWissenAndWeißen` spells the prompt with
  `inRegion(.switzerland)` rather than setting `Current.settings.region`, since `RecognitionTests`
  runs in parallel with suites that read the region. It failed against the old code (weißen's
  Imperativ graded wrong) and passes.
- **C5 covers seven values, not five.** The phase named the record, the streak, the level bests,
  the last result, and the challenge results. The Speed Round's best and the card's dismissal load
  the same way, so `PracticeStore.load` sets aside any of the seven. The second key is the first
  plus `.undecodable`, and holds only the latest failure, which has everything before it. Reset
  Practice removes the copies of what it clears and keeps the challenge results' copy, as it keeps
  the results. The pinned strings in `todaysStoredFormatDecodes` were printed by the store itself
  through a probe, now deleted. The set-aside test, parameterized over the seven keys, failed 14
  times against the old code. No privacy text changed: the copy stays on the device, as the
  record does.
- **D15's share is built from the store, not from a list of verbs.** `PracticeSet(sharing:level:learnerVerbs:)`
  takes the `LearnerVerbStore`, so `aSharedMyVerbsHoldsNoVerbThatIsNotStarred` exercises what the
  hub passes rather than whatever a caller chose to hand in. Against the old behavior it shared all
  five verbs of My Verbs, three of them only opened.
- **The menu says more than "starred verbs".** Its header gives the count ("Shares your 2 starred
  verbs"), and two cases the phase did not name: more than 100 starred ("Shares the latest 100 of
  your 120 starred verbs") and none starred ("No verb is starred, so the level chooses the verbs"),
  since sharing an empty list leaves the verbs to the level. The summary says "Starred Verbs · 2
  verbs". A link does not carry the label, so the opener's summary says "Verb List", as before.
- **The QR cap lives in `deeplink(source: .qrCode)`.** `forQRCode` cuts a list to 30, and the link
  for a QR code always goes through it, so no caller can draw a code finer than the cap. The QR
  screen's caption shows the code's set, and a bold line beneath says "This code holds the first 30
  of the set's 40 verbs. Share the link to send them all."
- **C8's warning had already come true.** Measured by its percent-encoded length in a link (an
  umlaut or ß is six bytes), the hundred densest infinitives with every conjugationgroup made 2,390
  bytes, more than any code holds at medium correction, and `QRCode.image(for:)` returned nil. The
  old `theLongestListFitsACode` ranked infinitives by UTF-8 letters and so passed. The new test
  ranks by link length, reads the densest 30-verb code back as its link, and bounds it at 1,100
  bytes and 125 modules with the quiet zone (1,008 and 123 on 2026-11-29, a version-26 code). A
  typical 30 verbs make a 93-module code.
- **L18.** The English is now "Please get me a glass of water!" `noEnglishSentenceHoldsItsAnswer`
  failed on that sentence alone of the 736, and passes. `gap_sentences.py status` reports 736
  reviewed. `plans/gap_sentences_batch_1.md` keeps the old English, as the record of what was
  reviewed.
- **Found, and fixed at Josh's word: a hand-edited custom quiz crashed the app at launch.**
  Seeding the simulator's `customQuiz` with unencoded umlauts (`infinitives=können,…`) trapped in
  `URLComponents.percentEncodedQuery`'s setter, called from `CustomQuiz.init(rawValue:)`, before
  the first screen. The app always writes the value percent-encoded, and a link's query reaches
  the init already encoded, so no learner could reach it, but it was C5's hazard in another store.
  The init now parses the value with `URLComponents(string:)`, which since iOS 17 percent-encodes
  an invalid character rather than failing, so a hand-edited value is read as far as it can be.
  `aStoredFormThatIsNotPercentEncodedIsReadAtLaunch`, through `Settings` as the launch reads it,
  and `noCharacterInAStoredFormTraps`, over printable ASCII, a few non-ASCII characters, and
  broken percent escapes, both crashed the test host against the old code and pass.
- **The full run** passed with 1,176 tests in 115 suites, in English (serial), with one known
  issue, the bridge test's deliberate violation. SwiftLint: 0 violations. `check_docs.py`: 0
  problems, with README's count raised to 1,176 and its file count corrected to seventy-six, which
  was already stale.
- **On the devices.** The iPhone, seeded with two starred verbs and three only opened and a custom
  quiz of the Imperativ over My Verbs: the menu read "Shares your 2 starred verbs" in English and
  "Teilt deine 2 Verben mit Stern" in German, and the QR caption "Starred Verbs · 2 verbs", with no
  note. Seeded with a 40-verb list: the QR caption read "Verb List · 30 verbs" with the note, in
  English and in German ("Dieser Code enthält die ersten 30 der 40 Verben des Übungssets…"). The
  iPad, with the 40-verb list: the QR screen and the note laid out on one line, and the menu of a
  list showed no empty header. The simulators' seeded values were restored afterward.

## Phase 12: One Shape for a Quiz's Modes

**Findings:** [S1](#s1), [S3](#s3), [S6](#s6), [S8](#s8). **Depends on:** Phases 3, 5, 6, 7, 8,
and 9, which all edit `Quiz.swift`. Refactoring under them would make each harder.
**Decisions:** none.

This phase changes no behavior. The suite's count and every expectation stay as they are, and a
test that must change is a sign that something moved.

- `QuizScope.Kind`'s cases carry their own state, and `continues`, `mixesVerbs`, and the
  distinct-cells rule ask the kind.
- `QuizItem` takes one `Prompt` in place of its optionals, and the exclusions become a struct of
  three typed sets.
- The fixtures and the announcements move to files of their own. Skip the fixture switch under
  `World.isRunningUnitTests`.
- If the session judges the mode value of [S1](#s1) to be within reach, build it, one mode at a
  time, with the suite green between. If not, say in the note how far it went and what the next
  step is.
- The small things of [S8](#s8).

**Done when** `Quiz.swift` holds `Quiz` and little else, no property of `QuizScope` infers the
mode from a count or a nil, and the suite passes unchanged.

**How it differed:**

- **The scope stores three things.** `QuizScope` keeps its `kind`, its `source`, and `verbs`, which
  its one initializer reads from the kind, since a collection's and a band's are filtered from the
  whole corpus and a view asks for them on each render. The rest of the scope is a switch over the
  kind: `readingIndex`, `questionCount`, `title`, `collection`, `level`, `custom`, and every flag.
  The cases that carry state are `.collection(VerbCollection)`, `.custom(CustomQuiz, myVerbs:)`
  (My Verbs as they were when the quiz began), `.practiceSet(CustomQuiz, level:)`, `.myVerbs([Verb])`,
  `.verbEssentials([Verb]?)`, and `.verbPage(Verb, readingIndex:)`. The only nil a property reads
  is `.verbEssentials`' own payload, which means "no list was given". `title` is read when shown
  rather than when the scope is made, which differs only if the region changes with a verb page's
  sheet open.
- **New questions the kind answers:** `reasks` (not a challenge), `asksDistinctCells` (Test Me
  alone, where `distinctCells: !continues` had stood), `showsLiveActivity` (where
  `continues || isDaily` had stood), and `sessionTitle`, which replaces `QuizView.tabSessionTitle`'s
  chain of `if`s. `asksAnything` had read `!continues` for distinct cells too. It now reads
  `asksDistinctCells`, which differs only for a challenge, a daily session, and a Speed Round, of
  none of which `asksAnything` is asked.
- **The draw is one exhaustive switch over the kind**, each case the code its `if` held, in the
  same order of draws from the generator, so every seed draws what it drew.
- **`QuizItem.Prompt` has four cases**, with the step id inside `.conjugation(stepID:)`. `recognition`,
  `sentence`, `choice`, and `stepID` survive as computed views of the prompt, so no view or test
  reads differently. The answer's state (`firstAttemptDiagnosis`, `firstAttemptRecognition`,
  `chosenOption`) stays stored on the item: the submit paths set it, and it belongs to the one
  `grade(_:)` below, not to the prompt.
- **`Quiz.Asked` has four sets, not three**: the question keys, which a draw from a pool reads,
  joined the item keys, the sentence ids, and the choice ids, since they are the same "what this
  session asked".
- **Files.** `QuizScope.swift`, `QuizItem.swift` (with `QuizCorrection` and `quizPronoun`),
  `QuizAnnouncements.swift`, and `QuizFixtures.swift`, whose `fixtureQuestions()` returns nil under
  `World.isRunningUnitTests`. `Quiz.swift` went from 1,974 lines to 1,006, and holds `Quiz` and its
  private `Asked`. `announceAnswerResult(correct:)` was only ever called with `true`, and is now
  `announceCorrectAnswer(preferredSpelling:)`. A fixture question names no reading and now asks
  reading 0 rather than one at random, which matters only for fahren in the screenshot, slips, and
  corrections fixtures.
- **Six test lines changed, and one test.** `finalScore` became `score` (two lines); two calls to
  `makeQuizItem` gained `readingIndex: 0`, over stehen and anfangen, which have one reading each, so
  the question is the one they always got; and one `stepID:` became `prompt: .conjugation(stepID:)`.
  `theSeinCollectionsQuizNeverAsksAHabenReading` is the sign the phase warned of: it built a scope
  whose verbs (fahren) disagreed with its collection (sein), which is the disagreement [S3](#s3)
  removes, and it can no longer be built. It now runs `.collection(.sein)` over 30 seeds and checks
  every question on a verb with a haben reading, at least 30 of them. With the draw's
  `admitsReading` replaced by `{ _ in true }`, it failed 25 times; restored, it passes in 0.9
  seconds. The count of tests is unchanged.
- **[S1](#s1) stops short of one submit path.** The four paths differ less in grading than in what
  an answer then does: a typed answer writes the practice record, the challenge, and the error
  history; a recognition writes none; a choice holds either way and earns no second attempt; a
  Speed Round never holds. **The next step** is a `QuizItem.grade(_:)` over a `QuizAnswer` (typed or
  recognition) that returns right with its preferred spelling, a second attempt with its line, or
  wrong with its correction, with `submitAnswer` and `submitRecognition` kept as the entry points so
  that the tests stand, and then `submitSpeedRoundAnswer` folded in by a scope flag for holding.
  It is best done after Phase 14's driver moves the tests that answer a choice with `submitAnswer`.
- **The full run** passed with 1,176 tests in 115 suites, as at the start of the phase, in English (serial), with one known issue, the bridge
  test's deliberate violation. SwiftLint: 0 violations. `check_docs.py`: 0 problems.
- **On the devices.** Nothing a learner sees changed, so the check was of the moved fixtures alone:
  on the iPhone, with `KONJUGIEREN_QUIZ_FIXTURE` set to `screenshot`, the Quiz tab's Start asked
  machen, ich, Präsens Indikativ, the fixture's first question. The default was removed afterward.
  The iPad was not opened, since no layout changed.

## Phase 13: The Hub and the Store

**Findings:** [S2](#s2), [S7](#s7), and the rest of [S5](#s5). **Depends on:** Phase 12.
**Decisions:** none.

- `QuizHubView`, with a model that computes its rows from one injected date and refreshes when
  the day changes, which also settles the stale row of [C7](#c7) if Phase 7 left it. One card
  modifier for the hub's three kinds of row.
- `Current.resetPractice()` and `hasPracticeToReset`, covering first opens.
- One test of "mastered" on the record, which the Speed Round calls. One helper for days.
  Delete `QuizDraw.questions(level:…)` or give it a caller.
- This phase changes the Quiz tab's code and should not change its look. Compare screenshots of
  the hub before and after, in German and English, on both devices.

**Done when** `QuizView.swift` shows a question and nothing of the hub, the hub's rows are
tested through its model with an injected date, and a learner who has only opened weak verbs can
reset.

**How it differed:**

- **The hub's date is a day's, kept in state.** Phase 7 had left `QuizView` a `hubDay` that
  midnight replaced and an `.id(hubDay)` that redrew the practice rows, while the rows themselves
  still read `.now`. `QuizHubView` now keeps the date in `@State`, sets it again on
  `significantTimeChangeNotification` (midnight, and a change of time zone) and when the scene
  becomes active on another day, and hands it to `QuizHubModel(practice:level:at:)`. A stored date
  is enough because every date the hub shows is a day's: `ReviewSchedule` puts each due date at the
  start of a day, and the streak, the challenge's key, and "yesterday" count days. The hub is
  rebuilt after every quiz, so its date is fresh then too. The challenge row's tap still reads
  `.now`, as Phase 7 made it.
- **What `QuizView` keeps.** The picker's segment (`tabScope`) stays in `QuizView` and reaches the hub
  as a binding, since the hub leaves the hierarchy while a quiz runs, and a segment kept in its own
  state would fall back to All Verbs after each quiz. The navigation stack, the destinations, the
  links' daily session and challenge, and `DailyChallengeLinkView`'s sheet stay too: a link that
  arrives during a quiz is cleared there, and moving its handler into the hub, which is not on
  screen then, would let it start once the quiz ended. `labeledRow`, `SpeedRoundMissLine`,
  `QuizSheet`, and `dotColor` are the question's and stay.
- **The model holds more than the dated rows**: the level's best, whether Sentences has any, and
  the Speed Round's lock, so that the hub's body builds no model of its own. `CustomQuizStatus`
  (in the same file) is the Custom segment's: the hero's line, Start's state, and Start's hint each
  computed `asksAnything` or `firstRoundLength` again, up to three draws' worth a render, and now
  read one value made once, only while that segment shows. `QuizRecordSession.hubDetail` moved to
  the model's file, since the model calls it.
- **The card modifier** is `hubCard()`, private to `QuizHubView.swift`: the yellow at 6%, the
  16-point corner, the 25% rim, and the content shape. The last result's row gained the content
  shape, which only changes where a tap lands on a row that has no action.
- **Reset Practice** is `World.resetPractice()` and `World.hasPracticeToReset` in
  `Models/PracticeReset.swift`. The analytics signal stays in `SettingsView`, since it is the tap's.
  Settings' `hasQuizErrors` state is gone; the row reads the error history from the defaults each
  time Settings draws, and a reset redraws it, since it writes the observed stores.
- **Days.** `VerbDraw.dayNumber` was a third copy of the arithmetic, which the finding did not name,
  and now calls `PracticeRecord.daysBetween` too. Its reference date is a day's start, so the count
  is unchanged. `WidgetSnapshot`'s offset is a fourth, in the widget's code, and was left alone.
- **Tests: 9 new**, 1,185 in 117 suites. `QuizHubModelTests` (five): yesterday's challenge left for
  today's at the change of day, Review's count and line at two dates, the streak at three, the last
  result's days with a clock set back, and the Speed Round's lock with Mastery's line. Nested in
  `QuizTests`, `ResetPracticeTests` (three): a learner who has only opened machen can reset, and
  afterward machen is unopened and still recent; the error history alone offers a reset; each of six
  things the store forgets offers one, and a challenge result does not. `SpeedRoundTests` gained
  `theMasteryPageAndTheSpeedRoundAgreeOnMastered`. **Mutations:** with the model reading `.now` in
  place of its date, the four dated tests failed (12 issues); with `hasPracticeToReset` written as
  Settings' old condition, the weak-verb test failed; with the store's check cut back to the old
  three fields, the six-things test failed three times (the best, the level best, the dismissal);
  with the Speed Round's threshold a box below Mastery's, the agreement test failed. Each was
  restored. Six test lines changed from `questions(level:` to `questions(pool: … .pool`.
- **The full run** passed with 1,185 tests in 117 suites, 2 skipped, in English (serial), with the
  bridge test's one known issue. SwiftLint: 0 violations. `check_docs.py`: 0 problems, with
  README's count raised to 1,185.
- **On the devices.** Before and after, the hub was captured at the top and after three swipes, on
  the Konjugieren iPhone 17 and the Konjugieren iPad Pro 11, each in English and German (`AppleLanguages`
  set for the app, then deleted). Aligned for scroll offset and diffed below the status bar, 11 of
  the 16 pairs matched to the pixel. The other five differed by where a swipe's momentum stopped,
  the pulsing Start symbol, and two first shots taken while the Verbs tab was still fading out; read
  side by side, each showed the same hub. The iPhone shows a last result, six due, and one mistake;
  the iPad has no last result. The iPad was shut down afterward.

## Phase 14: Tests That Prove What They Claim

**Findings:** [T3](#t3), [T4](#t4), [T5](#t5), [T6](#t6), [T7](#t7), [T8](#t8), [T9](#t9),
[G5](#g5). **Depends on:** every phase before it, each of which took the tests of its own
findings. This phase takes what is left. **Decisions:** none.

- Rewrite the six tests of [T3](#t3) and the four of [T4](#t4). For each, break the code under
  test by hand, see the new test fail, and restore the code. Say in the note which mutation each
  was tried against.
- Compute, build, or mark as a tripwire each corpus-coupled number of [T5](#t5).
- One helper file for the fixtures of [T6](#t6): a scoped fresh practice that restores the
  level, a driver that answers a choice with `submitChoice`, and the signal reader. Add the
  guard to `Quiz.submitAnswer` once no test relies on its absence.
- Set the scheme's test language to English and its region to the United States. Confirm that
  `run_tests.sh` then passes on the German simulator, and take `-testLanguage en` out of
  `CLAUDE.md` and this plan's step 2.
- The content checks compare exactly outside Switzerland, in one helper.
- The untested behaviors of [T9](#t9) that no earlier phase covered, and the sweep of
  `StandardVariants`' keys.

**Done when** each rewritten test has failed against its mutation, the suite passes through
`run_tests.sh` with no language flag, and no test in the pedagogy files reads the wall clock for
a date it compares.

**How it differed:**

- **The scoped fresh practice is a Swift Testing trait**, `.freshPractice` (`TestScoping`), on
  `QuizTests`. The 23 suites nested in it inherit it, so each test starts on an empty practice
  record and an empty error history and leaves the quiz level as it found it. The hand resets fell
  from 75 to 10 and the `freshPractice()` copies from 12 to 4, the rest being stores with a
  calendar or a stored record of their own, or in top-level suites. The trait is applied only to the
  serialized `QuizTests`, since its setup and the test's body are separate turns on the main actor,
  and a parallel suite could run another test between them; the top-level suites keep their
  in-body setup. One snag: the test target's approachable concurrency reads a plain async closure
  as `nonisolated(nonsending)`, so the protocol's `performing` parameter must be written
  `@concurrent @Sendable`.
- **Who typed into a choice.** A probe in `submitAnswer` found 49 calls from ten sites, all through
  helpers that typed `correctAnswer` into every question of a default quiz (`RoundTests`,
  `RoundMixTests`, `LeaderboardTests`, `LastResultTests`, `PracticeTests`, `AbandonmentTests`, and
  three of `QuizTests`' own). Each now answers through `QuizDriver`, which taps a choice, names a
  cell for Name the Conjugation, fills a sentence's frame, and continues past a hold. The old path
  had graded the choice's conjugation as if typed and written it to the practice record, which the
  app never does. The guard (`QuizItem.takesTypedAnswer`) then refuses Name the Conjugation as well
  as a choice, and `aTypedAnswerToAChoiceOrANameTheConjugationIsRefused` pins it.
- **What T6 suspected of the error history was not real.** The three before-and-after tests saw 39,
  44, and 44 records in a full run, against a cap of 200. The trait clears the history anyway.
- **T3's six.** `itemsComeRoundInTurnAndNeverTwiceRunning` runs over 100 seeds with five items and
  with two. `aRoundDrawsDistinctStrongVerbs` draws five of six verbs over 100 seeds, and the band
  check moved to `aRoundDrawsStrongVerbsFromTheBand`. `fiveMoreVerbsAreNewWhileTheVerbsLast` takes
  ten verbs over five seeds, so that two rounds must use all ten and a third starts over.
  `aRoundAsksOneSentenceAVerbWhereItCan` draws from kommen's and gehen's sentences alone, over 100
  seeds. `tenMoreAsksEveryChoiceOnceAndThenStartsOver` plays thirteen rounds at Elementary, whose
  twelve choices must all appear before the thirteenth round repeats one; that is also T9's fifth
  behavior. The reviewer's ablaut test became `practiceAloneDrawsFiveDistinctVerbsOfTheGroup` (100
  seeds) and `aMemberIsDrawnOnlyInItsReadingsOfTheGroup`, over a made group in which fahren may be
  asked only in its second reading.
- **T4's four.** `pausingStopsTheClock` had been rewritten by Phase 8. `tenMoreTakesAtMostThreeDueItems`
  (was `aDefaultRoundTakesAtMostThreeDueItems`) leaves six items due on the two rarest strong verbs
  at Advanced, where a round's own draw almost never reaches them, and expects three in each of two
  Ten More rounds, over five seeds, each with a record of its own. Its first version shared one
  record across seeds, so the first seed answered every item and the rest had nothing due.
  `finishingReschedulesTheReminderWhileItIsOn` runs on a Berlin morning before an 18:00 reminder,
  and first confirms that today's reminder is scheduled. `aRoundAnsweredWrongLeavesTheGroupUnknown`
  expects fifteen questions, each recorded wrong.
- **T5.** The 3,572 is `Verb.verbs.count`. The one-verb groups are those whose ablaut collection
  holds one verb. "Fewer than ten in singen's" became every group below the limit. The two-verb round
  is a made group. The 24 became "at most twice the round's fifteen". The three fresh verbs are
  however many the first round left, three questions each.
- **T7.** The scheme's test action has `language = "en"` and `region = "US"`. With the Konjugieren
  iPhone 17 set to German (`de-DE`, `de_DE`), `run_tests.sh` passed 1,196 tests; with the two
  attributes taken out on the same simulator, eight tests failed with 30 issues. The simulator was set
  back to `en-US`, `de-US` and `en_US` afterward. `CLAUDE.md` had no `-testLanguage` instruction left
  (Josh removed it on 2026-11-16), so it now says what the scheme does, and step 2 above no longer
  asks for the flag.
- **T8.** One helper, `GapSentenceTests.expectConjugatorsConjugation`, with `#_sourceLocation`
  forwarded, compares exactly but for case in the north and Austria and respells for Switzerland
  with the app's own `inRegion`. Every bundled sentence and choice passes.
  `theContentCheckRefusesASpellingOfTheWrongRegion` pins muß and weiss failing and muss and weiß
  passing.
- **T9's five.** `noItemIsAskedTwiceRunningAcrossABatch` (a running Speed Round over two items and
  twenty seeds), `theKeysDayIsTheLearnersOwnAtMidnightAndAcrossTimeZones`,
  `aDrawThatCannotAvoidRepeatingAVerbStillAsksFive`, the choices above, and
  `aMixedRoundDrawsOnTheGroupsKnownWhenItIsDrawn` (essen becomes known between rounds of bleiben's
  mix and gives one of the next round's two partner verbs). The key test needed one change to app
  code: `DailyChallenge.dayString(for:timeZone:)` and `Key(date:level:timeZone:)` take a time zone,
  `.current` by default, since the key read `TimeZone.current` and a test could not set it without
  changing the process's.
- **G5.** `konjunktivIIVowels`, `doublets`, and `Doublet` are internal rather than private, so that
  three tests can sweep them: each vowel row's verb still has its shipped vowel and gets the
  alternative, each doublet's base is an unprefixed verb that gets its alternative Präteritum and
  participle, and anerkennen is still encoded joined and gets the split form.
- **The wall clock.** Seven pedagogy files read it for dates they compared: `QuizPracticeTests`,
  `QuizRecordSessionTests`, `QuizRoundMixTests`, `ReviewCardHostTests`, `AchievementTests`,
  `QuizHubTests` (whose last result was "within a minute of now" and is now the quiz's date), and
  one `DailyChallengeTests` record. Each now uses `Date(timeIntervalSince1970: 1_800_000_000)` and
  passes it to the quiz. The move found one test that had passed by accident:
  `reviewAsksTheMostOverdueTenThenTheRest` called `askableCount(from:)` without its `at:`, which
  defaults to `.now`, and its dates had come from the wall clock too. The app always passes the date.
  The rest of the sweep's matches are fallbacks of a `?? .now` or tests that compare no date.
- **Mutations**, each tried against the code under test, the test seen to fail, and the code
  restored (two batches of mutations, with the targeted tests run by `--only-testing`):
  the Speed Round's swap at a cycle's start removed, and its cycle drawn with repeats (the rotation
  test, both ways); `freshFirst` drawing with repeats (the distinct-verbs test and the
  practice-alone test) and ignoring what was asked (the five-more test); the step drawn over every
  reading (the readings test); the sentences' one-a-verb pass removed; the choice ignoring what was
  asked, and refusing to start over (the choice test, both ways); `limit: 10` on Ten More's due
  items; `rescheduleReminders` removed from the end of a daily session; practice alone asking
  nothing; `after: nil` in the quiz's next batch; a mix's partners frozen at the session's first
  round; the content check folding ß on both sides; a renamed vowel row, a renamed doublet, and a
  misspelled anerkennen; the day's formatter ignoring the time zone; the challenge's draw returning
  nothing when it cannot avoid a repeat; and the guard removed. Every test failed against its mutation.
  The recomputed counts of T5 were not mutated, since each now follows the corpus by construction.
- **Tests: 11 new**, 1,196 in 117 suites, 2 skipped. **The full run** passed in English (serial)
  with five known issues, the bridge test's and the four the content-check test expects, in 83
  seconds of testing, against 85 at the phase's start. SwiftLint: 0 violations. `check_docs.py`: 0
  problems, with README's count raised to 1,196 and its files to seventy-seven.
- **On the devices.** Nothing a learner sees changed. The guard refuses only what no view sends, so
  no screen was opened.

## Closing

- Run the full suite, `swiftlint`, and `check_docs.py`.
- Confirm that every finding in this file carries a line: fixed, found not to be real, or left
  with its reason.
- Re-read the phase notes of this plan for anything a phase deferred, and either do it or list
  it in [`docs/roadmap.md`](../docs/roadmap.md).
- Confirm that the Closing's privacy audit in the pedagogy plan and Phase 10's table here agree
  with `Analytics.swift` at HEAD.
- Write what would carry over to Conjuguer and Conjugar, as the two earlier plans' Closings did.
  Most of the findings under "What the Learner Is Taught" concern designs that the siblings will
  port, so the list is worth more here than it was for the browse fixes. Neither sibling is to
  be changed.
- Mark this plan finished in its Status section.

**How it differed:**

- **The checks.** `run_tests.sh` ran 1,196 tests in 117 suites, all passing with the five known
  issues Phase 14 left (the bridge test's deliberate violation and the four the content-check test
  expects), on the Konjugieren iPhone 17. SwiftLint: 0 violations in 326 files. `check_docs.py`: 0
  problems before the Closing's edits, then one from its own new check (below), then 0. The
  Closing changed no Swift, so the suite was not run again.
- **Every finding carries a line.** A scan of the 62 findings for a fixed, settled, or left line,
  then a read of each multi-part finding bullet by bullet, found two gaps. [G4](#g4)'s third bullet
  had no line, though Phase 3 had fixed the comment (`852649d`) without saying so. [P8](#p8)'s
  second and third steps were "left for the Closing". Both now have their lines, and so does
  [S1](#s1)'s remainder. Of the 62, one was ruled rather than fixed ([P4](#p4), surfaces that
  stay), one is partly fixed ([S1](#s1)), and one has a step left ([P8](#p8)). The review's opening,
  which still said "Nothing was fixed", now says that.
- **What the phases deferred.** Each phase's **How it differed** was read in full. Done here:
  P8's third step, adapted (below), and `game_center_setup.md`'s description of mastery, which
  still said "a week or more from its next review". Put in [`docs/release.md`](../docs/release.md)
  step 3: the four pattern achievements' descriptions, which make the same claim, with a draft in
  both languages for Josh to word, since Phase 4 left it to him. Put in
  [`docs/roadmap.md`](../docs/roadmap.md) § Left by the pedagogy fix plan: S1's one submit path,
  with Phase 12's next step; P8's closed enum, with the question of whether `AnalyticsReal` should
  drop a signal outside the list; and `WidgetSnapshot`'s copy of the day arithmetic (Phase 13).
  weben's page (Phase 2) joined the corpus gaps beside the dual paradigms, which it is a case of.
- **P8's third step, adapted.** It asked `check_docs.py` to assert that every signal name and
  value appears in the policy or its pending file. The published policy is prose and names no
  identifier, so most signals would fail forever. The new check holds `feature_architecture.md`
  § Analytics to naming every `AnalyticsName`, `ParameterKey`, and `AnalyticsSource` case in
  backticks, scoped to the section. Its first run failed on `completeQuiz`'s `streak`: the file
  named it in the daily session's section, so a file-wide check would have passed, but the
  Analytics section's quiz row did not. The row now does. `CLAUDE.md` and `project_structure.md`
  say what the script checks.
- **Phase 10's table agrees with `Analytics.swift` at HEAD.** The table was taken at `cc84f66`.
  Since then `Analytics.swift` is unchanged and `AnalyticsAllowList.swift` changed only by Phase
  10's own one-verb rule, which the table includes. Phases 11 to 14 moved two call sites
  (`tapViewLeaderboard` and `tapViewAchievements`, into `QuizHubView`) and rebuilt every
  `QuizScope` initializer, each with the source it had. All 41 `AnalyticsName` cases have a call
  site and a row. Each signal's keys in the allow-list match its row. Every `source` value in a
  row is produced at a call site, a scope, or a widget's link, and the four exceptions to counts
  (`review`, `mistakes`, `ablautMixed`, `speedRound`) are `QuizScope.sendsQuestionCounts`' false
  cases. One width the table does not state: a deeplink's `source` query item is parsed into any
  `AnalyticsSource`, so a hand-made link can send any value on a page or quiz. A source names no
  verb, so Decision 5 holds.
- **The pedagogy plan's Closing audit agrees too, with one qualification.** Its nine signals and
  seven keys are all in `Analytics.swift`, `difficulty` is still retired, and `questionNumber` is
  still `Quiz.questionReached`. The call sites are again 44 signals and the initializer. Its "None
  carries ... a verb" was untrue when written, for a quiz over a one-verb ablaut group
  ([P1](#p1)), and is true at HEAD since Phases 9 and 10. `mastery`, a source added by Phase 4, is
  staged.
- **What Conjuguer found for Konjugieren.** Conjuguer's fix plan finished first, and its Closing
  (2026-11-29, written at `421ed70`) lists nine things its review found that this one did not.
  Each was checked here at HEAD. Two were already done: the overdue record between suites, by
  [T6](#t6)'s trait in Phase 14, and `game_center_setup.md`'s "a week or more", above. One is not
  real here: an empty Return is never submitted, since the field's Return moves to an empty
  blank. Five are confirmed by reading and one is probable, and none was fixed, since the Closing
  changes nothing it was not asked to. Those six are in [`docs/roadmap.md`](../docs/roadmap.md)
  with what was checked.
  **The salt is the one to read first:** the published policy says identifiers are "salted and
  hashed", and `AnalyticsReal` sets no salt. **Josh chose to reword the line (2026-11-29)**, and
  `privacy_policy_pending.md` § Hashed, not salted stages it in both languages.
- **Choices the phases made that Josh may overrule.** None blocks anything. Gathered here so that
  he could rule on them in one sitting. **Josh kept all of them as built on 2026-11-29**, and read
  `lesen.perfekt.1`'s new pair:
  - **Phase 1:** weis for ich weiß goes straight to the correction, since the conjugator marks the
    ß. Forgiving s or ss for a marked ß as spelling would make it a slip.
  - **Phase 2:** fahrt for er fährt, which is ihr's conjugation, gets "That is the conjugation for
    ihr." rather than the weak-verb line.
  - **Phase 3:** werden's ihr werdet is written werdEt, so it raises wird, as the rule says. And
    My Mistakes' empty line, "A question you miss in a quiz waits here until you answer it right
    at the first try in another round."
  - **Phase 4:** a verb opened from the recents (`recent`) does not count as a search. Josh kept
    the same choice for Conjuguer on 2026-11-29. And the Mastery page's intro and the Speed Round's
    lock line, both reworded.
  - **Phase 5:** the line for a custom quiz that asks nothing, "None of these verbs has a
    conjugation in these conjugationgroups in German, so there is nothing to ask."
  - **Phase 7:** D11's "leaving the app" was built as the process ending, not as going to the
    background. If Josh meant backgrounding, that is a scene-phase hook in `QuizView`. And
    `lesen.perfekt.1`'s reworded pair, which Phase 7 asked him to read.

### What Would Carry Over to Conjuguer and Conjugar

Both siblings ported the pedagogy plan and wrote fixes plans of their own on 2026-11-27, each with
a section checking Konjugieren's findings against its own code. So the review's findings need no
list here, as the browse Closing found. Conjuguer's plan is finished. Conjugar's is through Phase
10, with 11 to 13 awaiting Josh and 14 (one shape for a quiz's modes), 15 (the hub and the store),
16 (the tests), and its Closing not started. What follows is what this plan learned beyond the
review's text. Neither sibling's code was read for it beyond the one search named.

- **A hand-edited stored custom quiz crashed the app at launch (Phase 11).** `URLComponents`'
  `percentEncodedQuery` setter traps on a value that is not percent-encoded, and
  `CustomQuiz.init(rawValue:)` set it from the stored value, before the first screen. Both
  siblings' `CustomQuiz.init(rawValue:)` has the same line (a search on 2026-11-29). French and
  Spanish put accents in more infinitives than German puts umlauts, so a hand-edited or migrated
  value meets it sooner. The fix is `URLComponents(string:)`, which percent-encodes an invalid
  character since iOS 17, and the test is the one that seeds `Settings` as the launch reads it.
- **Measure a QR code's list by its percent-encoded link (Phase 11).** An accented letter is six
  bytes in a link. The old test ranked infinitives by UTF-8 letters and passed while the densest
  hundred made no code at all. Conjugar's test reads `link.utf8.count`, which counts the encoded
  link, so check only that its densest list is ranked by the same measure.
- **A collection whose key is a verb (Phase 10).** Eighteen of Konjugieren's ablaut groups hold
  one verb, so `viewCollection` named a verb. Any grouping in a sibling, such as a model,
  whose key is its only verb's infinitive has the same leak in every signal that
  carries it, a view's as well as a quiz's. Conjugar's Phase 10 named no model in a quiz's
  signals; whether a view still does was not checked.
- **Tests that typed into a choice (Phase 14).** A probe in `submitAnswer` found 49 calls from ten
  sites, all helpers that typed `correctAnswer` into every question of a default quiz, which
  graded a choice as typed and wrote it to the practice record, as the app never does. One driver
  that answers each kind as its view does fixed them, and a guard then refused the typed path for
  a choice. Conjugar's Phase 14 (one shape for a quiz's modes) should look for the same before it
  merges submit paths, since this was the precondition Konjugieren's S1 stopped at.
- **What the hub keeps when it gets its own view (Phase 13).** The picker's segment stays with the
  quiz's view and reaches the hub as a binding, since the hub leaves the hierarchy during a quiz
  and its own state would fall back after each one. Link handlers stay too, or a link that arrives
  during a quiz starts its quiz when that one ends. The hub's date is a day's, in `@State`, set
  again on `significantTimeChangeNotification` and on activation on another day. For Conjugar's
  Phase 15, whose hub across midnight Conjuguer's Closing flagged.
- **A scoped test trait applies only to serialized suites (Phase 14).** A `TestScoping` trait's
  setup and the test's body are separate turns on the main actor, so in a parallel suite another
  test can run between them. Under approachable concurrency its `performing` parameter must be
  written `@concurrent @Sendable`. For Conjugar's Phase 16.
- **Mutations that test nothing (Phases 4, 5, and 8).** A `return` on its own line before an
  assignment parsed as `return cardDismissal = date`, which Swift accepts in a `Void` function, so
  the mutation disabled nothing. A sweep that judged each question with the predicate being
  neutralized passed, so the tests now judge by the rule written out. A scheduler test passed
  against the old code because it asserted before the released task ran, and now yields first. A
  default of `at: .now` on a model function let one test read the wall clock unseen. For
  Conjugar's Phase 16.
- **Stage a policy paragraph whole (Phase 10).** The taps bullet had reached its form through six
  phrase changes, and splicing them in order would have left a clause in the middle of the list.
  Conjugar's Phase 11 is awaiting Josh; worth a look before release day there.
