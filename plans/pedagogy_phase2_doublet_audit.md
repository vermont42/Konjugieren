# Phase 2 Doublet Audit: Weak Conjugations Beside Strong Ones (D8)

**For:** Josh, to rule on each row before any of these becomes an accepted quiz answer.
**Written:** 2026-11-28, in Phase 2 of [`pedagogy_fixes.md`](pedagogy_fixes.md), finding
[L8](pedagogy_fixes.md#l8) and decision [D8](pedagogy_fixes.md#d8). It continues
[`pedagogy_phase1_variant_audit.md`](pedagogy_phase1_variant_audit.md), whose E3 row left a weak
doublet's Konjunktiv II open.

## Method

Duden's Rechtschreibung page (`duden.de/rechtschreibung/<verb>`) and, where one exists, its
Konjugation page were read for each verb on 2026-11-28. Duden writes an umlaut in a URL as a
digraph, so gären is `gaeren`. Its umlaut URL returns 404, which may be why the Phase 1 audit
found no page for some verbs. weben, saugen, and glimmen have no Konjugation page, so their rows
rest on the Rechtschreibung page's Beispiele line. That line gives the du conjugations in a fixed
order: Präteritum, then Konjunktiv II, then participle, then Imperativ. The labels are quoted as
Duden prints them.

**What the quiz does today.** The corpus has weben, saugen, and glimmen as strong only. A learner
who types webte for wob is told "That is a weak verb's conjugation, and weben is strong." Phase 2
leaves that line in place for these verbs until you rule.

## Rows to Rule On

| # | Verb and cells | Duden | Recommendation |
|---|---|---|---|
| W1 | weben: Präteritum webte beside wob | "du webtest, schweizerisch, sonst gehoben und übertragen wobst" | Accept webte. Duden gives it unlabeled and marks wob as Swiss or elevated. |
| W2 | weben: participle gewebt beside gewoben | "gewebt, schweizerisch, sonst gehoben und übertragen gewoben" | Accept gewebt, and every compound with it. |
| W3 | weben: Konjunktiv II webte beside wöbe | "du webtest, gehoben und übertragen wöbest" | Accept webte. |
| S1 | saugen: Präteritum saugte beside sog | "du sogst, auch saugtest"; "(Technik nur saugte, gesaugt)" | Accept saugte. The vacuum-cleaner sense is weak only, and the corpus's one reading ("suck") does not separate it. |
| S2 | saugen: participle gesaugt beside gesogen | "gesogen, auch gesaugt" | Accept gesaugt, and every compound with it. |
| S3 | saugen: Konjunktiv II saugte beside söge | Only "du sögest" | Reject. Duden gives no weak Konjunktiv II. |
| G1 | glimmen: Präteritum glimmte beside glomm | "es glomm, auch glimmte" | Accept. |
| G2 | glimmen: Konjunktiv II glimmte beside glömme | "es glömme, auch glimmte" | Accept. |
| G3 | glimmen: participle geglimmt beside geglommen | "geglommen, auch geglimmt" | Accept, and every compound with it. |
| K1 | melken: Konjunktiv II melkte beside mölke | Konjugation table: "mölke, melkte" | Accept. E3 already accepts melkte in the Präteritum. |
| K2 | gären: Konjunktiv II gärte beside göre | "es göre (auch gärte)"; table: "gärte, göre" | Accept. E3 already accepts gärte in the Präteritum. |
| K3 | sieden: Konjunktiv II siedete beside sötte | Table: "sötte" and "siedete", unlabeled | Accept. |
| K4 | hauen: Konjunktiv II hiebe beside haute | Table: "hiebe" and "haute", unlabeled | Accept, for hauen alone, as E3 accepted hieb. The conjugator writes haute, so the variant here is the strong one. |
| K5 | gären: participle gegärt beside gegoren | "gegoren (auch gegärt)"; in sense 1a "(seltener:) gegärt" | Accept. E3 accepted gärte but no participle for gären, and Duden gives one. |

senden and wenden need no row: Duden gives their Konjunktiv II only as sendete and wendete, which
the conjugator already writes.

## What Duden Ties to a Sense

The corpus has one reading for each of these verbs, so the quiz cannot tell the senses apart. For
a later session that adds readings:

- **weben.** The strong conjugations belong to the elevated, figurative senses ("Sagen woben um
  seine Gestalt"). The literal "weave" takes both.
- **saugen.** Vacuuming and technical suction are weak only. Drinking and soaking up take both.
- **gären.** Fermentation prefers gor and gegoren. The figurative "unrest is brewing" prefers
  gärte, with gor "selten".
- **sieden.** Duden prefers sott and gesotten for boiling eggs, which it labels regional, and
  siedete and gesiedet in technical use ("Wasser siedet bei 100 °C").
- **hauen.** hieb is the main conjugation only for fighting with a weapon. Elsewhere haute is.

## A Defect for the Verb Page, Not for This Audit

For the literal sense, Duden gives weben's weak conjugations unlabeled and marks wob and gewoben
as Swiss or elevated. The verb page shows only wob and gewoben. As with senden and wenden in the
Phase 1 audit, accepting the weak conjugations in the quiz does not change the page. Changing the
page means changing weben's encoding and re-running the classify-and-verify regression.

## Rulings

**2026-11-28.** Josh asked the session to finish the phase using its own judgment, so the
recommendations stand as rulings. Every row is accepted except S3. All are built in
`Konjugieren/Models/StandardVariants.swift` and pinned in `StandardVariantsTests`
(`w1ToG3WeakBesideStrong`, `k1ToK5KonjunktivIIOfDoublets`, `s3AndHauensDerivativesAreRejected`).

- **Quiz acceptance only.** The verb page keeps the conjugator's wob and gewoben. The weben
  defect above is left for a later session.
- **Derivatives share the doublets**, as E3's do: verweben, verglimmen, vergären, abmelken, and
  the five -saugen verbs. Duden gives their weak and strong conjugations side by side, as for
  the base verbs. hauen's Konjunktiv II hiebe stays hauen's alone, as its hieb did in E3.
- **The Konjunktiv II takes the alternative Präteritum's stem and kind of ending.** That is
  melkte, gärte, glimmte, siedete, and webte, with hauen's strong hiebe. A doublet gets one only
  when Duden lists it, so senden, wenden, and saugen have none.
