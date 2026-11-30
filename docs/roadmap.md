# Roadmap: growing the verb corpus

The order to execute things in, and what gates what. Written 2026-07-19.

**This file is an index, not a source.** It says *what* to do next and *why that order*; the
*how* lives in the linked prompt or doc, which is authoritative wherever the two disagree. Like
`project_structure.md`, it is a cache, and staleness has a real cost — update it when a step
completes.

## The sequence at a glance

| # | Step | Where | Status | Gated on |
|---|---|---|---|---|
| 1 | Get the Wiktionary snapshot | [`verb_sources.md`](verb_sources.md) | ✅ 2026-07-18 | — |
| 2 | Build the classify-and-verify pipeline | [`verb_classification.md`](verb_classification.md) | ✅ 2026-07-19 | — |
| 3 | Fix what it found in the shipping corpus | [`verb_classification.md`](verb_classification.md) | ✅ 2026-07-19 | — |
| 4 | Regional variety support | [`../plans/regional_variation.md`](../plans/regional_variation.md) | ✅ 2026-07-19 | — |
| 5 | Dual auxiliaries + double-prefix grammar | [`../plans/dual_auxiliary.md`](../plans/dual_auxiliary.md) | ✅ 2026-07-19 | step 4 ✅ |
| 6 | Refactor `fr`: store hits, derive rank | [`verb_sources.md`](verb_sources.md) § "Step 4 in detail" | ✅ 2026-07-19 | — |
| 7 | Import tranche 1: strong bases | [`verb_sources.md`](verb_sources.md) next-steps item 5 | ✅ 2026-07-19 | steps 4–6 ✅; `hi` policy decided |
| 8 | Import tranche 2: prefixed derivatives | [`verb_sources.md`](verb_sources.md) next-steps item 6 | ✅ 2026-07-19 | step 5 ✅; prefix inventory widened |
| 8b | Clear the tranche-2 deferrals | this file, § "The tranche-2 deferrals" | ✅ 2026-07-19 | step 8 ✅ |
| 9 | Import tranche 3: weak stems by frequency | [`verb_sources.md`](verb_sources.md) next-steps item 7 | ⏸ paused by Josh 2026-11-11; importer written and dry-run 2026-11-10 | ✅ the auxiliary screen (Part 6 of [`../plans/fix_reference_defects.md`](../plans/fix_reference_defects.md)); a cutoff, chosen from `verbdata/tranche3_ranked.tsv` |
| 10 | Etymologies **and example sentences**, in one pipeline | [`../plans/uses_etymologies.md`](../plans/uses_etymologies.md) | ✅ 2026-07-23 | phase 0 ✅ |
| 11 | The docs sweep | [`verb_sources.md`](verb_sources.md) next-steps item 9 | ✅ 2026-07-24 | step 10 ✅ |

**Step 9 was held on 2026-11-10 and released the same day.** BBAW's permission (2026-08-26)
unblocked it, but the tranche-2 importer took a verb's auxiliary from kaikki's first-listed one
and its gloss from a separate sense, and nothing tied the two together. That is how aufstehen
shipped "get up" with haben, and Parts 1 and 6 of
[`../plans/fix_reference_defects.md`](../plans/fix_reference_defects.md) ruled 252 verbs to undo
it. The cause is now fixed in `verbdata/auxiliary_screen.py`, which `import_tranche2.py` calls:
`ay` comes from the same kaikki sense as `tn`, and a verb kaikki marks with both auxiliaries,
with a separable and an inseparable verb under one spelling, with a strong and a weak verb under
one spelling, or with a sense that contradicts the lemma's auxiliary is not imported. It goes to
`verbdata/auxiliary_rulings.tsv` as `proposed` rows, and `audit_auxiliaries.py --check` fails
until they are ruled. Screening the shipped corpus as if it were incoming, it flags 125 of the
128 verbs Parts 1 and 6 changed, and the other three were never the importer's.

**The importer exists and has run dry (2026-11-10).** `verbdata/import_tranche3.py` takes the
2,982 verified bare weak and *-ieren* stems, imports `auxiliary_screen` and tranche 2's
normalizer and filters, sets `hi` to a real DWDS count (two-probe verified, fetched under BBAW's
permission at two workers), and picks icons from a keyword map over the gloss. Its header has the
run order. The dry run found **2,505 importable** and wrote them, most frequent first, to
`verbdata/tranche3_ranked.tsv`: the top 100 would land above corpus rank 1,223, the top 500 above
1,809, the top 1,000 above 2,367. `verbdata/tranche3_deferred.txt` holds the rest with reasons:
221 without a verified count, 115 held for an auxiliary ruling (187 proposed rows on a real
run), 132 by tranche 2's quality filters, and two kinds the first dry run exposed. Three
**same-string homographs** (*sondern*, *sieben*, *modern*) defeat the probe gate, because DWDS
counts a lemma string across parts of speech, and *sondern* would have ranked 22nd. Six
**hidden compounds** (*zusammensuchen*, with kaikki's corrupt *gezusammensucht*) arrived as bare
stems.

**Paused by Josh on 2026-11-11.** He does not want to import more verbs at this time, and
will eventually. Do not propose a cutoff, run the import, or re-fetch frequencies unless he asks.
The work is preserved for that day: the importer, the ranked and deferred lists, and the
journal entries of 2026-11-10. The DWDS snapshots in `verbdata/dwds/` are gitignored, so expect
to re-fetch them (about 50 minutes) when the work resumes.

**What step 9 still needs when it resumes.** A cutoff, which is Josh's: the roadmap leaves it to taste, and the
ranked list is what to read. Rows past 600 have not been read by eye for homographs. After a real
import: the doc counts (`check_docs.py` names them), the classifier run, and the step-10 pipeline
for etymologies and sentences, since new verbs have neither. The 2,230 prefixed verbs on bases
tranche 3 adds become tranche 2's work, by re-running `import_tranche2.py` to a fixpoint.

**Step 10 was larger than it looked, and its own doc said otherwise — now settled.**
[`etymology_pipeline.md`](etymology_pipeline.md) led with "COMPLETE — every verb in `Verbs.xml` is
translated" until 2026-07-20. That was true on 2026-07-19 and false hours later, when tranche 1 took
the corpus 990 → 3,572 and left 2,582 verbs with no etymology in either language. **Closed
2026-07-23:** the one-pipeline mine (Phase 4) plus the `integrate` skill's new Mode B (Phase 5,
commit `34e57ab`) folded an etymology into every verb and a corpus-mined sentence into 1,448 of
them. `Etymologies.json` now holds 3,572 keys per language and `ExampleSentences.json` holds 2,438.
`scripts/check_docs.py`'s completeness check, phrased as a self-clearing conditional, now *actively
verifies* the etymology coverage on every run rather than merely policing a stale claim.

**Closed 2026-07-25: every verb has an example sentence.** The paragraph below was true when step
10 finished and stopped being true two days later. Corpus expansion was scoped and rejected in
favour of Claude-authored sentences (journal, 2026-07-24), 1,097 were authored, gated against
`forms.json`, and adversarially reviewed, and the `integrate` merge took `ExampleSentences.json`
to 3,572 entries per language, one per verb (journal, "The integrate merge: every verb in the app
now has an example", 2026-07-25). `verbdata/authored/provenance.json` records which verbs they
were. The paragraph is kept as the record of the gap. It was found still standing on
2026-11-11, when a session repeated its 1,134 as current.

**What step 10 did not finish was a register gap, not a bug.** 1,134 verbs shipped an etymology but no
example sentence, listed in `verbdata/no_corpus_example.txt` (995 with no corpus candidate at all,
141 whose candidates were all unusable — 34 of those only for the 55-word ceiling). The mined texts
are literary and historical; the un-attested verbs are administrative, commercial, and technical
vocabulary those authors never wrote. Closing it is corpus **expansion** followed by a re-mine
(another Phase 4 pass over the same machinery), which is the next feature but is deliberately *not*
part of the docs sweep. See [`../plans/uses_etymologies.md`](../plans/uses_etymologies.md)
Phase 5 for the shape of what to add.

### These step numbers are not `verb_sources.md`'s numbers

The Where column points into that file's numbered "Recommended next steps" list, and from step 6
onward the two numberings are offset by one. The collision is worth stating outright because it
lands on the two items most likely to be discussed together: **roadmap step 9** is the blocked
tranche-3 import, while **`verb_sources.md` item 9** is the docs sweep, which is roadmap
step 11 and is not blocked by anything.

| roadmap step | `verb_sources.md` item | What |
|---|---|---|
| 1 | 1 | Get the kaikki snapshot |
| 2, 3 | 2 | Build the pipeline, then fix what it found |
| 4, 5 | 3 | The two model passes, in that order |
| 6 | 4 | `fr` → `hi` |
| 7 | 5 | Tranche 1: strong bases |
| 8 | 6 | Tranche 2: prefixed derivatives |
| 8b | — | Clear the tranche-2 deferrals |
| 9 | 7 | Tranche 3: weak stems by frequency |
| 10 | 8 | Etymologies **and example sentences**, one pipeline |
| 11 | 9 | The docs sweep |

The offset is not a mistake in either file. The roadmap splits some of `verb_sources.md`'s items
because they gate each other — its steps 4 and 5 are one item there, and their *order* is the
whole point — and 8b has no counterpart at all, having been discovered only once step 8 ran.
`verb_sources.md` is the source for what each item requires; this file is the source for the order
and the gating. Where they disagree on *how*, that file wins.

## The one check that runs through all of it

Every step from 4 onward is verified the same way. The classify-and-verify pipeline compares the
app against Wiktionary for 3,567 shipping verbs, and the corpus currently stands at **4 verbs at
odds, 99.9% verified** (7 until 2026-11-10, when bedürfen and vermögen were fixed, and 5 until
schaffen gained its strong reading the same day).

**Rebuild `candidates.json` first, every time.** The recipe below starts with `build_candidates.py`
for a reason that is invisible until it bites: `alreadyShipping` is computed there and baked into
the file, not read from `Verbs.xml` by the classifier. Re-running only the classifier after an
import therefore re-derives the newly shipped verbs as though they were incoming, and the
already-shipping population — the regression oracle the at-odds count is measured over — silently
stays at its old size. Step 8b hit this and read a stale 3,378 twice before noticing.

**The metric changed on 2026-07-19 and is now stricter, so do not compare it to older figures.**
It used to count only verbs the classifier could not verify at all, plus verbs whose repair needed
an ablaut group that does not ship. It missed a third and larger category: a verb whose shipped
encoding failed but which the classifier rescued using a group that *already* ships was reported
verified while the app conjugated it wrongly. That hid 67 broken verbs, all now fixed. The
`shippedEncodingFailed` flag on each classification is what closed the gap.

```bash
python3 verbdata/build_candidates.py --include-existing

TEST_RUNNER_KONJUGIEREN_CLASSIFY_IN="$PWD/verbdata/candidates.json" \
TEST_RUNNER_KONJUGIEREN_CLASSIFY_OUT="$PWD/verbdata/classification.json" \
xcodebuild -project Konjugieren.xcodeproj -scheme Konjugieren \
  -destination 'platform=iOS Simulator,name=Konjugieren iPhone 17' -parallel-testing-enabled NO test \
  -only-testing:KonjugierenTests/VerbClassificationTests

python3 verbdata/summarize_classification.py
```

Baseline it before starting a step, re-run it after. **It should never rise.** The one legitimate
exception is a verb added to `verbdata/wiktionary_defects.json`, where the app is right and
Wiktionary is wrong; those are subtracted, so the reported number still must not rise. If it does,
something regressed — find it before continuing.

The 294 MB kaikki snapshot is gitignored; `verbdata/README.md` has the SHA-256 and the
re-download recipe if it is missing.

## What to hand a fresh session

Each of these is enough to start. The prompts are written to be self-contained.

**Step 4 — regional variety**

> Please execute `plans/regional_variation.md`.

**Step 5 — dual auxiliaries**

> Please execute `plans/dual_auxiliary.md`. It assumes `plans/regional_variation.md` has
> already run; it has, on 2026-07-19. Read "Regional before dual-auxiliary" below first: it
> records the exact post-step-4 state of the `ay` attribute and the three `ay="r"` verbs you must
> not disturb.

**Prefix coverage in the Families tab** — executed 2026-07-19, commit `08a5e93`.

**Step 8b — clear the tranche-2 deferrals** — done 2026-07-19. See "The tranche-2 deferrals" below
for what it cleared, what it deliberately left excluded, and the 11 verbs still waiting on an
ablaut group (was 26 until the classifier learned to try shipping groups on 2026-07-20).

## The tranche-2 deferrals

**Cleared on 2026-07-19.** Step 8 left four groups behind; step 8b imported 189 of them, taking
the corpus from 3,383 to **3,572**, and reduced `verbdata/tranche2_deferred.txt` from 270 rows to
78. The at-odds count held at 8 through every pass.

What remains in that file is 78 verbs in four groups, and **52 of them are deliberate exclusions
that should stay excluded**, not gaps:

- **31 verbs whose every gloss points at another entry** — *benützen* is "alternative form of
  benutzen", *heraufgehen* is "alternative form of raufgehen". The entry they point at is already
  in the corpus, so importing these would ship the same verb twice under two spellings.
- **18 archaic or pre-1996 spellings** — the `bey-` and `auß-` ones, plus four the lemma does not
  betray at all: *radfahren*, *probefahren*, *spazierengehen* and *maschineschreiben* are
  compounds the 1996 reform split into two words, and only kaikki's gloss says so.
- **3 Swiss ss-spellings** whose sharp-s twin already ships. Swiss rendering is a display
  transform, never stored.
- **26 verbs needing an ablaut group that does not ship** — down from 182, and this is the only
  one of the four that is a real gap. The residue is now mostly singletons; see below.

The other two deferral groups are gone entirely. **The 36 verbs that "lost their translation to
normalization" no longer exist as a category**: the normalizer now falls through to later glosses,
which rescued 24; fifteen more are written by hand in `HAND_TRANSLATIONS`; the rest turned out to
be the reform casualties above. **The dual-auxiliary worklist is unchanged in kind but has grown**
to 193 rows, 17 of them added by 8b's import — see below.

### What collapsed the 182, and why it was worth doing in the classifier

Nearly all of them were a shipping group seen through an ablaut region one consonant too narrow —
*abbeissen* proposed as `b^ei^ssen`/`I` where the corpus writes *reißen* as `r^eiß^en`/`Iss`. The
technique for spotting that is `adding_verbs.md` § "Widen the region before you propose a new
group", but the fix belongs in `VerbClassificationTests.swift`, not in 182 hand edits: the
classifier enumerated regions shortest-first and **returned on the first one that verified**, so
the narrow encoding won before the wide one was ever tried. Preferring a region whose group
matches something already shipping, and keeping shortest-first only as the tiebreak, took the
count from 233 to 89 in one run. Two smaller classifier fixes took it to 37, and the import to 26.

Full-table verification is what makes preferring reuse safe: a region only reaches the comparison
once it is known to conjugate the whole verb correctly, so both encodings are already right and
the choice between them is about which data the corpus has to carry.

### Two things in the shipping data that were blocking reuse

- **`haben`'s ablaut group was nine full-word overrides** (`hATte*`, `hÄTte*`, …) spelling out by
  hand what the mixed family already derives from `A,a2s,a3s|AT,bA|ÄT,dA`. An override bakes in
  the literal word, so no prefixed derivative could reuse it, and *anhaben*, *aufhaben* and 21
  others each wanted a private group describing exactly that pattern. Rewritten; all 210 tests
  pass, which matters more here than usual because `haben` is the auxiliary in every compound
  conjugation in the app.
- **`treten`'s group carries `ET,pp`, a replacement identical to the region it replaces.** It
  spells no new letters and exists only to mark the region for the mixed-case highlighting
  convention — `ConjugatorTests` pins `getrETen` deliberately. `minimize` correctly drops such an
  entry from a *proposal*, and that asymmetry alone kept 20 derivatives from matching a group they
  conjugate identically to. Fixed by ignoring identity replacements when comparing, so the
  derivatives inherit the family's highlighting instead. The shipping group and its pinned test
  are untouched.

### Still open

- **26 verbs need a genuinely new ablaut group.** Mostly singletons now. The largest cluster is 8
  verbs on `I,b1p,b3p,dA,pp|IE,b1s,b2p,b2s,b3s` — *anschreien*, *anspeien*, *aufschreien*. That
  was diagnosed as the missing vowel-stem `-n` rule. **Cleared 2026-07-20**, though it took three
  fixes rather than one: the `-n` rule, then generalizing it to any ending-initial `e`, then
  teaching the classifier to try shipping groups against the full table before inventing one. The
  category fell from 26 verbs to **11**. See "Known gaps" below. The rest need judgment one verb
  at a time.
- ~~**193 verbs are dual-auxiliary and ship one reading.**~~ **Closed 2026-11-10.**
  `verbdata/tranche2_dual_auxiliary.txt` was the worklist, and it is history now: frozen, no
  longer written, and every row of it that still ships has been ruled. **The current record is
  `verbdata/auxiliary_rulings.tsv`**, 332 readings of 252 verbs, each with a source, checked by
  `python3 verbdata/audit_auxiliaries.py --check` and pinned by `ConjugatorTests.ruledAuxiliary`.
  The importer no longer ships a dual-auxiliary verb with one reading at all. It holds the verb
  back and proposes its readings in the rulings file as `proposed` rows, which fail `--check`
  until a session rules them. See step 9 above. (The file's history, kept for the lesson: it
  was written as a union because a verb that ships is skipped by the classifier and can never
  be rediscovered, after step 8b's first re-run overwrote 176 rows of history with 17.)
- **bevorstehen is the one tranche-2 verb the screen holds back today.** The old rule would have
  shipped it with one reading. `import_tranche2.py --check` lists it in `tranche2_deferred.txt`
  as needing an auxiliary ruling, and a real run would propose it. Fourteen more derivatives
  pass the screen and would import. Nothing is scheduled to import them.
- **~28 verbs still fail the prefix check** — mostly noun and adjective compounds whose participle
  gives no usable evidence (*arschkriechen*, *bauchreden*).
- **Derivatives of the override bases are unblocked in `Conjugator` and still blocked in the
  classifier** (2026-11-10). Until Part 2 of `plans/fix_reference_defects.md`, a full override
  dropped the derivative's prefix, so no derivative of tun, essen, werden, können, or the other
  modals could ship correctly. `Conjugator` now restores the prefix, and removes an override
  participle's ge- after an inseparable one (ver + tan). But 94 incoming candidates on those
  bases remain `unverified` (38 on können, 28 on tun, 9 on essen, 8 on wollen, 4 each on müssen
  and werden, 3 on dürfen and mögen; among them *abtun*, *aufessen*, *loswerden*), because the classifier never proposes an override group:
  `derive` falls back to weak and emits *abtute* and *aufesst*. The missing hypothesis is "try the
  base verb's own group", which the shipping-group retry would supply if it ran for them. Not
  part of that plan, which imports nothing. They are not in `tranche2_deferred.txt`, which lists
  only verbs that verified.

Unlike the dual-auxiliary list, `verbdata/tranche2_deferred.txt` is **recomputed on every run**,
so it always describes the current corpus. Regenerate it with
`python3 verbdata/import_tranche2.py --check`.

The importer must still be run to a **fixpoint**, not once, because a double-prefix verb such as
*hineinversetzen* needs its inner base (*versetzen*) to ship before any hypothesis proposes
separating the outer element. Step 8b's second pass returned nothing new.

### The translations, spot-read

The roadmap called reading the ~2,300 machine-normalized translations the highest-value review
left, and it was right, though not for the reason it gave. The thin ones (*untergehen* as bare
"set") are mostly honest: kaikki offers nothing better. The real defect was a wrong assumption
stated as a comment — that a semicolon inside a kaikki gloss separates distinct senses. It
separates near-*synonyms*; distinct senses get their own gloss. So the rule kept only the text
before the first semicolon and, worse, kept whichever synonym kaikki happened to list first.
*aufbleiben*, glossed "to wake; to stay awake; to stay up", shipped as **"wake"** — which is not
what *aufbleiben* means. 106 shipped translations were rewritten; all but one are strictly
additive, and the exception replaced a leaked pointer with a real translation.

`--retranslate` re-runs the current rules over the translations the importer generated, and only
those. Ownership is decided by two conditions that both have to hold: `hp="y"`, and the old rule
reproducing what ships. Neither works alone — `hp` sweeps in tranche 1's hand-written translations
(it would have replaced *leihen*'s "lend, borrow" with a bare "borrow"), and the fingerprint alone
sweeps in the original 990, where a translation short enough to be obvious is one the rule
reproduces by coincidence (*wollen*'s "want" would have become "want, wish, desire, demand").

## Why this order

Three constraints produce it, and each was learned the expensive way.

**Fix the engine before importing.** The pipeline's proposed ablaut groups worked *around*
`Conjugator`'s defects. Importing first would have baked those workarounds into hundreds of
verbs, and fixing the engine afterward would have broken every one. Confirmed by measurement:
after the fixes, the same run needed 213 new ablaut groups instead of 346, from 34 distinct
patterns instead of 52.

**Model before data.** Steps 4 and 5 both reshape `Verbs.xml`, `VerbParser`, and `Verb`.
Migrating 990 verbs is cheap; migrating 7,700 is not.

**Regional before dual-auxiliary.** Both write into the `ay` attribute with different theories
of what it means — variation by *where the speaker lives* versus variation by *what the verb
means*. Running them in the other order means migrating the same attribute twice, with the
second pass having to undo the first's assumptions.

Step 4 has now run, so the state a step-5 session inherits is concrete, and worth reading before
touching `Verbs.xml`:

- `ay` legally takes `h|s|r`; the DTD was widened. `r` means "regionally conditioned" and is
  owned by exactly three verbs: *stehen*, *sitzen*, *liegen*. `VerbParser` maps `ay="r"` to a
  `Verb.auxiliaryIsRegional` flag and leaves the stored auxiliary at `haben`, which is what keeps
  `Conjugator` region-free.
- Those three prefixed derivatives (*bestehen*, *verstehen*, *besitzen*, *entstehen*, …) were
  deliberately **not** marked regional. They have lexicalized away from the positional sense that
  takes southern *sein* (*bestehen* = to pass, not to be standing), so step 5 should treat them on
  their own merits, not by analogy to the base.
- Step 4 added `Conjugator.conjugate(…, auxiliary: Auxiliary? = nil)` and a `RegionalConjugator`
  display wrapper precisely so a per-reading auxiliary can be expressed without making `Conjugator`
  itself region- or reading-aware. Step 5's dual-auxiliary readings should **reuse** that seam, not
  reinvent it, and must leave the three `ay="r"` verbs alone — their alternation is regional, not
  by meaning.

## The formerly blocked one

**Unblocked 2026-08-26.** BBAW granted permission; see the outcome section at the top of
[`dwds_permission_email.md`](dwds_permission_email.md) for the reply and the three things it
settles. The whole corpus was re-fetched that day, so `hp="y"` is retired from every verb the
fetch could measure, and step 9 may now rank the weak tail by measured frequency. Everything
below is the reasoning from the blocked period, kept because it explains why the corpus carried
estimates at all and what the cleanup was designed to be.

Step 9 needs frequency ranks for thousands of weak verbs, and DWDS is the only good German
frequency source. BBAW reserves § 44b UrhG, so bulk querying and shipping derived ranks needs
written permission. The request went to `dwds@bbaw.de` on 2026-07-19; see
[`dwds_permission_email.md`](dwds_permission_email.md).

**It blocks step 9 outright, and now touches steps 7 and 8 too.** Those two are defined by
membership — the strong bases, the prefixed derivatives — not by frequency order, so their
*selection* needs no reply. But step 6 changed what an import must supply: `hi` is `#REQUIRED`
and holds a raw DWDS count, which cannot be assigned by judgment the way the old `fr` rank could.
Every imported verb therefore needs either a real count or an explicitly provisional one.

**Decided 2026-07-19: import with provisional counts.** Josh chose this over waiting for BBAW
(unbounded) and over querying just the tranche (~174 requests, a § 44b judgment call nobody here
is qualified to make). Imported verbs get an `hi` placed by editorial judgment and marked
`hp="y"`; when permission arrives, re-query with probes, replace `hi`, drop `hp`. Step 6 stored
counts rather than ranks precisely so that cleanup is one line per verb.

The cost, stated plainly: the corpus's displayed ranks are approximate until real counts land,
because the rank is derived globally and a misplaced new verb shifts its neighbours.

**A DWDS credit line was also waiting on that reply, and landed with it.** Decided 2026-07-20:
`creditsText` gained a `Verb Data` section crediting Wiktionary and kaikki.org, because CC BY-SA
obliges it unilaterally and the derived data already ships. DWDS was deliberately *not* given a
parallel section, on the reasoning that the outstanding request might change both what the app
may ship and how the credit should read, so writing one early would presume an answer. That
reasoning was vindicated: BBAW supplied wording of its own, which differs from the guess the
request proposed. `creditsText` now carries a `Verb Frequency` section in BBAW's wording, in both
localizations.

Two constraints on how estimates are formed:

- **Place them against real counts, not in the abstract.** Pick shipping verbs you judge
  comparable and take a value between their `hi` values. Round numbers like `100000` land the verb
  wherever that happens to fall, which is not a judgment about anything.
- **Do not consult Leipzig's numbers, even informally.** It was evaluated and rejected on
  2026-07-19 — see `verb_sources.md` — and its API data is CC BY-NC. An estimate "informed by"
  their measurements is still derived from them; the fact that a human retypes the number in
  between does not change that. The rejection is not merely that the numbers are bad, though they
  are; it is that they are not ours to ship.

## Known gaps that are nobody's step yet

Small things the pipeline surfaced that no plan currently owns. None blocks the sequence.

- **Dual paradigms: decided, unscheduled.** Wrinkle 1 in `verb_sources.md`, resolved
  **2026-07-25** in favor of **extending the model** so a verb can carry two parallel paradigms,
  rather than continuing to pick one editorially per verb. **111 of 3,572 shipping verbs (3.1%)**
  are affected, 35 of them in the 1,097 authored-example gap set — *abhauen* (abhaute/abhieb),
  *absenden* (absandte/absendete), *aufsaugen* (aufsaugte/aufsog), *anwenden*
  (anwandte/anwendete). Comparable in size to the dual-auxiliary pass, and it wants the same
  treatment: its own prompt doc, on the `plans/dual_auxiliary.md` model. The `<reading>`
  mechanism cannot be reused, because readings distinguish *meanings* and this is one meaning with
  two form sets. `Quiz` needs no design change; its `acceptableAnswers` is already a `Set`.
  Prompted by the example-sentence gate, where 9 misses turned out to be authors writing the
  paradigm the app does not ship. Full analysis in `verb_sources.md` wrinkle 1.

  **The 111 undercounts derivatives** (2026-11-10, Part 4 of `plans/fix_reference_defects.md`).
  It was measured from kaikki `forms`, and kaikki often lists one paradigm for a derivative whose
  base carries two. The shipped example sentences show the class directly: *wenden* (wandte),
  *verglimmen* (verglomm), and *klieben* (klob) are in the measured set, while *voraussenden*
  (sandte voraus) and the three *saugen* derivatives *absaugen*, *einsaugen*, and *festsaugen*
  (saugte) are not, though senden and saugen are. Those sentences are correct and stay. When the
  model is built, take the scope from the base verbs as well as from each derivative's own record.

  **schaffen is not one of them.** "Am Anfang schuf Gott Himmel und Erde" shows a *second
  meaning*, not a second paradigm. *schaffen* "create" is strong (schuf, geschaffen) and
  *schaffen* "manage, accomplish" is weak (schaffte, geschafft), so it wants two readings, the
  hängen shape. **Done 2026-11-10:** strong "create, bring about" is now the first reading and
  weak "manage, accomplish" the second, and schaffen left the at-odds count (5 → 4).
- **Part 6's leftovers** (2026-11-10, `plans/fix_reference_defects.md`). The auxiliary rulings
  finished with every listed verb ruled and these left open, each by a recorded decision. They
  live nowhere else but that plan's review list, so they are gathered here.
  - ~~**schaffen's strong reading, plan step 6a.**~~ **Done 2026-11-10**, the same day it was
    deferred. The deferral rested on a stale claim (below) that the strong reading needed an
    ablaut group that does not ship. The `schaffen` group had shipped all along, on erschaffen.
    "create, bring about" now leads, and the at-odds count fell to 4.
  - **Five family splits not made, the anhängen shape:** schleifen (strong "grind" beside weak
    "drag"), bleichen and ausbleichen (weak "bleach" beside strong "fade", *ist geblichen*), and
    schwellen and aufschwellen (strong "swell" beside weak "make swell"). Each kept one reading
    under the away-mode defaults, and Josh confirmed it. Adding the other verb is a reading with
    its own family, as anhängen did.
  - **Example sentences that do not illustrate their gloss:** anstehen (the sentence is "befit"),
    dafürstehen (*für etwas stehen* written apart), nachschieben (the sentence is "add
    afterwards"), überschießen (the sentence is intransitive), and ablaufen, whose sentence needs
    "proceed" while the commonest sense is "expire". These belong to the example pipeline.
  - **Seven verbs kept as shipped for want of any readable source:** zertreiben, überschießen,
    zusammenstreben, umeinanderstehen, hinrücken, rückdrehen, mitfolgen. Their rulings rows say
    "deferred". A session that finds a source can rule them like any other.
  - **The auxiliary screen flags 66 single-reading verbs that no ruling touched.** Screening the
    shipped corpus as if incoming (see step 9) held back 109 untouched verbs, 43 of them already
    with two readings. Of the other 66, most are separability homographs like übersetzen whose
    second verb is not modelled (*durchschauen*, *umfassen*, *wiederholen*, *überlegen*) and
    noise from the motion inference (*versagen* "fail", *überhandnehmen* "get out of hand").
    A few may be real errors: *rübermachen* "travel to a place in another country" ships haben
    on an intransitive sense of motion, which suggests sein, though no dictionary was checked.
    Not swept, by the plan's rule to raise such finds rather than sweep for them.
    **Two were fixed 2026-11-10:** *bereitstehen* and *näherstehen*, *stehen* derivatives that
    shipped sein because kaikki gives sein only, now take haben (DWDS *hat bereitgestanden*, *hat
    nähergestanden*). The screen's state-or-posture test, added for tranche 3, surfaced them. `import_tranche2.py --check --screen` lists any of them.
- **`mahlen` and `spalten`** — weak Präteritum with strong participle (*mahlte*, but
  *gemahlen*). Neither the mixed family nor the weak family fits. Wrinkle 4 in
  `verb_sources.md`; needs a new family or a full-override ablaut group. Step 7 confirmed the
  diagnosis and left both out: kaikki lists *only* the strong participle for these two, so
  nothing verifies. *salzen* looks identical but kaikki also lists the weak *gesalzt*, so it
  verified weak and shipped weak. **The mechanism exists as of 2026-11-10** (defect plan Part
  7): backen, hauen, and salzen are now mixed verbs (`fa="m"`) on groups of their own that hold
  only a participle override (`gebackEN*,pp`), and their 15 derivatives share them. mahlen and
  spalten can be imported the same way, as two more groups. Importing them is still not
  scheduled. The classifier does not propose such a group, so import them by hand and check the
  participle against a dictionary, not against the classifier's verdict.
- ~~**A strong verb whose stem ends in a vowel takes `-n`, not `-en`.**~~ **Fixed 2026-07-20**
  in `Conjugator.absorbsEnEnding`. A stem ending in `-e` absorbs the `e` of an `-en` ending:
  *wir schrien*, not *schrieen*, and *geschrien*, not *geschrieen*. Both doubled forms were
  correct before the 1996 reform, which is why sources disagree. The test is on the **stem**, not
  the infinitive as `hasSyllabicStamm` does for `-ern`/`-eln`, because the `e` appears only after
  ablaut: *schreien*'s Präsens stem is *schrei* and takes the full ending (*wir schreien*), while
  its Präteritum stem is *schrie*. It is lowercased before testing, since an ablauted stem carries
  its replacement in uppercase (`schrIE`). *schreien*'s group dropped its full-override participle
  (`IE,bA,dA|geschrIEn*,pp` → `IE,bA,dA,pp`), and *verschreien* was fixed onto it.

  **Generalized the same day, which is what actually settled it.** The first cut scoped the rule
  to the `-en` ending, and *schreien* went on failing the oracle over its Konjunktiv II: Wiktionary
  gives *schrie / schriest / schrie / schrien / schriet / schrien*, identical to the indicative,
  while the app produced *schriee / schrieest / …*. That looked like an editorial disagreement and
  was written up as one. It was not. It is the same orthographic rule scoped too narrowly: a stem
  ending in `-e` absorbs an **ending-initial** `e`, not merely the `e` of `-en`. So *schrie* + *e*
  is *schrie*, *schrie* + *est* is *schriest*. Generalizing it made *schreien* verify with the
  encoding it ships, took the at-odds count from 8 to **7**, and emptied the "shipping strong verb
  needing an ablaut group that does not ship" category, which had stood at 1.

  Evidence for the contracted paradigm, since it changed a pinned test expectation: de.wiktionary's
  `Flexion:schreien` gives it with no alternatives and no *selten* marking, English Wiktionary
  agrees, kaikki shows *speien* parallel (*spie*), and *schriee* occurs zero times in the 17 MB
  corpus. A weak verb shows the same absorption independently: *ich knie*, not *ich kniee*.

  **The eight derivatives then needed a third fix, in the classifier.** Even with the rule
  generalized they went on proposing `I,b1p,b3p,dA,pp|IE,b1s,b2p,b2s,b3s`, because `derive`
  computes each slot's replacement by string arithmetic and takes the shortest that lands: `I`
  from *schrien*, since *schr* + `I` + *en* spells it, but `IE` from *schrie*, where no ending
  follows. That split verifies and matches nothing. Step 8b's preference could not discriminate,
  since both candidates use the same region, `ei`.

  The fix generalizes 8b's principle one step further: before fabricating a group, **try the
  shipping groups themselves against the full table**. It runs only where the classifier would
  otherwise invent one, a few dozen verbs per run rather than all 9,217, so it cost 4 seconds.
  Incoming verbs needing a new group fell **37 → 18** and proposed patterns **23 → 14**;
  `tranche2_deferred.txt`'s ablaut-group category fell **26 → 11**. Four clusters collapsed,
  only one of which was the target: the *schreien* eight, plus *gutgehen*/*schiefgehen*,
  *unterbleiben*/*zubleiben*, and *festwachsen*/*widerfahren*.

  **The duplicate group was then merged.** With the override gone, `schreien`'s group was
  byte-identical to `bleiben`'s (`IE,bA,dA,pp`), carrying 2 verbs against 126, and the classifier
  had already started assigning the family to `bleiben` as alphabetically first among equals.
  *schreien* and *verschreien* were repointed, the group retired, and the ablaut inventory went
  **73 → 72**.

  The merge was user-facing, so it was not a pure deletion. Each group has an
  `AblautGroupInfo.<name>` description and a browsable entry in the Families tab, and *schreien*'s
  taught something *bleiben*'s did not: "Contracted participle: $schrEIen$ → $schrIE$ →
  $geschrIEn$. The -en contracts to -n." That sentence was folded into `bleiben`'s description in
  both languages rather than dropped, since it explains the rule `absorbsLeadingE` implements.
  Retiring a group is only safe when its teaching survives the move.
- **Three ablaut groups are wrong** — *schaffen*, *schreien*, *vergleichen* verify only via a
  group that does not ship, and remain unexamined. *hängen* was the fourth and is fixed: it was a
  `dual_auxiliary.md` class-4 verb and now ships two readings. **Corrected 2026-11-10:** only
  *vergleichen* is left. *schreien* was fixed on 2026-07-20 (above), and *schaffen* never lacked
  a group: the `schaffen` group shipped with erschaffen, and what the verb lacked was a strong
  reading, now added. This entry went stale in two places at once, and a session believed it.
  **Corrected 2026-11-13:** none is left. *vergleichen* now takes `gleichen`'s group (`streichen`,
  with the region `eich`), found again by Phase 1 of `plans/pedagogy_implementation.md`, which also
  found *scheiden* encoded `sch^eid^en` (schie, geschien). The classifier never flagged *scheiden*
  because it skips verbs with more than one reading.
- **Two verbs are editorially ambiguous** — *helfen* (Wiktionary's *hülfe* against the shipped
  *hälfe*) and *verstoßen* (the shipped Präsens umlaut *du verstößt* against a table without it).
  Both need a human to pick, not more code. **Settled for helfen 2026-11-13:** Duden gives both
  *hälfe* and *hülfe*. The verb page keeps *hälfe*, and the quiz accepts both (`StandardVariants`,
  row D1 of `plans/pedagogy_phase1_variant_audit.md`).
- ~~**A bulk DWDS fetch still needs probe generation.**~~ **Reconsidered 2026-08-26**, when the
  corpus-wide fetch actually ran. Probes are the repair, not the first move. The gate already
  catches the failure a bare infinitive causes, because a contaminated answer comes back under a
  *different* lemma, so one bare pass plus a probed second pass over whatever quarantines is
  cheaper than generating 7,000 probes up front and gives the same guarantee. Generate probes for
  the quarantine list, not for the corpus. The paragraph below is the original reasoning.
- **A bulk DWDS fetch still needs probe generation.** Querying a bare infinitive silently
  resolves a verb that is also an adjective or noun to the wrong word — *runden* scored as
  *rund*. Eight such verbs were found and repaired on 2026-07-19, and the script now **refuses to
  write** a contaminated row rather than warning about it (verified live against all eight). What
  remains is generating the probes themselves for an import, which belongs to the import step:
  kaikki's `forms[]` carries `perfektpartizip` and `präsensIndikativ.ts` for every candidate, so
  no `Conjugator` round-trip is needed. Supply two probes per lemma and the gate cross-checks
  them against each other.
- ~~**747 incoming verbs are blocked on the prefix inventory.**~~ **Fixed 2026-07-19**, in the
  classifier, during step 8. The inventory was derived from the prefixes 1,068 shipping verbs
  happened to use, so nothing proposed separating *weg*, *nieder*, *tot* or *acht*. But the
  evidence was already in the data: German infixes the participle's *ge-* **after** a separable
  first element, so wherever Wiktionary writes *ge-* somewhere other than the front, the text
  before it names the element. Reading the head off each participle needs no inventory and no
  maintenance, and it generalizes past particles to the adjective and noun compounds that behave
  identically — *kaputtgemacht*, *achtgegeben*, *eisgelaufen*. The queue fell 747 → 28 and
  incoming verification rose 84.4% → 94.6%. `Prefix` already carried an arbitrary string, so no
  shipping code changed.
- **Wiktionary auto-generates weak conjugation tables, and the pipeline cannot tell.** Found
  2026-07-20. English Wiktionary emits a default *weak* table for any verb page nobody supplied a
  strong template for, producing non-words: *angelest* for *anlesen*, *aufgewascht* for
  *aufwaschen*, while the base entries (*lesen*, *waschen*) stay correctly strong. kaikki extracts
  it faithfully, the classifier hypothesizes weak, the comparison matches exactly, and the verb
  ships wrong with a clean bill of health. **"Verified" means "agrees with Wiktionary", not
  "correct"**, and nothing inside the pipeline distinguishes the two. Eleven such verbs were
  repaired and are listed in `verbdata/wiktionary_defects.json`, which
  `summarize_classification.py` now subtracts from the at-odds count, since fixing them raises it.
  Arbitration used **German** Wiktionary's `{{Deutsch Verb Übersicht}}` box, which is
  independently edited. The triage discriminator: a weak derivative of a strong base is normally
  denominal or deadjectival (*umringen* from *Ring*, *bemitleiden* from *Mitleid*) and genuinely
  weak; a transparent prefix + strong verb compound encoded weak is the defect. Twenty-two of the
  thirty-eight candidates were vindicated this way.

  **The incoming pool was screened the same day and is nearly clean: one instance,
  *rauswaschen*, which is not yet shipping.** Method and dead ends are recorded in
  `wiktionary_defects.json` under `_screen_of_incoming_pool`; two are worth knowing before
  repeating the work. kaikki's own class tag cannot flag this, because the tag is emitted by the
  strong template a corrupt page is missing, so the metadata that would identify the defect is
  absent for the same reason the defect exists. And de.wiktionary does not categorize verbs as
  strong or weak, so there is no category to intersect; de.wikipedia's "Liste starker Verben" is
  the usable net, once you notice it bolds weak causatives beside their strong relatives
  (*tränken* beside *trinken*). The residual blind spot: a **bare** strong verb with a corrupt
  page has no prefix and no base to compare against, and is caught only if that list names it.
- **Three modals resist the pipeline** — *sollen*, *bedürfen*, *vermögen* use full-override
  ablaut groups the classifier cannot derive. Probably correct as shipped; unverified.
  **Corrected 2026-11-10:** two of the three were not correct. bedürfen and vermögen lost their
  prefix under the override (ich darf, ich mag), and the classifier rescued each with a different
  encoding, which is why both sat in the at-odds count. Part 2 of
  `plans/fix_reference_defects.md` fixed the cause, both now verify on their shipped encoding,
  and the at-odds count fell from 7 to 5.
- ~~**`plans/prefix_coverage.md` is written and not executed.**~~ **Executed 2026-07-19**,
  commit `08a5e93`. The Families tab bucketed verbs into a hand-curated prefix list, so 923 verbs
  the app conjugates correctly could not be reached by browsing. Everything in `prompts/` is now
  executed and carries a status line saying so. Note that the separable side is open class, so
  every future tranche adds to the "other prefixes" section rather than to the curated list —
  8b's 189 verbs included.
- **Swiss infinitive display beyond `VerbView`** — the ß→ss transform now covers displayed
  infinitives (headline, nav title, browse rows, quiz prompt, results, family cards) and search
  normalizes both sides. Widget snapshots and the Tutor still emit conjugations only; neither
  displays a bare infinitive today, but a future surface that does needs the same treatment.
- **weben's page shows only wob and gewoben** (Phase 2 of `plans/pedagogy_fixes.md`, 2026-11-28).
  Duden gives webte and gewebt unlabeled for the literal sense and marks the strong conjugations
  Swiss or elevated. The quiz accepts both since Phase 2, through `StandardVariants`, but the page
  is the strong paradigm alone. It is one case of the dual paradigms above, and changing it means
  changing weben's encoding and re-running the classify-and-verify regression
  ([`plans/pedagogy_phase2_doublet_audit.md`](../plans/pedagogy_phase2_doublet_audit.md)).

### Left by the pedagogy fix plan (2026-11-29)

Not the corpus, but these are owned by no plan since
[`plans/pedagogy_fixes.md`](../plans/pedagogy_fixes.md) finished, and its Closing put them here.
None is a defect a learner meets today.

- **One submit path for a quiz** ([S1](../plans/pedagogy_fixes.md#s1), Phase 12's note). `Quiz`
  still has four: `submitAnswer`, `submitRecognition`, `submitChoice`, and
  `submitSpeedRoundAnswer`. The next step is a `QuizItem.grade(_:)` over a typed or recognition
  answer, returning right with its preferred spelling, a second attempt with its line, or wrong
  with its correction, with `submitAnswer` and `submitRecognition` kept as entry points so that the
  tests stand, and then the Speed Round's path folded in by a scope flag for holding. Phase 14's
  `QuizDriver` has since moved the tests that typed into a choice, which was the step's
  precondition.
- **A closed `enum Signal`** ([P8](../plans/pedagogy_fixes.md#p8)'s second step). Cases with typed
  payloads that encode themselves in one file, so that a collection's parameter cannot be built
  from an ablaut group and a record session cannot express a count. `AnalyticsAllowList` already
  catches both in any test that sends them, so what the enum would add is a compile error in place
  of a test failure, for 44 call sites in some twenty files. With it, a related question for Josh:
  `AnalyticsReal` does not consult the allow-list, and making it drop a signal outside the list
  would fail closed in a release build too.
- **`WidgetSnapshot`'s day offset** is a fourth copy of the day arithmetic that
  `PracticeRecord.daysBetween` now serves for the streak and the verb of the day (Phase 13). It is
  in the widget's code and was left alone.

**Found by Conjuguer's pedagogy fix plan, and checked here at `70119d4`.** Its Closing (2026-11-29,
§ For Konjugieren and Conjugar) lists what its review found that Konjugieren's did not. None of
these is in Konjugieren's plan.

- **The salt.** `AnalyticsReal` calls `TelemetryDeck.Config(appID:)` with no salt, and the
  published `docs/privacy_policy.txt` says "any identifiers are salted and hashed before leaving
  the app". Confirmed by reading. Conjuguer staged "hashed" and left the code, since a salt set now
  would count every install as new once. **Settled 2026-11-29: Josh chose to reword**, and the
  corrected line is staged in `privacy_policy_pending.md` § Hashed, not salted, in both languages.
- **The held correction is one accessibility element** (`QuizCorrectionView`,
  `.accessibilityElement(children: .ignore)` with one label), so the German answer may be read in
  the interface's voice. Confirmed in the code; not listened to.
- **Reset Practice leaves the achievements.** Nothing calls `resetAchievements`. The staged policy
  already says that achievement progress goes to Game Center, so the gap is behavior, not privacy.
- **A link during a practice set's quiz** closes the set's sheet and its quiz, since
  `World.clearDeeplinkTargets()` sets `practiceSet` to nil, and no `quitQuiz` is sent. Confirmed
  by reading; not run. Conjugar holds such links (`AppRouter`'s `heldLinks`).
- **A set's link under onboarding** may open beneath the onboarding cover. Not run, here or there.
- **The streak's day keys** are formatted in `Calendar.current`, so a Buddhist or Chinese calendar
  writes other keys (`DailyStreak.dayKey`). The challenge's keys are already Gregorian. Confirmed
  by reading.
- **Not real here: an empty Return is graded.** `Quiz.submitAnswer` has no guard, but the field's
  Return on an empty blank moves to that blank rather than submitting
  (`AnswerFrame.blankAfterReturn`), so nothing sends one.

## Done, for the record

| What | Commit | Notes |
|---|---|---|
| Verb-source research | — | Produced `verb_sources.md` from `prompts/more_verbs.md` |
| DTD given teeth + build-phase validation | `b8bf6fb`, `bc31b22` | `xmllint --valid` before compilation |
| Classify-and-verify pipeline | `1ae08da` | 6,857 of 8,232 incoming verbs verified |
| `Conjugator` epenthetic -e and -ern/-eln | `1ae08da` | 354 → 51 verbs at odds |
| ß/ss orthography | `1ae08da` | 51 → 25; 20 test expectations corrected |
| Prefix markers | `1ae08da` | 25 → 14 |
| Regional + dual-auxiliary planning | `b725ee3` | The prompts for steps 4 and 5 |
| Regional variety support | `95206ef` | Region setting, ß/ss transform (incl. displayed infinitives + search normalization), 3 regional-auxiliary verbs, dual-flag pill, Duden Info article; at-odds count held at 14 |
| Dual auxiliaries + double-prefix grammar | — | Nested `<reading>` model across all 990 verbs, repeated prefix markers, 38 verbs given a second reading, reading picker in `VerbView`, reading-aware quiz. Fixed 7 double-prefix verbs, *hängen*, and 67 verbs whose broken encoding the old metric hid; 14 → 8 at odds |
| `fr` → `hi`: store hits, derive rank | — | `Verbs.xml` stores raw DWDS counts; `VerbParser` derives the 1..n rank at parse time. `fr` retired from the DTD so a stale writer fails the build. Ranks moved a median of 43 places; at-odds held at 8 |
| Import tranche 1: strong bases | — | 78 verbs (61 strong, 17 weak) and 5 ablaut groups, taking the corpus from 990 to **1,068**. Re-deriving the missing-base list gave 82, not the 87 the prose claimed. Rewriting the classifier's region-minimal proposals to the house convention collapsed 13 proposed groups into 5. All 78 verify against Wiktionary with their shipped encoding; at-odds held at 8. Every `hi` is provisional (`hp="y"`) |
| Prefix inventory widened | — | The classifier now reads the separable head off Wiktionary's own participle instead of off a shipping-verb inventory, since German infixes the participle's *ge-* after a separable first element. Incoming verification 84.4% → **94.6%**; the prefix-gap queue collapsed 747 → 28, and adjective and noun compounds (*kaputtmachen*, *achtgeben*) became expressible |
| Clear the tranche-2 deferrals | — | 189 verbs, corpus 3,383 → **3,572**, no new ablaut groups. The 182 derivatives blocked on a missing group fell to 26, almost entirely by one classifier fix: prefer a region whose group already ships over the shortest region that verifies. Two shipping-data blockers cleared with it — `haben`'s nine full-word overrides became the mixed pattern they were spelling out, and identity replacements like `treten`'s `ET,pp` are now ignored when matching. 106 shipped translations rewritten after finding that a semicolon inside a kaikki gloss separates synonyms, not senses (*aufbleiben* shipped as "wake"). At-odds held at 8 |
| Import tranche 2: prefixed derivatives | — | 2,315 verbs, corpus 1,068 → **3,383**, no new ablaut groups. `hi` derived from each base by a ratio measured off the corpus's own 446 real derivative/base pairs, clamped to the rank-900 count; `ic` inherited from the base; `tn` normalized from kaikki. All 2,315 verify with their shipped encoding; at-odds held at 8 |
| Etymologies + example sentences (step 10) | `34e57ab` | The one-pipeline mine of [`../plans/uses_etymologies.md`](../plans/uses_etymologies.md): Phases 0–4 (104 shards, all validator-clean) then Phase 5, folding both halves into the bundle via a new Mode B in `.claude/skills/integrate` rather than a parallel merge. `Etymologies.json` 990 → **3,572** per language; `ExampleSentences.json` 990 → **2,438** (1,448 corpus-mined). 1,134 verbs etymology-only, logged to `verbdata/no_corpus_example.txt` for the re-mine. Neither half touches `Verbs.xml`; at-odds held at the git-integrity level |
| Etymology formatting sweep | `3e37016` | Systemic cosmetic fixes across both languages of `Etymologies.json`, from inspecting ten random mined verbs: 12,388 morpheme bullets `-` → `•`, and 1,375 sentence-initial cited forms capitalized (abbreviation-guarded so descent chains stay lowercase; reconstructed `*~` forms left lowercase by PIE convention). `MINING_SPEC.md` updated so future mining does not reintroduce either. The whole-file rewrite also cleared the two Phase-3 shipping-data defects (49 literal `\n` in German, 36 `ķ`-for-`ḱ`) as a side effect |
| The docs sweep (step 11) | — | Flipped this roadmap's steps 10–11 to done, corrected `etymology_pipeline.md`'s three-day-stale "INCOMPLETE" headline to a now-actively-verified `COMPLETE`, marked `uses_etymologies.md` Phase 5 done, and wrote the missing Phase 5 blog entry. `check_docs.py` clean |
