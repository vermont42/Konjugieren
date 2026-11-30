# Privacy-Policy Lines Waiting for a Release

[`privacy_policy.txt`](privacy_policy.txt) describes what the **shipped** app sends, and Josh may
deploy it at any time. A signal or parameter built on `main` gets its line in the deployed policy
on the day the release that sends it ships, not before. Until then the line waits here.

**On release day:** splice every section below into both languages of `privacy_policy.txt`, update
its effective date in both, deploy it, and empty this file back down to this introduction. Add the
lines in the order given, after the bullet about taps on buttons in section 2.

**When adding a signal or parameter on `main`:** add its lines here in English and German, in the
policy's plain register, naming the bands rather than the code's parameter keys. Put the date in
its section's heading, as below.

## Lookup signals (2026-11-12)

Adds `source` to `viewVerbView`, and the signals `finishSearch` and `leaveVerbView`. `finishSearch`'s
`matchKind` includes three values for matches by conjugation, which the search bullet's examples
name, and `finishSearch` carries `source` (where the search began), which the search bullet names.
`viewVerbView`'s `source` includes `related`, which the first bullet's examples name. See
[`feature_architecture.md`](feature_architecture.md#analytics) for the vocabulary.

### English

New bullets for the list in section 2:

```
- How you reached a verb's page: for example from a search, the verb list, a family page, another verb's page, a widget, Spotlight, or a shortcut
- How far down a verb's page you scrolled (its top, the conjugation tables, the etymology, or the example sentence), and roughly how long the page was open (under 5 seconds, 5 to 15 seconds, 15 to 60 seconds, or longer)
- When a search ends: where it began (the verb list, Control Center, the app icon's menu, a shortcut, or a link), whether you opened a verb, the kind of match that found it (for example the infinitive, a conjugation, a spelling without umlauts, or an English meaning), and rough counts: the length of what you typed (1 to 2 letters, 3 to 5, 6 to 9, or 10 or more), how many verbs matched (none, 1, 2 to 10, or more), and where the verb you opened stood in the list (first, second to fifth, or lower)
```

The paragraph after the list now reads:

```
A screen visit or a tap is recorded only as having happened, apart from the details about verb pages and searches listed above. Nothing you type and nothing on the screen is sent with any event. That you searched is recorded, with the rough counts above; what you typed is not. That you opened a verb's page is recorded; which verb is not.
```

### German

Neue Punkte für die Liste in Abschnitt 2:

```
- Wie Sie die Seite eines Verbs erreicht haben: zum Beispiel über die Suche, die Verbliste, eine Familienseite, die Seite eines anderen Verbs, ein Widget, Spotlight oder einen Kurzbefehl
- Wie weit Sie auf der Seite eines Verbs nach unten gescrollt haben (ihr Anfang, die Konjugationstabellen, die Etymologie oder der Beispielsatz) und ungefähr, wie lange die Seite geöffnet war (unter 5 Sekunden, 5 bis 15 Sekunden, 15 bis 60 Sekunden oder länger)
- Wenn eine Suche endet: wo sie begann (die Verbliste, das Kontrollzentrum, das Menü des App-Symbols, ein Kurzbefehl oder ein Link), ob Sie ein Verb geöffnet haben, welche Art von Treffer es gefunden hat (zum Beispiel der Infinitiv, eine Konjugation, eine Schreibung ohne Umlaute oder eine englische Bedeutung) und grobe Zahlen: die Länge Ihrer Eingabe (1 bis 2 Buchstaben, 3 bis 5, 6 bis 9 oder 10 und mehr), wie viele Verben passten (keines, 1, 2 bis 10 oder mehr) und an welcher Stelle der Liste das geöffnete Verb stand (an erster, an zweiter bis fünfter oder an späterer Stelle)
```

Der Absatz nach der Liste lautet nun:

```
Ein Bildschirmbesuch oder ein Antippen wird nur als Ereignis erfasst, abgesehen von den oben genannten Angaben zu Verbseiten und Suchen. Nichts, was Sie eingeben, und nichts, was auf dem Bildschirm steht, wird mit einem Ereignis gesendet. Erfasst wird, dass Sie gesucht haben, mit den oben genannten groben Zahlen, nicht aber, was Sie eingegeben haben. Erfasst wird, dass Sie die Seite eines Verbs geöffnet haben, nicht aber, welches Verb.
```

## Taps on a verb page (2026-11-12)

Adds the signals `tapConjugationgroupArticle`, the ⓘ button beside a conjugationgroup's
heading on a verb page, and `tapShareVerb`, the share button on a verb page. Neither has
parameters, and neither says which verb. They change an existing bullet rather than adding one.

### English

The bullet about taps in section 2 now reads:

```
- Taps on a few buttons: playing the game, rating or reviewing the app, showing the introduction, viewing the leaderboard, sending a message to the tutor, asking for an error to be explained, deleting the chat history, opening a conjugationgroup's article from a verb's page, and sharing a verb's page
```

### German

Der Punkt über das Antippen in Abschnitt 2 lautet nun:

```
- Das Antippen einiger Schaltflächen: das Spiel starten, die App bewerten oder rezensieren, die Einführung anzeigen, die Bestenliste ansehen, dem Tutor eine Nachricht senden, einen Fehler erklären lassen, den Chatverlauf löschen, den Artikel über eine Conjugationgroup von der Seite eines Verbs aus öffnen und die Seite eines Verbs teilen
```

## My Verbs and quizzes (2026-11-13)

Adds the signals `tapStarVerb`, with a `starred` parameter saying whether the tap
starred the verb or removed its star, and `tapTestVerb`, and adds `source` to
`startQuiz`, `quitQuiz`, and `completeQuiz`: the Quiz tab, My Verbs, or a verb's page.
Also begins sending the `recent` and `myVerbs` sources for verb pages, which the first
bullet of the lookup section above covers with "for example". These lines replace the taps
bullet as given in the section above this one, and change the quiz bullets. The rest says that the
learner's verbs stay on the device, which changes the "That is all" sentence, and that only a full
quiz over every verb posts a score.

### English

The bullet about taps in section 2 now reads:

```
- Taps on a few buttons: playing the game, rating or reviewing the app, showing the introduction, viewing the leaderboard, sending a message to the tutor, asking for an error to be explained, deleting the chat history, opening a conjugationgroup's article from a verb's page, sharing a verb's page, starring a verb or removing its star, and testing yourself on a verb from its page
```

The first quiz bullet in section 2 now reads:

```
- Quiz lifecycle events (starting, quitting, or completing a quiz), and where the quiz was begun: the quiz screen, your own verbs, or a verb's page
```

The last paragraph of section 2, which begins "That is all.", now reads as follows. "record"
becomes "send", since the app now keeps the verbs you open on the device:

```
That is all. The app does not send your quiz answers, your scores, the verbs you look up, or any text you type.
```

A new paragraph follows it:

```
The app keeps a list of the verbs you have opened and the verbs you have starred, so that it can show your recent verbs and My Verbs. The list stays on your device and is never sent.
```

New sentence at the end of the first paragraph of section 6:

```
Only a quiz over all verbs posts a score; a quiz over your own verbs or a single verb does not.
```

### German

Der Punkt über das Antippen in Abschnitt 2 lautet nun:

```
- Das Antippen einiger Schaltflächen: das Spiel starten, die App bewerten oder rezensieren, die Einführung anzeigen, die Bestenliste ansehen, dem Tutor eine Nachricht senden, einen Fehler erklären lassen, den Chatverlauf löschen, den Artikel über eine Conjugationgroup von der Seite eines Verbs aus öffnen, die Seite eines Verbs teilen, ein Verb mit einem Stern markieren oder den Stern entfernen und sich auf der Seite eines Verbs zu diesem Verb abfragen lassen
```

Der erste Punkt über das Quiz in Abschnitt 2 lautet nun:

```
- Quiz-Lebenszyklus-Ereignisse (Starten, Abbrechen oder Abschließen eines Quiz) und wo das Quiz begonnen wurde: auf dem Quiz-Bildschirm, mit Ihren eigenen Verben oder auf der Seite eines Verbs
```

Der letzte Absatz von Abschnitt 2, der mit „Das ist alles.“ beginnt, lautet nun so. „zeichnet …
auf“ wird zu „sendet“, da die App die geöffneten Verben nun auf dem Gerät speichert:

```
Das ist alles. Die App sendet weder Ihre Quizantworten noch Ihre Ergebnisse, die von Ihnen nachgeschlagenen Verben oder eingegebenen Texte.
```

Ein neuer Absatz folgt:

```
Die App führt eine Liste der Verben, die Sie geöffnet, und der Verben, die Sie mit einem Stern markiert haben, damit sie Ihre zuletzt geöffneten Verben und „Meine Verben“ zeigen kann. Die Liste bleibt auf Ihrem Gerät und wird nie gesendet.
```

Neuer Satz am Ende des ersten Absatzes von Abschnitt 6:

```
Nur ein Quiz über alle Verben reicht ein Ergebnis ein; ein Quiz über Ihre eigenen Verben oder ein einzelnes Verb tut das nicht.
```

## The review card (2026-11-13)

Adds the signals `viewReviewCard`, sent when the review card above the verb list appears, and
`tapRevealReviewCard`, sent when a tap reveals its conjugations. Neither has parameters, and
neither says which verb. Also begins sending the `reviewCard` source for verb pages, which
the first bullet of the lookup section covers with "for example". These lines replace the taps
bullet as given in the My Verbs section above, and the paragraph about the list kept on the
device, since the list now also holds when each verb is due for review.

### English

The bullet about taps in section 2 now reads:

```
- Taps on a few buttons: playing the game, rating or reviewing the app, showing the introduction, viewing the leaderboard, sending a message to the tutor, asking for an error to be explained, deleting the chat history, opening a conjugationgroup's article from a verb's page, sharing a verb's page, starring a verb or removing its star, testing yourself on a verb from its page, and revealing the conjugations on a review card
```

A new bullet follows it:

```
- That a review card, which offers a verb you looked up earlier, was shown
```

The paragraph about the list kept on the device now reads:

```
The app keeps a list of the verbs you have opened and the verbs you have starred, with when each is next due for review, so that it can show your recent verbs, My Verbs, and review cards. The list stays on your device and is never sent.
```

### German

Der Punkt über das Antippen in Abschnitt 2 lautet nun:

```
- Das Antippen einiger Schaltflächen: das Spiel starten, die App bewerten oder rezensieren, die Einführung anzeigen, die Bestenliste ansehen, dem Tutor eine Nachricht senden, einen Fehler erklären lassen, den Chatverlauf löschen, den Artikel über eine Conjugationgroup von der Seite eines Verbs aus öffnen, die Seite eines Verbs teilen, ein Verb mit einem Stern markieren oder den Stern entfernen, sich auf der Seite eines Verbs zu diesem Verb abfragen lassen und die Konjugationen auf einer Wiederholungskarte aufdecken
```

Ein neuer Punkt folgt:

```
- Dass eine Wiederholungskarte angezeigt wurde, die ein früher nachgeschlagenes Verb anbietet
```

Der Absatz über die Liste auf dem Gerät lautet nun:

```
Die App führt eine Liste der Verben, die Sie geöffnet, und der Verben, die Sie mit einem Stern markiert haben, samt dem Tag, an dem jedes wieder zur Wiederholung ansteht, damit sie Ihre zuletzt geöffneten Verben, „Meine Verben“ und Wiederholungskarten zeigen kann. Die Liste bleibt auf Ihrem Gerät und wird nie gesendet.
```

## Collections (2026-11-13)

Adds the signals `viewCollection`, sent when a collection's page opens or an ablaut group is
expanded, with which collection and whether it was opened in the Families tab or from a link, and
`tapShareCollection`, with which collection. Adds `collection` to `startQuiz` for a quiz begun on
a collection, and the `list` value to the quiz signals' `source`. A collection is one of the app's
fixed lists, such as the modal verbs, so naming it says nothing the learner typed or chose beyond
opening it. Also begins sending the `list` source for verb pages, which the first bullet
of the lookup section covers with "for example". These lines replace the taps bullet as given in
the review-card section above, the first quiz bullet as given in the My Verbs section, and the
paragraph about the list kept on the device, since collections count the verbs in it.

### English

The bullet about taps in section 2 now reads:

```
- Taps on a few buttons: playing the game, rating or reviewing the app, showing the introduction, viewing the leaderboard, sending a message to the tutor, asking for an error to be explained, deleting the chat history, opening a conjugationgroup's article from a verb's page, sharing a verb's page, starring a verb or removing its star, testing yourself on a verb from its page, revealing the conjugations on a review card, and sharing a collection, with which collection
```

A new bullet follows the one about review cards:

```
- Which collection of verbs you opened, such as the modal verbs or an ablaut group, and whether you opened it in the app, from a shared link, or from another link
```

The first quiz bullet in section 2 now reads:

```
- Quiz lifecycle events (starting, quitting, or completing a quiz), and where the quiz was begun: the quiz screen, your own verbs, a verb's page, or a collection, and which collection
```

The paragraph about the list kept on the device now reads:

```
The app keeps a list of the verbs you have opened and the verbs you have starred, with when each is next due for review, so that it can show your recent verbs, My Verbs, review cards, and how many verbs of each collection you have looked up. The list stays on your device and is never sent.
```

### German

Der Punkt über das Antippen in Abschnitt 2 lautet nun:

```
- Das Antippen einiger Schaltflächen: das Spiel starten, die App bewerten oder rezensieren, die Einführung anzeigen, die Bestenliste ansehen, dem Tutor eine Nachricht senden, einen Fehler erklären lassen, den Chatverlauf löschen, den Artikel über eine Conjugationgroup von der Seite eines Verbs aus öffnen, die Seite eines Verbs teilen, ein Verb mit einem Stern markieren oder den Stern entfernen, sich auf der Seite eines Verbs zu diesem Verb abfragen lassen, die Konjugationen auf einer Wiederholungskarte aufdecken und eine Sammlung teilen, samt der Angabe, welche Sammlung
```

Ein neuer Punkt folgt dem über Wiederholungskarten:

```
- Welche Sammlung von Verben Sie geöffnet haben, etwa die Modalverben oder eine Ablautgruppe, und ob Sie sie in der App, über einen geteilten Link oder über einen anderen Link geöffnet haben
```

Der erste Punkt über das Quiz in Abschnitt 2 lautet nun:

```
- Quiz-Lebenszyklus-Ereignisse (Starten, Abbrechen oder Abschließen eines Quiz) und wo das Quiz begonnen wurde: auf dem Quiz-Bildschirm, mit Ihren eigenen Verben, auf der Seite eines Verbs oder in einer Sammlung, samt der Angabe, welche Sammlung
```

Der Absatz über die Liste auf dem Gerät lautet nun:

```
Die App führt eine Liste der Verben, die Sie geöffnet, und der Verben, die Sie mit einem Stern markiert haben, samt dem Tag, an dem jedes wieder zur Wiederholung ansteht, damit sie Ihre zuletzt geöffneten Verben, „Meine Verben“, Wiederholungskarten und die Zahl der nachgeschlagenen Verben jeder Sammlung zeigen kann. Die Liste bleibt auf Ihrem Gerät und wird nie gesendet.
```

## A correction's links (2026-11-13)

Begins sending the `quizCorrection` source for verb pages opened from a quiz's held correction,
and for an ablaut group opened from it (`viewCollection`). The first bullet of the lookup section
covers the verb page with "for example", and the collection bullet's "in the app" covers the
ablaut group, so no line changes. The source says only that a link under a correction was
followed, never which verb or answer, as Decision 5 of the pedagogy plan requires.

Until 2026-11-25 the ablaut group's `viewCollection` also carried its `collection` key, and the
pair named the group of the verb just missed, which for a one-verb group is the verb. Since Phase 2
of `plans/verb_browse_fixes.md` that signal sends `source` alone, so the paragraph above is true
and, as Josh decided, no line changes.

## Quiz levels (2026-11-13)

Replaces the quiz's `difficulty` parameter (`regular`, `ridiculous`), sent with `quitQuiz` and
`completeQuiz`, with `level` (`beginner`, `elementary`, `intermediate`, `advanced`), and adds it to
`startQuiz`. A level is a setting the learner chose, like the difficulty before
it, so it says nothing about an answer or a score. The line changes rather than a new one being
added.

### English

The bullet about the quiz difficulty in section 2 now reads:

```
- The quiz level you chose (Beginner, Elementary, Intermediate, or Advanced) when you start, quit, or complete a quiz
```

### German

Der Punkt über den Quiz-Schwierigkeitsgrad in Abschnitt 2 lautet nun:

```
- Die gewählte Quizstufe (Einstieg, Grundstufe, Mittelstufe oder Oberstufe) beim Starten, Abbrechen oder Abschließen eines Quiz
```

## Ten-question rounds, abandoned quizzes, and time to quit (2026-11-13)

Adds `questionCount` to `completeQuiz`, which is now sent at the results of each round of ten (10,
then 20 after Ten More, and so on), `duration` to `quitQuiz` (the time from the start to the quit,
in the bands below), and the signal `abandonQuiz`, sent at the next launch after
the app was closed during a quiz, with the level, where the quiz was begun, and the question
reached. None says which verb was asked, what was answered, or how many answers were right
(Decision 5). The lines change the quiz bullets as given in the Collections section above, the
level bullet as given in the Quiz levels section above, and the existing bullet about progress in
a quiz.

### English

The first quiz bullet in section 2 now reads:

```
- Quiz lifecycle events (starting, quitting, completing a round of ten questions, and how many rounds the quiz has reached), and where the quiz was begun: the quiz screen, your own verbs, a verb's page, or a collection, and which collection
```

The bullet about the quiz level now reads:

```
- The quiz level you chose (Beginner, Elementary, Intermediate, or Advanced) when you start, quit, or complete a quiz, or close the app during one
```

The bullet about progress in a quiz now reads:

```
- How far you progressed in a quiz if you quit early or close the app during it (question number reached), and roughly how long after starting you quit (under 3 seconds, 3 to 15 seconds, 15 to 40 seconds, 40 seconds to 2 minutes, or longer)
```

The sentence added to section 6 in the My Verbs section above now reads:

```
Only the first ten questions of a quiz over all verbs post a score; a quiz over your own verbs or a single verb does not, and neither do the ten more questions you may add.
```

### German

Der erste Punkt über das Quiz in Abschnitt 2 lautet nun:

```
- Quiz-Lebenszyklus-Ereignisse (Starten, Abbrechen, Abschließen einer Runde von zehn Fragen und wie viele Runden das Quiz erreicht hat) und wo das Quiz begonnen wurde: auf dem Quiz-Bildschirm, mit Ihren eigenen Verben, auf der Seite eines Verbs oder in einer Sammlung, samt der Angabe, welche Sammlung
```

Der Punkt über die Quizstufe lautet nun:

```
- Die gewählte Quizstufe (Einstieg, Grundstufe, Mittelstufe oder Oberstufe) beim Starten, Abbrechen oder Abschließen eines Quiz oder wenn Sie die App währenddessen schließen
```

Der Punkt über den Fortschritt in einem Quiz lautet nun:

```
- Ihren Fortschritt in einem Quiz, falls Sie es vorzeitig abbrechen oder die App währenddessen schließen (erreichte Fragennummer), und ungefähr, wie lange nach dem Start Sie abgebrochen haben (unter 3 Sekunden, 3 bis 15 Sekunden, 15 bis 40 Sekunden, 40 Sekunden bis 2 Minuten oder länger)
```

Der in Abschnitt 6 ergänzte Satz aus dem Abschnitt über „Meine Verben“ oben lautet nun:

```
Nur die ersten zehn Fragen eines Quiz über alle Verben reichen ein Ergebnis ein; ein Quiz über Ihre eigenen Verben oder ein einzelnes Verb tut das nicht, ebenso wenig die zehn weiteren Fragen, die Sie anhängen können.
```

## Leaderboards by level (2026-11-14)

No new signal or parameter. Each quiz level now has its own Game Center leaderboard, so section 6
names them, and the sentence the Ten-question rounds section above gives for section 6 changes again.

### English

The first sentence of section 6 now reads:

```
Konjugieren integrates with Apple Game Center for quiz leaderboards, one for each quiz level.
```

The sentence added to section 6 in the Ten-question rounds section above now reads:

```
Only the first ten questions of a quiz over all verbs post a score, to the leaderboard of the quiz's level; a quiz over your own verbs or a single verb does not, and neither do the ten more questions you may add.
```

### German

Der erste Satz von Abschnitt 6 lautet nun:

```
Konjugieren ist mit Apple Game Center für Quiz-Bestenlisten integriert, eine für jede Quizstufe.
```

Der im Abschnitt zu den Runden mit zehn Fragen oben ergänzte Satz in Abschnitt 6 lautet nun:

```
Nur die ersten zehn Fragen eines Quiz über alle Verben reichen ein Ergebnis ein, und zwar in der Bestenliste der Stufe des Quiz; ein Quiz über Ihre eigenen Verben oder ein einzelnes Verb tut das nicht, ebenso wenig die zehn weiteren Fragen, die Sie anhängen können.
```

## Custom quizzes (2026-11-14)

Adds the `custom` value to the quiz signals' `source`, for a quiz the learner put together on the
Quiz tab, and the parameter `customChoice` to `startQuiz`, which says whether the learner chose
conjugationgroups, verbs, or both, but not which. A custom quiz over a collection also sends the
collection, as a collection's quiz does. The lines change the first quiz bullet as given in the
Ten-question rounds section above. A custom quiz posts no score, which the section 6 sentence already implies
by naming only a quiz over all verbs; it is changed to say so.

### English

The first quiz bullet in section 2 now reads:

```
- Quiz lifecycle events (starting, quitting, completing a round of ten questions, and how many rounds the quiz has reached), and where the quiz was begun: the quiz screen, your own verbs, a verb's page, a collection, and which collection, or a quiz you put together, and whether you chose conjugationgroups, verbs, or both (not which)
```

The sentence added to section 6 in the Leaderboards section above now reads:

```
Only the first ten questions of a quiz over all verbs post a score, to the leaderboard of the quiz's level; a quiz over your own verbs, a single verb, or conjugationgroups and verbs you chose does not, and neither do the ten more questions you may add.
```

### German

Der erste Punkt über das Quiz in Abschnitt 2 lautet nun:

```
- Quiz-Lebenszyklus-Ereignisse (Starten, Abbrechen, Abschließen einer Runde von zehn Fragen und wie viele Runden das Quiz erreicht hat) und wo das Quiz begonnen wurde: auf dem Quiz-Bildschirm, mit Ihren eigenen Verben, auf der Seite eines Verbs, in einer Sammlung, samt der Angabe, welche Sammlung, oder in einem selbst zusammengestellten Quiz, samt der Angabe, ob Sie Conjugationgroups, Verben oder beides gewählt haben (nicht aber, welche)
```

Der im Abschnitt zu den Bestenlisten oben ergänzte Satz in Abschnitt 6 lautet nun:

```
Nur die ersten zehn Fragen eines Quiz über alle Verben reichen ein Ergebnis ein, und zwar in der Bestenliste der Stufe des Quiz; ein Quiz über Ihre eigenen Verben, ein einzelnes Verb oder selbst gewählte Conjugationgroups und Verben tut das nicht, ebenso wenig die zehn weiteren Fragen, die Sie anhängen können.
```

## Practice sets (2026-11-14)

Adds the `qrCode` value to the quiz signals' `source`, beside the existing `sharedLink`, for a
quiz begun from a practice set that someone shared as a QR code or as a link, and three signals:
`tapSharePracticeSet`, with how it was shared (`link` or `qrCode`) and the kind of choice it holds
(`customChoice`, as `startQuiz` sends it for a custom quiz); `viewPracticeSet`, with whether it arrived as a link or a
QR code and whether the app could read it (`opened` or `invalid`); and `tapKeepPracticeSet`, which
carries nothing. None says which conjugationgroups or verbs the set holds. A practice set's quiz
sends the set's level as `level`, since that is the level it asks. The lines change the first quiz
bullet as given in the Custom quizzes section above, and add to the taps bullet as last given. A shared
set's link holds the sharer's chosen verbs, but it goes only where the learner sends it, and the
app sends none of it, so no line is needed for that.

### English

The first quiz bullet in section 2 now reads:

```
- Quiz lifecycle events (starting, quitting, completing a round of ten questions, and how many rounds the quiz has reached), and where the quiz was begun: the quiz screen, your own verbs, a verb's page, a collection, and which collection, a quiz you put together, and whether you chose conjugationgroups, verbs, or both (not which), or a practice set someone shared with you, and whether it came as a link or a QR code
```

The taps bullet in section 2, as last given above, gains at its end:

```
, sharing a practice set, as a link or a QR code, and whether it holds conjugationgroups, verbs, or both (not which), and keeping a shared practice set as your own quiz
```

A new bullet follows the one about collections:

```
- That you opened a shared practice set, whether it came as a link or a QR code, and whether the app could read it, but not which conjugationgroups or verbs it holds
```

### German

Der erste Punkt über das Quiz in Abschnitt 2 lautet nun:

```
- Quiz-Lebenszyklus-Ereignisse (Starten, Abbrechen, Abschließen einer Runde von zehn Fragen und wie viele Runden das Quiz erreicht hat) und wo das Quiz begonnen wurde: auf dem Quiz-Bildschirm, mit Ihren eigenen Verben, auf der Seite eines Verbs, in einer Sammlung, samt der Angabe, welche Sammlung, in einem selbst zusammengestellten Quiz, samt der Angabe, ob Sie Conjugationgroups, Verben oder beides gewählt haben (nicht aber, welche), oder in einem Übungsset, das jemand mit Ihnen geteilt hat, samt der Angabe, ob es als Link oder als QR-Code kam
```

Der Punkt über das Antippen in Abschnitt 2, wie oben zuletzt angegeben, endet nun mit:

```
, ein Übungsset als Link oder QR-Code teilen, samt der Angabe, ob es Conjugationgroups, Verben oder beides enthält (nicht aber, welche), und ein geteiltes Übungsset als eigenes Quiz behalten
```

Ein neuer Punkt folgt dem über Sammlungen:

```
- Dass Sie ein geteiltes Übungsset geöffnet haben, ob es als Link oder als QR-Code kam und ob die App es lesen konnte, nicht aber, welche Conjugationgroups oder Verben es enthält
```

## The practice record (2026-11-14)

Adds the signal `tapResetPractice`, sent when Reset Practice in Settings is confirmed, which carries
nothing. The practice record itself is kept on the device and never sent (Decision 5 of the
pedagogy plan): which conjugations the learner has practiced, how the last answer went, and when
each is due again. The section 2 sentence that the app "does not record your quiz answers, your
scores" already reads "does not send", as staged in the My Verbs section above; a new paragraph
says what the app keeps. The review card's list paragraph, as last given in the Collections section,
no longer says the verb list holds review dates, since the practice record does.

### English

The taps bullet in section 2, as last given above, now ends as follows, the "and" before keeping
a practice set moving to the new last item:

```
, keeping a shared practice set as your own quiz, and resetting your practice record
```

The paragraph about the list kept on the device now reads:

```
The app keeps a list of the verbs you have opened and the verbs you have starred, so that it can show your recent verbs, My Verbs, and how many verbs of each collection you have looked up. The list stays on your device and is never sent.
```

A new paragraph follows it:

```
The app also keeps a practice record: which conjugations you have practiced in quizzes and on review cards, whether your last answer to each was right, and when each is due for review, so that it can show review cards and bring back what you missed. The record stays on your device and is never sent. Reset Practice in Settings erases it.
```

### German

Der Punkt über das Antippen in Abschnitt 2, wie oben zuletzt angegeben, endet nun so; das „und“
vor dem Behalten eines Übungssets rückt zum neuen letzten Glied:

```
, ein geteiltes Übungsset als eigenes Quiz behalten und den Übungsstand zurücksetzen
```

Der Absatz über die Liste auf dem Gerät lautet nun:

```
Die App führt eine Liste der Verben, die Sie geöffnet, und der Verben, die Sie mit einem Stern markiert haben, damit sie Ihre zuletzt geöffneten Verben, „Meine Verben“ und die Zahl der nachgeschlagenen Verben jeder Sammlung zeigen kann. Die Liste bleibt auf Ihrem Gerät und wird nie gesendet.
```

Ein neuer Absatz folgt:

```
Die App führt außerdem einen Übungsstand: welche Konjugationen Sie im Quiz und auf Wiederholungskarten geübt haben, ob Ihre letzte Antwort darauf richtig war und wann jede wieder zur Wiederholung ansteht, damit sie Wiederholungskarten zeigen und Verfehltes wiederholen kann. Der Übungsstand bleibt auf Ihrem Gerät und wird nie gesendet. „Übungsstand zurücksetzen“ in den Einstellungen löscht ihn.
```

## Review and My Mistakes (2026-11-14)

Adds the values `review` and `mistakes` to the quiz signals' `source`, for a Review session of the
practice record's due questions and a session of the questions last answered wrongly, both begun
from the Quiz tab. Neither session sends how many questions it asked (`completeQuiz`'s
`questionCount`) or the question reached (`quitQuiz`'s and `abandonQuiz`'s `questionNumber`), since
a session shorter than ten is exactly as long as the learner's due or missed questions, and that
would be a count of wrong answers (Decision 5). Neither posts a score. The lines change the first
quiz bullet as given in the Practice sets section above, and add a sentence after it.

### English

The first quiz bullet in section 2 now reads:

```
- Quiz lifecycle events (starting, quitting, completing a round of ten questions, and how many rounds the quiz has reached), and where the quiz was begun: the quiz screen, your own verbs, a verb's page, a collection, and which collection, a quiz you put together, and whether you chose conjugationgroups, verbs, or both (not which), a practice set someone shared with you, and whether it came as a link or a QR code, or a review of your due questions or of your mistakes
```

A sentence follows the bullet's list, before the next bullet:

```
A review of your due questions or of your mistakes reports neither how many questions it asked nor how far you got, since either would tell how many answers you had missed.
```

The sentence in section 6, as last given in the Custom quizzes section above, now reads:

```
Only the first ten questions of a quiz over all verbs post a score, to the leaderboard of the quiz's level; a quiz over your own verbs, a single verb, conjugationgroups and verbs you chose, or your due questions or mistakes does not, and neither do the ten more questions you may add.
```

### German

Der erste Punkt über das Quiz in Abschnitt 2 lautet nun:

```
- Quiz-Lebenszyklus-Ereignisse (Starten, Abbrechen, Abschließen einer Runde von zehn Fragen und wie viele Runden das Quiz erreicht hat) und wo das Quiz begonnen wurde: auf dem Quiz-Bildschirm, mit Ihren eigenen Verben, auf der Seite eines Verbs, in einer Sammlung, samt der Angabe, welche Sammlung, in einem selbst zusammengestellten Quiz, samt der Angabe, ob Sie Conjugationgroups, Verben oder beides gewählt haben (nicht aber, welche), in einem Übungsset, das jemand mit Ihnen geteilt hat, samt der Angabe, ob es als Link oder als QR-Code kam, oder bei der Wiederholung Ihrer anstehenden Fragen oder Ihrer Fehler
```

Ein Satz folgt der Aufzählung dieses Punkts:

```
Eine Wiederholung Ihrer anstehenden Fragen oder Ihrer Fehler meldet weder, wie viele Fragen sie gestellt hat, noch, wie weit Sie gekommen sind, denn beides verriete, wie viele Antworten Sie verfehlt hatten.
```

Der Satz in Abschnitt 6, wie zuletzt im Abschnitt zu selbst zusammengestellten Quizzen angegeben, lautet nun:

```
Nur die ersten zehn Fragen eines Quiz über alle Verben reichen ein Ergebnis ein, und zwar in der Bestenliste der Stufe des Quiz; ein Quiz über Ihre eigenen Verben, ein einzelnes Verb, selbst gewählte Conjugationgroups und Verben oder Ihre anstehenden Fragen oder Fehler tut das nicht, ebenso wenig die zehn weiteren Fragen, die Sie anhängen können.
```

## The practice hub (2026-11-14)

Adds the parameter `source`, with the one value `tab`, to the existing signal `tapViewLeaderboard`
when the leaderboard is opened from the Quiz tab rather than from Settings. The bullet already says
"viewing the leaderboard", so its wording does not change. The Quiz tab now shows the results of
the last quiz (how many answers were right, the score, the level, and the day), which the app keeps
on the device with the practice record and never sends, so the practice-record paragraph added in
the practice-record section above names it.

### English

The practice-record paragraph now reads:

```
The app also keeps a practice record: which conjugations you have practiced in quizzes and on review cards, whether your last answer to each was right, when each is due for review, and the results of your last quiz, so that it can show review cards, bring back what you missed, and show how your last quiz went. The record stays on your device and is never sent. Reset Practice in Settings erases it.
```

### German

Der Absatz über den Übungsstand lautet nun:

```
Die App führt außerdem einen Übungsstand: welche Konjugationen Sie im Quiz und auf Wiederholungskarten geübt haben, ob Ihre letzte Antwort darauf richtig war, wann jede wieder zur Wiederholung ansteht und das Ergebnis Ihres letzten Quiz, damit sie Wiederholungskarten zeigen, Verfehltes wiederholen und zeigen kann, wie Ihr letztes Quiz lief. Der Übungsstand bleibt auf Ihrem Gerät und wird nie gesendet. „Übungsstand zurücksetzen“ in den Einstellungen löscht ihn.
```

## Verb Essentials (2026-11-14)

Adds the value `verbEssentials` to the quiz signals' `source`, for Verb Essentials, an exercise
begun from the Quiz tab that asks three conjugations of each of five strong verbs. Its rounds are
fifteen questions, so the bullet's "a round of ten questions" becomes "a round of questions". Its
`completeQuiz` carries `questionCount` as other quizzes do, since a round's length depends on no
answer. It posts no score. The lines change the first quiz bullet and the section 6 sentence as
given in the Review and My Mistakes section above.

### English

The first quiz bullet in section 2 now reads:

```
- Quiz lifecycle events (starting, quitting, completing a round of questions, and how many rounds the quiz has reached), and where the quiz was begun: the quiz screen, your own verbs, a verb's page, a collection, and which collection, a quiz you put together, and whether you chose conjugationgroups, verbs, or both (not which), a practice set someone shared with you, and whether it came as a link or a QR code, a review of your due questions or of your mistakes, or the Verb Essentials exercise
```

The sentence in section 6 now reads:

```
Only the first ten questions of a quiz over all verbs post a score, to the leaderboard of the quiz's level; a quiz over your own verbs, a single verb, conjugationgroups and verbs you chose, or your due questions or mistakes does not, nor does Verb Essentials, and neither do the ten more questions you may add.
```

### German

Der erste Punkt über das Quiz in Abschnitt 2 lautet nun:

```
- Quiz-Lebenszyklus-Ereignisse (Starten, Abbrechen, Abschließen einer Fragerunde und wie viele Runden das Quiz erreicht hat) und wo das Quiz begonnen wurde: auf dem Quiz-Bildschirm, mit Ihren eigenen Verben, auf der Seite eines Verbs, in einer Sammlung, samt der Angabe, welche Sammlung, in einem selbst zusammengestellten Quiz, samt der Angabe, ob Sie Conjugationgroups, Verben oder beides gewählt haben (nicht aber, welche), in einem Übungsset, das jemand mit Ihnen geteilt hat, samt der Angabe, ob es als Link oder als QR-Code kam, bei der Wiederholung Ihrer anstehenden Fragen oder Ihrer Fehler oder in der Übung „Verb-Grundlagen“
```

Der Satz in Abschnitt 6 lautet nun:

```
Nur die ersten zehn Fragen eines Quiz über alle Verben reichen ein Ergebnis ein, und zwar in der Bestenliste der Stufe des Quiz; ein Quiz über Ihre eigenen Verben, ein einzelnes Verb, selbst gewählte Conjugationgroups und Verben oder Ihre anstehenden Fragen oder Fehler tut das nicht, ebenso wenig die Verb-Grundlagen und die zehn weiteren Fragen, die Sie anhängen können.
```

## Ablaut-group practice (2026-11-15)

Adds the values `ablautAlone` and `ablautMixed` to the quiz signals' `source`, for the practice of
an ablaut group alone or mixed with the groups the learner knows. `startQuiz` carries the group's
`collection` key, as a collection's quiz already does; the key names a fixed list, not anything
the learner typed. A mixed session sends neither `questionCount` nor `questionNumber`, since its
length can depend on which groups the learner knows. Which groups are known is computed on the
device from the practice record and is never sent. Neither session posts a score. The lines change
the first quiz bullet and the section 6 sentence as given in the Verb Essentials section above.

### English

The first quiz bullet in section 2 now reads:

```
- Quiz lifecycle events (starting, quitting, completing a round of questions, and how many rounds the quiz has reached), and where the quiz was begun: the quiz screen, your own verbs, a verb's page, a collection, and which collection, a quiz you put together, and whether you chose conjugationgroups, verbs, or both (not which), a practice set someone shared with you, and whether it came as a link or a QR code, a review of your due questions or of your mistakes, the Verb Essentials exercise, or the practice of an ablaut group, alone or mixed, and which group
```

The sentence in section 6 now reads:

```
Only the first ten questions of a quiz over all verbs post a score, to the leaderboard of the quiz's level; a quiz over your own verbs, a single verb, conjugationgroups and verbs you chose, or your due questions or mistakes does not, nor do Verb Essentials and the practice of an ablaut group, and neither do the ten more questions you may add.
```

### German

Der erste Punkt über das Quiz in Abschnitt 2 lautet nun:

```
- Quiz-Lebenszyklus-Ereignisse (Starten, Abbrechen, Abschließen einer Fragerunde und wie viele Runden das Quiz erreicht hat) und wo das Quiz begonnen wurde: auf dem Quiz-Bildschirm, mit Ihren eigenen Verben, auf der Seite eines Verbs, in einer Sammlung, samt der Angabe, welche Sammlung, in einem selbst zusammengestellten Quiz, samt der Angabe, ob Sie Conjugationgroups, Verben oder beides gewählt haben (nicht aber, welche), in einem Übungsset, das jemand mit Ihnen geteilt hat, samt der Angabe, ob es als Link oder als QR-Code kam, bei der Wiederholung Ihrer anstehenden Fragen oder Ihrer Fehler, in der Übung „Verb-Grundlagen“ oder in der Übung einer Ablautgruppe, allein oder gemischt, samt der Angabe, welche Gruppe
```

Der Satz in Abschnitt 6 lautet nun:

```
Nur die ersten zehn Fragen eines Quiz über alle Verben reichen ein Ergebnis ein, und zwar in der Bestenliste der Stufe des Quiz; ein Quiz über Ihre eigenen Verben, ein einzelnes Verb, selbst gewählte Conjugationgroups und Verben oder Ihre anstehenden Fragen oder Fehler tut das nicht, ebenso wenig die Verb-Grundlagen, die Übung einer Ablautgruppe und die zehn weiteren Fragen, die Sie anhängen können.
```

## Name the Conjugation (2026-11-15)

Adds the value `recognition` to the quiz signals' `source`, for Name the Conjugation, an exercise
begun from the Quiz tab that shows a conjugation and asks for its verb, conjugationgroup, and
person. Its rounds are ten questions, so `completeQuiz` carries `questionCount` as the default quiz
does. It posts no score, and its answers are kept neither in the practice record nor anywhere else,
so the practice-record paragraph is unchanged. The lines change the first quiz bullet and the
section 6 sentence as given in the Ablaut-group practice section above.

### English

The first quiz bullet in section 2 now reads:

```
- Quiz lifecycle events (starting, quitting, completing a round of questions, and how many rounds the quiz has reached), and where the quiz was begun: the quiz screen, your own verbs, a verb's page, a collection, and which collection, a quiz you put together, and whether you chose conjugationgroups, verbs, or both (not which), a practice set someone shared with you, and whether it came as a link or a QR code, a review of your due questions or of your mistakes, the Verb Essentials exercise, the practice of an ablaut group, alone or mixed, and which group, or the Name the Conjugation exercise
```

The sentence in section 6 now reads:

```
Only the first ten questions of a quiz over all verbs post a score, to the leaderboard of the quiz's level; a quiz over your own verbs, a single verb, conjugationgroups and verbs you chose, or your due questions or mistakes does not, nor do Verb Essentials, the practice of an ablaut group, and Name the Conjugation, and neither do the ten more questions you may add.
```

### German

Der erste Punkt über das Quiz in Abschnitt 2 lautet nun:

```
- Quiz-Lebenszyklus-Ereignisse (Starten, Abbrechen, Abschließen einer Fragerunde und wie viele Runden das Quiz erreicht hat) und wo das Quiz begonnen wurde: auf dem Quiz-Bildschirm, mit Ihren eigenen Verben, auf der Seite eines Verbs, in einer Sammlung, samt der Angabe, welche Sammlung, in einem selbst zusammengestellten Quiz, samt der Angabe, ob Sie Conjugationgroups, Verben oder beides gewählt haben (nicht aber, welche), in einem Übungsset, das jemand mit Ihnen geteilt hat, samt der Angabe, ob es als Link oder als QR-Code kam, bei der Wiederholung Ihrer anstehenden Fragen oder Ihrer Fehler, in der Übung „Verb-Grundlagen“, in der Übung einer Ablautgruppe, allein oder gemischt, samt der Angabe, welche Gruppe, oder in der Übung „Konjugationen bestimmen“
```

Der Satz in Abschnitt 6 lautet nun:

```
Nur die ersten zehn Fragen eines Quiz über alle Verben reichen ein Ergebnis ein, und zwar in der Bestenliste der Stufe des Quiz; ein Quiz über Ihre eigenen Verben, ein einzelnes Verb, selbst gewählte Conjugationgroups und Verben oder Ihre anstehenden Fragen oder Fehler tut das nicht, ebenso wenig die Verb-Grundlagen, die Übung einer Ablautgruppe, „Konjugationen bestimmen“ und die zehn weiteren Fragen, die Sie anhängen können.
```

## Sentences (2026-11-15)

Adds the value `sentences` to the quiz signals' `source`, for Sentences ("Lückensätze"), an
exercise begun from the Quiz tab that asks a verb's conjugation in a short sentence. Its rounds are
ten questions, so `completeQuiz` carries `questionCount` as the default quiz does. It posts no
score. Its answers go into the practice record, which stays on the device, as every production
answer does, so the practice-record paragraph is unchanged. Opening a verb's example sentence on the
results screen sends nothing: only a right answer's row offers it, so a signal for it would count
right answers (Decision 5). The lines change the first quiz bullet and the section 6 sentence as
given in the Name the Conjugation section above.

### English

The first quiz bullet in section 2 now reads:

```
- Quiz lifecycle events (starting, quitting, completing a round of questions, and how many rounds the quiz has reached), and where the quiz was begun: the quiz screen, your own verbs, a verb's page, a collection, and which collection, a quiz you put together, and whether you chose conjugationgroups, verbs, or both (not which), a practice set someone shared with you, and whether it came as a link or a QR code, a review of your due questions or of your mistakes, the Verb Essentials exercise, the practice of an ablaut group, alone or mixed, and which group, the Name the Conjugation exercise, or the Sentences exercise
```

The sentence in section 6 now reads:

```
Only the first ten questions of a quiz over all verbs post a score, to the leaderboard of the quiz's level; a quiz over your own verbs, a single verb, conjugationgroups and verbs you chose, or your due questions or mistakes does not, nor do Verb Essentials, the practice of an ablaut group, Name the Conjugation, and Sentences, and neither do the ten more questions you may add.
```

### German

Der erste Punkt über das Quiz in Abschnitt 2 lautet nun:

```
- Quiz-Lebenszyklus-Ereignisse (Starten, Abbrechen, Abschließen einer Fragerunde und wie viele Runden das Quiz erreicht hat) und wo das Quiz begonnen wurde: auf dem Quiz-Bildschirm, mit Ihren eigenen Verben, auf der Seite eines Verbs, in einer Sammlung, samt der Angabe, welche Sammlung, in einem selbst zusammengestellten Quiz, samt der Angabe, ob Sie Conjugationgroups, Verben oder beides gewählt haben (nicht aber, welche), in einem Übungsset, das jemand mit Ihnen geteilt hat, samt der Angabe, ob es als Link oder als QR-Code kam, bei der Wiederholung Ihrer anstehenden Fragen oder Ihrer Fehler, in der Übung „Verb-Grundlagen“, in der Übung einer Ablautgruppe, allein oder gemischt, samt der Angabe, welche Gruppe, in der Übung „Konjugationen bestimmen“ oder in der Übung „Lückensätze“
```

Der Satz in Abschnitt 6 lautet nun:

```
Nur die ersten zehn Fragen eines Quiz über alle Verben reichen ein Ergebnis ein, und zwar in der Bestenliste der Stufe des Quiz; ein Quiz über Ihre eigenen Verben, ein einzelnes Verb, selbst gewählte Conjugationgroups und Verben oder Ihre anstehenden Fragen oder Fehler tut das nicht, ebenso wenig die Verb-Grundlagen, die Übung einer Ablautgruppe, „Konjugationen bestimmen“, „Lückensätze“ und die zehn weiteren Fragen, die Sie anhängen können.
```

## Mastery (2026-11-15)

Adds the signal `viewMastery`, sent when the Mastery page, reached from the Quiz tab, appears. It
carries nothing: not the level, and nothing of what the page shows. The page shows, from the
practice record kept on the device, which conjugations the learner has mastered, so the
practice-record paragraph as last given in the practice-hub section above names it. The screens bullet
in section 2 gains the page.

### English

The first bullet in section 2 now reads:

```
- Which screens you visit (verb browser, verb page, family browser, family page, info browser, info article, quiz, mastery, tutor, settings)
```

The practice-record paragraph now reads:

```
The app also keeps a practice record: which conjugations you have practiced in quizzes and on review cards, whether your last answer to each was right, when each is due for review, and the results of your last quiz, so that it can show review cards, bring back what you missed, show how your last quiz went, and show which conjugations you have mastered. The record stays on your device and is never sent. Reset Practice in Settings erases it.
```

### German

Der erste Punkt in Abschnitt 2 lautet nun:

```
- Welche Bildschirme Sie besuchen (Verbbrowser, Verbseite, Familienbrowser, Familienseite, Infobrowser, Infoartikel, Quiz, Lernstand, Tutor, Einstellungen)
```

Der Absatz über den Übungsstand lautet nun:

```
Die App führt außerdem einen Übungsstand: welche Konjugationen Sie im Quiz und auf Wiederholungskarten geübt haben, ob Ihre letzte Antwort darauf richtig war, wann jede wieder zur Wiederholung ansteht und das Ergebnis Ihres letzten Quiz, damit sie Wiederholungskarten zeigen, Verfehltes wiederholen, zeigen kann, wie Ihr letztes Quiz lief, und zeigen kann, welche Konjugationen Sie beherrschen. Der Übungsstand bleibt auf Ihrem Gerät und wird nie gesendet. „Übungsstand zurücksetzen“ in den Einstellungen löscht ihn.
```

## Speed Round (2026-11-15)

Adds the value `speedRound` to the quiz signals' `source`, for the Speed Round ("Blitzrunde"), an
exercise begun from the Quiz tab that asks, for sixty seconds, conjugations the practice record says
the learner has mastered. **It sends no counts**: neither `completeQuiz`'s `questionCount` nor
`quitQuiz`'s and `abandonQuiz`'s `questionNumber`, since a round's length is how many questions the
learner answered in a minute, a measure of the answers (Decision 5). It posts no score. Its answers
go nowhere, not even into the practice record. The learner's best round, the most right answers in
one, is kept on the device beside the practice record and never sent, so the practice-record
paragraph names it. The lines change the first quiz bullet, the section 6 sentence, the Review and
My Mistakes section's sentence about counts, and the practice-record paragraph as last given above.

### English

The first quiz bullet in section 2 now reads:

```
- Quiz lifecycle events (starting, quitting, completing a round of questions, and how many rounds the quiz has reached), and where the quiz was begun: the quiz screen, your own verbs, a verb's page, a collection, and which collection, a quiz you put together, and whether you chose conjugationgroups, verbs, or both (not which), a practice set someone shared with you, and whether it came as a link or a QR code, a review of your due questions or of your mistakes, the Verb Essentials exercise, the practice of an ablaut group, alone or mixed, and which group, the Name the Conjugation exercise, the Sentences exercise, or the Speed Round
```

The sentence in section 6 now reads:

```
Only the first ten questions of a quiz over all verbs post a score, to the leaderboard of the quiz's level; a quiz over your own verbs, a single verb, conjugationgroups and verbs you chose, or your due questions or mistakes does not, nor do Verb Essentials, the practice of an ablaut group, Name the Conjugation, Sentences, and the Speed Round, and neither do the ten more questions you may add.
```

The sentence about counts now reads:

```
A review of your due questions or of your mistakes, and a Speed Round, report neither how many questions they asked nor how far you got, since either would tell how many answers you had missed, or how quickly you answered.
```

The practice-record paragraph now reads:

```
The app also keeps a practice record: which conjugations you have practiced in quizzes and on review cards, whether your last answer to each was right, when each is due for review, the results of your last quiz, and your best Speed Round, so that it can show review cards, bring back what you missed, show how your last quiz went, show which conjugations you have mastered, and show your best. The record stays on your device and is never sent. Reset Practice in Settings erases it.
```

### German

Der erste Punkt über das Quiz in Abschnitt 2 lautet nun:

```
- Quiz-Lebenszyklus-Ereignisse (Starten, Abbrechen, Abschließen einer Fragerunde und wie viele Runden das Quiz erreicht hat) und wo das Quiz begonnen wurde: auf dem Quiz-Bildschirm, mit Ihren eigenen Verben, auf der Seite eines Verbs, in einer Sammlung, samt der Angabe, welche Sammlung, in einem selbst zusammengestellten Quiz, samt der Angabe, ob Sie Conjugationgroups, Verben oder beides gewählt haben (nicht aber, welche), in einem Übungsset, das jemand mit Ihnen geteilt hat, samt der Angabe, ob es als Link oder als QR-Code kam, bei der Wiederholung Ihrer anstehenden Fragen oder Ihrer Fehler, in der Übung „Verb-Grundlagen“, in der Übung einer Ablautgruppe, allein oder gemischt, samt der Angabe, welche Gruppe, in der Übung „Konjugationen bestimmen“, in der Übung „Lückensätze“ oder in der „Blitzrunde“
```

Der Satz in Abschnitt 6 lautet nun:

```
Nur die ersten zehn Fragen eines Quiz über alle Verben reichen ein Ergebnis ein, und zwar in der Bestenliste der Stufe des Quiz; ein Quiz über Ihre eigenen Verben, ein einzelnes Verb, selbst gewählte Conjugationgroups und Verben oder Ihre anstehenden Fragen oder Fehler tut das nicht, ebenso wenig die Verb-Grundlagen, die Übung einer Ablautgruppe, „Konjugationen bestimmen“, „Lückensätze“, die „Blitzrunde“ und die zehn weiteren Fragen, die Sie anhängen können.
```

Der Satz über die Anzahl der Fragen lautet nun:

```
Eine Wiederholung Ihrer anstehenden Fragen oder Ihrer Fehler und eine „Blitzrunde“ melden weder, wie viele Fragen sie gestellt haben, noch, wie weit Sie gekommen sind, denn beides verriete, wie viele Antworten Sie verfehlt hatten oder wie schnell Sie geantwortet haben.
```

Der Absatz über den Übungsstand lautet nun:

```
Die App führt außerdem einen Übungsstand: welche Konjugationen Sie im Quiz und auf Wiederholungskarten geübt haben, ob Ihre letzte Antwort darauf richtig war, wann jede wieder zur Wiederholung ansteht, das Ergebnis Ihres letzten Quiz und Ihren Bestwert in der „Blitzrunde“, damit sie Wiederholungskarten zeigen, Verfehltes wiederholen, zeigen kann, wie Ihr letztes Quiz lief, welche Konjugationen Sie beherrschen und was Ihr Bestwert ist. Der Übungsstand bleibt auf Ihrem Gerät und wird nie gesendet. „Übungsstand zurücksetzen“ in den Einstellungen löscht ihn.
```

## A daily session and a streak (2026-11-15)

Adds the values `daily` and `reminder` to the quiz signals' `source`: a daily session ("Tägliche
Übung") begun from the Quiz tab, and one begun by tapping the daily reminder, which opens the app
and starts the session. `completeQuiz` for a daily session also carries the new parameter `streak`,
the days in a row the learner has finished one, in bands (`1`, `2-6`, `7-29`, `30+`); a streak
awaiting repair is sent as the streak at stake. The daily session sends its question count as the
default quiz does, since it is always ten. Adds the signal `tapDailyReminder`, with the parameter
`enabled` (`true`, `false`, or `denied` when the learner turned the reminder on and refused the
system's request to send notifications). The reminder is a local notification, scheduled by the app
on the device; its text is written there and nothing about it leaves the device. The days on which
daily sessions were finished are kept on the device with the practice record and never sent but as
the band, so the practice-record paragraph names the streak. The lines change the first quiz
bullet, the taps bullet, the section 6 sentence, and the practice-record paragraph as last given
above.

### English

The first quiz bullet in section 2 now reads:

```
- Quiz lifecycle events (starting, quitting, completing a round of questions, and how many rounds the quiz has reached), and where the quiz was begun: the quiz screen, your own verbs, a verb's page, a collection, and which collection, a quiz you put together, and whether you chose conjugationgroups, verbs, or both (not which), a practice set someone shared with you, and whether it came as a link or a QR code, a review of your due questions or of your mistakes, the Verb Essentials exercise, the practice of an ablaut group, alone or mixed, and which group, the Name the Conjugation exercise, the Sentences exercise, the Speed Round, or the daily session, and whether you began it from its reminder. When you finish a daily session, roughly how many days in a row you have finished one (1, 2 to 6, 7 to 29, or 30 or more)
```

The taps bullet in section 2, as last given above, now ends as follows, the "and" before resetting
the practice record moving to the new last item:

```
, resetting your practice record, and turning the daily reminder on or off, and whether you allowed notifications
```

The sentence in section 6 now reads:

```
Only the first ten questions of a quiz over all verbs post a score, to the leaderboard of the quiz's level; a quiz over your own verbs, a single verb, conjugationgroups and verbs you chose, or your due questions or mistakes does not, nor do Verb Essentials, the practice of an ablaut group, Name the Conjugation, Sentences, the Speed Round, and the daily session, and neither do the ten more questions you may add.
```

The practice-record paragraph now reads:

```
The app also keeps a practice record: which conjugations you have practiced in quizzes and on review cards, whether your last answer to each was right, when each is due for review, the results of your last quiz, your best Speed Round, and the days on which you finished a daily session, so that it can show review cards, bring back what you missed, show how your last quiz went, show which conjugations you have mastered, show your best, and show your streak. The record stays on your device and is never sent. Reset Practice in Settings erases it. The daily reminder, if you turn it on, is scheduled on your device, which writes what it says from the record; nothing about it is sent.
```

### German

Der erste Punkt über das Quiz in Abschnitt 2 lautet nun:

```
- Quiz-Lebenszyklus-Ereignisse (Starten, Abbrechen, Abschließen einer Fragerunde und wie viele Runden das Quiz erreicht hat) und wo das Quiz begonnen wurde: auf dem Quiz-Bildschirm, mit Ihren eigenen Verben, auf der Seite eines Verbs, in einer Sammlung, samt der Angabe, welche Sammlung, in einem selbst zusammengestellten Quiz, samt der Angabe, ob Sie Conjugationgroups, Verben oder beides gewählt haben (nicht aber, welche), in einem Übungsset, das jemand mit Ihnen geteilt hat, samt der Angabe, ob es als Link oder als QR-Code kam, bei der Wiederholung Ihrer anstehenden Fragen oder Ihrer Fehler, in der Übung „Verb-Grundlagen“, in der Übung einer Ablautgruppe, allein oder gemischt, samt der Angabe, welche Gruppe, in der Übung „Konjugationen bestimmen“, in der Übung „Lückensätze“, in der „Blitzrunde“ oder in der täglichen Übung, samt der Angabe, ob Sie diese über ihre Erinnerung begonnen haben. Wenn Sie eine tägliche Übung abschließen, ungefähr, an wie vielen Tagen in Folge Sie eine abgeschlossen haben (1, 2 bis 6, 7 bis 29 oder 30 und mehr)
```

Der Punkt über das Antippen in Abschnitt 2, wie oben zuletzt angegeben, endet nun so; das „und“
vor dem Zurücksetzen des Übungsstands rückt zum neuen letzten Glied:

```
, den Übungsstand zurücksetzen und die tägliche Erinnerung ein- oder ausschalten, samt der Angabe, ob Sie Mitteilungen erlaubt haben
```

Der Satz in Abschnitt 6 lautet nun:

```
Nur die ersten zehn Fragen eines Quiz über alle Verben reichen ein Ergebnis ein, und zwar in der Bestenliste der Stufe des Quiz; ein Quiz über Ihre eigenen Verben, ein einzelnes Verb, selbst gewählte Conjugationgroups und Verben oder Ihre anstehenden Fragen oder Fehler tut das nicht, ebenso wenig die Verb-Grundlagen, die Übung einer Ablautgruppe, „Konjugationen bestimmen“, „Lückensätze“, die „Blitzrunde“, die tägliche Übung und die zehn weiteren Fragen, die Sie anhängen können.
```

Der Absatz über den Übungsstand lautet nun:

```
Die App führt außerdem einen Übungsstand: welche Konjugationen Sie im Quiz und auf Wiederholungskarten geübt haben, ob Ihre letzte Antwort darauf richtig war, wann jede wieder zur Wiederholung ansteht, das Ergebnis Ihres letzten Quiz, Ihren Bestwert in der „Blitzrunde“ und die Tage, an denen Sie eine tägliche Übung abgeschlossen haben, damit sie Wiederholungskarten zeigen, Verfehltes wiederholen, zeigen kann, wie Ihr letztes Quiz lief, welche Konjugationen Sie beherrschen, was Ihr Bestwert ist und wie lang Ihre Serie ist. Der Übungsstand bleibt auf Ihrem Gerät und wird nie gesendet. „Übungsstand zurücksetzen“ in den Einstellungen löscht ihn. Die tägliche Erinnerung wird, wenn Sie sie einschalten, auf Ihrem Gerät geplant, das ihren Text aus dem Übungsstand schreibt; nichts davon wird gesendet.
```

## Personal bests and achievements (2026-11-15)

Adds the signal `tapViewAchievements`, with `source` `tab` when sent from the Quiz tab and none
from Settings, when View Achievements is tapped. Nothing about progress is sent with it. The app
now reports progress toward eight Game Center achievements, each earned by mastering conjugations,
to Game Center while the learner is signed in, so section 6 says so; the progress is a percentage
for each achievement, computed on the device from the practice record, which itself is never sent.
The best score of a quiz over all verbs at each level is kept on the device beside the practice
record and never sent, so the practice-record paragraph names it. The lines change the taps bullet
and the practice-record paragraph as last given above, and add a sentence to section 6.

### English

In the taps bullet in section 2, as last given above, "viewing the leaderboard" now reads:

```
viewing the leaderboard or the achievements
```

A new sentence for section 6, after the sentence about which quizzes post a score:

```
If you are signed in to Game Center, the app also reports your progress toward its achievements, which you earn by mastering conjugations, as a percentage for each achievement. It works that progress out on your device from your practice record, which is never sent.
```

The practice-record paragraph now reads:

```
The app also keeps a practice record: which conjugations you have practiced in quizzes and on review cards, whether your last answer to each was right, when each is due for review, the results of your last quiz, your best Speed Round, your best score at each quiz level, and the days on which you finished a daily session, so that it can show review cards, bring back what you missed, show how your last quiz went, show which conjugations you have mastered, show your bests, and show your streak. The record stays on your device and is never sent. Reset Practice in Settings erases it. The daily reminder, if you turn it on, is scheduled on your device, which writes what it says from the record; nothing about it is sent.
```

### German

Im Punkt über das Antippen in Abschnitt 2, wie oben zuletzt angegeben, lautet „die Bestenliste
ansehen“ nun:

```
die Bestenliste oder die Erfolge ansehen
```

Ein neuer Satz für Abschnitt 6, nach dem Satz darüber, welche Quiz ein Ergebnis einreichen:

```
Wenn Sie bei Game Center angemeldet sind, meldet die App außerdem Ihren Fortschritt bei ihren Erfolgen, die Sie durch das Beherrschen von Konjugationen erringen, als Prozentwert je Erfolg. Diesen Fortschritt berechnet sie auf Ihrem Gerät aus Ihrem Übungsstand, der nie gesendet wird.
```

Der Absatz über den Übungsstand lautet nun:

```
Die App führt außerdem einen Übungsstand: welche Konjugationen Sie im Quiz und auf Wiederholungskarten geübt haben, ob Ihre letzte Antwort darauf richtig war, wann jede wieder zur Wiederholung ansteht, das Ergebnis Ihres letzten Quiz, Ihren Bestwert in der „Blitzrunde“, Ihren Bestwert auf jeder Quizstufe und die Tage, an denen Sie eine tägliche Übung abgeschlossen haben, damit sie Wiederholungskarten zeigen, Verfehltes wiederholen, zeigen kann, wie Ihr letztes Quiz lief, welche Konjugationen Sie beherrschen, was Ihre Bestwerte sind und wie lang Ihre Serie ist. Der Übungsstand bleibt auf Ihrem Gerät und wird nie gesendet. „Übungsstand zurücksetzen“ in den Einstellungen löscht ihn. Die tägliche Erinnerung wird, wenn Sie sie einschalten, auf Ihrem Gerät geplant, das ihren Text aus dem Übungsstand schreibt; nichts davon wird gesendet.
```

## The daily challenge (2026-11-15)

Adds the values `challenge`, `challengeLink`, and `challengeWidget` to the quiz signals' `source`: a
daily challenge ("Tägliche Herausforderung") begun from the Quiz tab, from a link in a result
someone shared, or by tapping the quiz widget. The challenge sends its question count as the
default quiz does, since it is always five. Adds the signal `tapShareChallenge`, with the parameter
`level`, the level of the challenge whose result was shared; nothing about the result is sent,
and the shared text goes only where the learner sends it. The results of the challenges finished
lately are kept on the device and never sent, so that the hub can show the day's result and a
challenge is taken once; Reset Practice does not erase them, since each is a day's result rather
than part of the record, so the practice-record paragraph gains a sentence rather than an item. The
lines change the first quiz bullet, the taps bullet, the section 6 sentence, and the
practice-record paragraph as last given above.

### English

In the first quiz bullet in section 2, as last given above, "the Speed Round, or the daily session,
and whether you began it from its reminder." now reads:

```
the Speed Round, the daily session, and whether you began it from its reminder, or the daily challenge, and whether you began it from the quiz screen, from a link someone shared with you, or from the quiz widget.
```

The taps bullet in section 2, as last given above, now ends as follows:

```
, resetting your practice record, turning the daily reminder on or off, and whether you allowed notifications, and sharing the result of a daily challenge, and at which level
```

In the sentence in section 6, "the Speed Round, and the daily session" now reads:

```
the Speed Round, the daily session, and the daily challenge
```

A new last sentence for the practice-record paragraph:

```
The results of the daily challenges you finished lately are kept on your device too, so that the app can show today's and let you share it, and are never sent unless you share them yourself.
```

### German

Im ersten Punkt über das Quiz in Abschnitt 2, wie oben zuletzt angegeben, lautet „in der
„Blitzrunde“ oder in der täglichen Übung, samt der Angabe, ob Sie diese über ihre Erinnerung
begonnen haben.“ nun:

```
in der „Blitzrunde“, in der täglichen Übung, samt der Angabe, ob Sie diese über ihre Erinnerung begonnen haben, oder in der täglichen Herausforderung, samt der Angabe, ob Sie diese auf dem Quiz-Bildschirm, über einen Link, den jemand mit Ihnen geteilt hat, oder über das Quiz-Widget begonnen haben.
```

Der Punkt über das Antippen in Abschnitt 2, wie oben zuletzt angegeben, endet nun so:

```
, den Übungsstand zurücksetzen, die tägliche Erinnerung ein- oder ausschalten, samt der Angabe, ob Sie Mitteilungen erlaubt haben, und das Ergebnis einer täglichen Herausforderung teilen, samt der Angabe, auf welcher Stufe
```

Im Satz in Abschnitt 6 lautet „die „Blitzrunde“, die tägliche Übung“ nun:

```
die „Blitzrunde“, die tägliche Übung, die tägliche Herausforderung
```

Ein neuer letzter Satz für den Absatz über den Übungsstand:

```
Die Ergebnisse der täglichen Herausforderungen, die Sie zuletzt abgeschlossen haben, bleiben ebenfalls auf Ihrem Gerät, damit die App das heutige zeigen und Sie es teilen können, und werden nie gesendet, es sei denn, Sie teilen sie selbst.
```

## The audit (2026-11-15)

No new signal or parameter, and no line above changes. An audit diffed `Analytics.swift` against
`e385749`, the commit before the quiz's redesign began, read every call site, and found each new signal,
parameter key, and `source` value staged above in both languages. It changed one value's meaning
to match the lines already staged. `quitQuiz`'s and `abandonQuiz`'s `questionNumber` counted
re-asks until then. A re-ask follows only a wrong answer, so a question reached of 13 in a round of
ten told that at least three answers were wrong (Decision 5). It now counts the round's questions
alone, which is what "question number reached" in the progress bullet already says.

Josh kept the `quizCorrection` source on 2026-11-15, though a held correction follows only a wrong
answer. It says that a link under a correction was followed, as `mistakes` says that My Mistakes
was begun: a surface, not a count of answers. Nothing is sent for the example sentence that only
a right answer's row offers (see the Sentences section above), and the two rulings stand side by side.

**Two more surfaces, and a review's one completion (Josh, 2026-11-27; recorded 2026-11-29).**
The pedagogy fix plan's review found two sources of the same kind that were never put to Josh.
The Speed Round's row is a button only once five conjugations are mastered, so `speedRound` says
that at least five are, and an ablaut group's Mixed button appears only once another group is
known, so `ablautMixed` says that one is. Josh ruled both surfaces, as `mistakes` and
`quizCorrection` are, and both stay (D14). The same review found that a Review or My Mistakes
session's second `completeQuiz` said that more than ten items were due or missed, since Ten More is
offered only while some remain. Such a session now reports its completion once, at its first
round, and a later round's quit and abandonment send nothing either (D14, extended 2026-11-29; see
the section on an ablaut group named only as one, below).

## A quiz begun from a link (2026-11-24)

No new signal or parameter. A `konjugieren://quiz/daily` or `konjugieren://quiz/challenge` link
without a `source` item starts the daily session or the daily challenge with the quiz signals'
`source` `deeplink`, and a practice set's `quiz/set` link without one does the same
(`World.handleURL`). The links the app writes all carry their own `source` (`reminder`,
`challengeLink`, `challengeWidget`, `sharedLink`, `qrCode`), so `deeplink` comes only from a link
written by hand or by another app. The value names nothing, but the first quiz bullet's list of
where a quiz was begun did not include such a link. Conjuguer's Closing audit found the same gap
on 2026-11-24, and Conjugar's pending policy already covers it. The first quiz bullet in section 2
is given whole below, as the section on a daily session and a streak gives it with the change from
the section on the daily challenge applied, plus the new item, so it replaces both.

### English

The first quiz bullet in section 2 now reads:

```
- Quiz lifecycle events (starting, quitting, completing a round of questions, and how many rounds the quiz has reached), and where the quiz was begun: the quiz screen, your own verbs, a verb's page, a collection, and which collection, a quiz you put together, and whether you chose conjugationgroups, verbs, or both (not which), a practice set someone shared with you, and whether it came as a link or a QR code, a review of your due questions or of your mistakes, the Verb Essentials exercise, the practice of an ablaut group, alone or mixed, and which group, the Name the Conjugation exercise, the Sentences exercise, the Speed Round, the daily session, and whether you began it from its reminder, the daily challenge, and whether you began it from the quiz screen, from a link someone shared with you, or from the quiz widget, or a link from outside the app. When you finish a daily session, roughly how many days in a row you have finished one (1, 2 to 6, 7 to 29, or 30 or more)
```

### German

Der erste Punkt über das Quiz in Abschnitt 2 lautet nun:

```
- Quiz-Lebenszyklus-Ereignisse (Starten, Abbrechen, Abschließen einer Fragerunde und wie viele Runden das Quiz erreicht hat) und wo das Quiz begonnen wurde: auf dem Quiz-Bildschirm, mit Ihren eigenen Verben, auf der Seite eines Verbs, in einer Sammlung, samt der Angabe, welche Sammlung, in einem selbst zusammengestellten Quiz, samt der Angabe, ob Sie Conjugationgroups, Verben oder beides gewählt haben (nicht aber, welche), in einem Übungsset, das jemand mit Ihnen geteilt hat, samt der Angabe, ob es als Link oder als QR-Code kam, bei der Wiederholung Ihrer anstehenden Fragen oder Ihrer Fehler, in der Übung „Verb-Grundlagen“, in der Übung einer Ablautgruppe, allein oder gemischt, samt der Angabe, welche Gruppe, in der Übung „Konjugationen bestimmen“, in der Übung „Lückensätze“, in der „Blitzrunde“, in der täglichen Übung, samt der Angabe, ob Sie diese über ihre Erinnerung begonnen haben, in der täglichen Herausforderung, samt der Angabe, ob Sie diese auf dem Quiz-Bildschirm, über einen Link, den jemand mit Ihnen geteilt hat, oder über das Quiz-Widget begonnen haben, oder über einen Link von außerhalb der App. Wenn Sie eine tägliche Übung abschließen, ungefähr, an wie vielen Tagen in Folge Sie eine abgeschlossen haben (1, 2 bis 6, 7 bis 29 oder 30 und mehr)
```

## Collection progress outlasts My Verbs (2026-11-25)

No new signal or parameter. Phase 3 of [`plans/verb_browse_fixes.md`](../plans/verb_browse_fixes.md)
made a collection's progress count every verb ever opened, so that clearing Recent or deleting a
verb from My Verbs no longer takes "37 of 100 looked up" back to nothing. The list on the device
now keeps, for a verb deleted from My Verbs, the day it was first opened, and only Reset Practice
forgets that (Josh, 2026-11-25). The paragraph about the list, as last given in the practice
record's section above, is still true; a sentence says where the full forget lives, so that a
learner who deletes a verb from My Verbs is not misled about what stays.

### English

The paragraph about the list kept on the device now reads:

```
The app keeps a list of the verbs you have opened and the verbs you have starred, so that it can show your recent verbs, My Verbs, and how many verbs of each collection you have looked up. The list stays on your device and is never sent. Deleting a verb from My Verbs, or clearing your recent verbs, leaves it counted as looked up; Reset Practice in Settings forgets which verbs you have looked up.
```

### German

Der Absatz über die Liste auf dem Gerät lautet nun:

```
Die App führt eine Liste der Verben, die Sie geöffnet, und der Verben, die Sie mit einem Stern markiert haben, damit sie Ihre zuletzt geöffneten Verben, „Meine Verben“ und die Zahl der nachgeschlagenen Verben jeder Sammlung zeigen kann. Die Liste bleibt auf Ihrem Gerät und wird nie gesendet. Wenn Sie ein Verb aus „Meine Verben“ löschen oder Ihre zuletzt geöffneten Verben leeren, zählt es weiter als nachgeschlagen; „Übungsstand zurücksetzen“ in den Einstellungen vergisst, welche Verben Sie nachgeschlagen haben.
```

## The Related Verbs card, and time under a sheet (2026-11-26)

Phase 7 of [`plans/verb_browse_fixes.md`](../plans/verb_browse_fixes.md) adds `related`, the
Related Verbs card at the foot of a verb page, to `leaveVerbView`'s `deepestSection`. It also ends
a page's visit while an article or a Test Me quiz covers it, and begins a new one when the sheet
closes (Josh, 2026-11-26), so the dwell is time with the page in view. Both change the scroll
bullet of the lookup section above, which this version replaces.

### English

The bullet about scrolling a verb's page in section 2 now reads:

```
- How far down a verb's page you scrolled (its top, the conjugation tables, the etymology, the example sentence, or the related verbs), and roughly how long the page was in view (under 5 seconds, 5 to 15 seconds, 15 to 60 seconds, or longer)
```

### German

Der Punkt über das Scrollen auf der Seite eines Verbs in Abschnitt 2 lautet nun:

```
- Wie weit Sie auf der Seite eines Verbs nach unten gescrollt haben (ihr Anfang, die Konjugationstabellen, die Etymologie, der Beispielsatz oder die verwandten Verben) und ungefähr, wie lange die Seite zu sehen war (unter 5 Sekunden, 5 bis 15 Sekunden, 15 bis 60 Sekunden oder länger)
```

## The Mastery page's links (2026-11-28)

Begins sending the `mastery` source for verb pages opened from a verb row of the Mastery page,
which Phase 4 of [`plans/pedagogy_fixes.md`](../plans/pedagogy_fixes.md) links again. The first
bullet of the lookup section covers it with "for example", as it covers `reviewCard` and
`quizCorrection`, so no line changes. The source says only that a row of the page was tapped,
never which verb or how far it was mastered (Decision 5).

The same phase keeps one more thing on the device: the day the review card was last dismissed
before its conjugations were revealed, so that the card stays hidden for the rest of that day. It
is never sent, and Reset Practice forgets it. It is not practice, so the practice record's paragraph
need not name it, but Phase 10's P6, which corrects what that paragraph says the device keeps,
should weigh it beside the lookups and the wrong answers.

## Shorter rounds for a small quiz (2026-11-28)

No new signal or parameter, but a new value. Phase 6 of
[`plans/pedagogy_fixes.md`](../plans/pedagogy_fixes.md) makes a round ask no question twice, and
Ten More ask none that the session has asked while others remain (Josh's D9, 2026-11-27). A quiz
whose verbs and conjugationgroups hold fewer than ten questions, such as a one-verb ablaut group at
Beginner, which holds nine, now gets a shorter round, and a session over a small collection ends
when it has asked them all. `completeQuiz`'s `questionCount` can therefore be 9, or 36 for the
modal verbs at Beginner, rather than always a multiple of ten. The value says how small the quiz's
choice of verbs and conjugationgroups is, not which, and nothing about the answers (Decision 5).
The first quiz bullet said the signal tells "how many rounds the quiz has reached", which a short
round makes untrue, so the bullet as the section on a quiz begun from a link gives it changes in
those words alone and replaces that version.

### English

The first quiz bullet in section 2 now reads:

```
- Quiz lifecycle events (starting, quitting, completing a round of questions, and how many questions its rounds have asked), and where the quiz was begun: the quiz screen, your own verbs, a verb's page, a collection, and which collection, a quiz you put together, and whether you chose conjugationgroups, verbs, or both (not which), a practice set someone shared with you, and whether it came as a link or a QR code, a review of your due questions or of your mistakes, the Verb Essentials exercise, the practice of an ablaut group, alone or mixed, and which group, the Name the Conjugation exercise, the Sentences exercise, the Speed Round, the daily session, and whether you began it from its reminder, the daily challenge, and whether you began it from the quiz screen, from a link someone shared with you, or from the quiz widget, or a link from outside the app. When you finish a daily session, roughly how many days in a row you have finished one (1, 2 to 6, 7 to 29, or 30 or more)
```

### German

Der erste Punkt über das Quiz in Abschnitt 2 lautet nun:

```
- Quiz-Lebenszyklus-Ereignisse (Starten, Abbrechen, Abschließen einer Fragerunde und wie viele Fragen seine Runden gestellt haben) und wo das Quiz begonnen wurde: auf dem Quiz-Bildschirm, mit Ihren eigenen Verben, auf der Seite eines Verbs, in einer Sammlung, samt der Angabe, welche Sammlung, in einem selbst zusammengestellten Quiz, samt der Angabe, ob Sie Conjugationgroups, Verben oder beides gewählt haben (nicht aber, welche), in einem Übungsset, das jemand mit Ihnen geteilt hat, samt der Angabe, ob es als Link oder als QR-Code kam, bei der Wiederholung Ihrer anstehenden Fragen oder Ihrer Fehler, in der Übung „Verb-Grundlagen“, in der Übung einer Ablautgruppe, allein oder gemischt, samt der Angabe, welche Gruppe, in der Übung „Konjugationen bestimmen“, in der Übung „Lückensätze“, in der „Blitzrunde“, in der täglichen Übung, samt der Angabe, ob Sie diese über ihre Erinnerung begonnen haben, in der täglichen Herausforderung, samt der Angabe, ob Sie diese auf dem Quiz-Bildschirm, über einen Link, den jemand mit Ihnen geteilt hat, oder über das Quiz-Widget begonnen haben, oder über einen Link von außerhalb der App. Wenn Sie eine tägliche Übung abschließen, ungefähr, an wie vielen Tagen in Folge Sie eine abgeschlossen haben (1, 2 bis 6, 7 bis 29 oder 30 und mehr)
```

## The daily challenge's link, and a challenge taken from its first answer (2026-11-29)

No new signal or parameter. Phase 7 of [`plans/pedagogy_fixes.md`](../plans/pedagogy_fixes.md)
changes two things the daily challenge section describes.

- **The shared link gains `version`**, eight hexadecimal digits such as `3d37d11b`, so that the app
  that opens a friend's link can say when its own challenge may ask other questions (Josh's D11,
  2026-11-27). The digits are a hash of the app's verbs and the draw's code at the challenge's
  level, the same on every device with the same version of the app, and say nothing about the
  learner, the result, or the device. The shared text goes only where the learner sends it, as
  before, and the link is never sent as a signal.
- **A challenge is taken from its first answer**, and its result is kept from then on, with the
  questions not yet answered counted wrong, so that a challenge quit or left part way cannot be
  taken again with its answers seen. What is kept is the same five outcomes as before, on the
  device only. The practice-record paragraph's last sentence said the results of the challenges
  "you finished lately", which a quit challenge's result makes untrue, so that sentence, as the
  daily challenge section gives it, changes in those words alone and replaces that version.

### English

The last sentence of the practice-record paragraph now reads:

```
The results of the daily challenges you took lately, counted from your first answer, are kept on your device too, so that the app can show today's and let you share it, and are never sent unless you share them yourself.
```

### German

Der letzte Satz des Absatzes über den Übungsstand lautet nun:

```
Die Ergebnisse der täglichen Herausforderungen, die Sie zuletzt angenommen haben, gezählt ab Ihrer ersten Antwort, bleiben ebenfalls auf Ihrem Gerät, damit die App das heutige zeigen und Sie es teilen können, und werden nie gesendet, es sei denn, Sie teilen sie selbst.
```

## An ablaut group named only as one, and a review's one completion (2026-11-29)

No new signal or key, but `collection` takes a new value and one signal is sent less often. Phase 9
of [`plans/pedagogy_fixes.md`](../plans/pedagogy_fixes.md) answers Josh's D14 of 2026-11-27.

- **`startQuiz` and `tapShareCollection` name an ablaut group only as `ablautGroup`.** Eighteen
  groups hold one verb, so a group's key, `ablaut-` and its exemplar, named the verb a quiz over
  such a group asked. The three fixed lists keep their keys (`top100`, `modals`, `sein`). The
  share button beneath a quiz's correction, on the group the correction opened, sends no
  `collection` at all. `viewCollection` was not part of the ruling and still names the group,
  except after a correction.
- **A Review or My Mistakes session signals its first round alone.** Ten More is offered only
  while due or missed items remain, so a second completion said that more than ten were. A later
  round sends no `completeQuiz`, no `quitQuiz` if it is quit, and no `abandonQuiz` if the app is
  left during it (Josh, 2026-11-27, and for the quit and the abandonment 2026-11-29).
- **`speedRound` and `ablautMixed` are surfaces**, as `mistakes` and `quizCorrection` are (Josh,
  2026-11-27), and stay. The audit section above records the ruling (Phase 10).

These lines change one phrase of the taps bullet as last given, and replace the first quiz bullet
as the section on shorter rounds gives it and the sentence about counts as the Speed Round section
gives it. The words "(not which)" in the custom quiz's and practice set's clauses are Phase 10's
P7, and are left as they stand here.

### English

In the taps bullet in section 2, as last given above, "sharing a collection, with which collection" now reads:

```
sharing a collection, with which of the three fixed lists it is (the 100 most frequent verbs, the modal verbs, or the verbs with sein), or only that it is an ablaut group, never which
```

The first quiz bullet in section 2 now reads:

```
- Quiz lifecycle events (starting, quitting, completing a round of questions, and how many questions its rounds have asked), and where the quiz was begun: the quiz screen, your own verbs, a verb's page, a collection, and which of the three fixed lists it was, or only that it was an ablaut group, never which, a quiz you put together, and whether you chose conjugationgroups, verbs, or both (not which), a practice set someone shared with you, and whether it came as a link or a QR code, a review of your due questions or of your mistakes, the Verb Essentials exercise, the practice of an ablaut group, alone or mixed (not which group), the Name the Conjugation exercise, the Sentences exercise, the Speed Round, the daily session, and whether you began it from its reminder, the daily challenge, and whether you began it from the quiz screen, from a link someone shared with you, or from the quiz widget, or a link from outside the app. When you finish a daily session, roughly how many days in a row you have finished one (1, 2 to 6, 7 to 29, or 30 or more)
```

The sentence about counts now reads:

```
A review of your due questions or of your mistakes, and a Speed Round, report neither how many questions they asked nor how far you got, and a review reports only its first round, not finishing, quitting, or leaving any later one, since any of these would tell how many answers you had missed, or how quickly you answered.
```

### German

Im Punkt über das Antippen in Abschnitt 2, wie zuletzt oben angegeben, lautet „eine Sammlung teilen, samt der Angabe, welche Sammlung“ nun:

```
eine Sammlung teilen, samt der Angabe, welche der drei festen Listen es ist (die 100 häufigsten Verben, die Modalverben oder die Verben mit sein), oder nur, dass es eine Ablautgruppe ist, nie aber, welche
```

Der erste Punkt über das Quiz in Abschnitt 2 lautet nun:

```
- Quiz-Lebenszyklus-Ereignisse (Starten, Abbrechen, Abschließen einer Fragerunde und wie viele Fragen seine Runden gestellt haben) und wo das Quiz begonnen wurde: auf dem Quiz-Bildschirm, mit Ihren eigenen Verben, auf der Seite eines Verbs, in einer Sammlung, samt der Angabe, welche der drei festen Listen es war, oder nur, dass es eine Ablautgruppe war, nie aber, welche, in einem selbst zusammengestellten Quiz, samt der Angabe, ob Sie Conjugationgroups, Verben oder beides gewählt haben (nicht aber, welche), in einem Übungsset, das jemand mit Ihnen geteilt hat, samt der Angabe, ob es als Link oder als QR-Code kam, bei der Wiederholung Ihrer anstehenden Fragen oder Ihrer Fehler, in der Übung „Verb-Grundlagen“, in der Übung einer Ablautgruppe, allein oder gemischt (nicht aber, welcher Gruppe), in der Übung „Konjugationen bestimmen“, in der Übung „Lückensätze“, in der „Blitzrunde“, in der täglichen Übung, samt der Angabe, ob Sie diese über ihre Erinnerung begonnen haben, in der täglichen Herausforderung, samt der Angabe, ob Sie diese auf dem Quiz-Bildschirm, über einen Link, den jemand mit Ihnen geteilt hat, oder über das Quiz-Widget begonnen haben, oder über einen Link von außerhalb der App. Wenn Sie eine tägliche Übung abschließen, ungefähr, an wie vielen Tagen in Folge Sie eine abgeschlossen haben (1, 2 bis 6, 7 bis 29 oder 30 und mehr)
```

Der Satz über die Anzahl der Fragen lautet nun:

```
Eine Wiederholung Ihrer anstehenden Fragen oder Ihrer Fehler und eine „Blitzrunde“ melden weder, wie viele Fragen sie gestellt haben, noch, wie weit Sie gekommen sind, und eine Wiederholung meldet nur ihre erste Runde, nicht aber, ob Sie eine spätere abgeschlossen, abgebrochen oder verlassen haben, denn all das verriete, wie viele Antworten Sie verfehlt hatten oder wie schnell Sie geantwortet haben.
```

## What a tap says, what the device keeps, and a quiz's choice (2026-11-29)

No new signal, key, or value. Phase 10 of [`plans/pedagogy_fixes.md`](../plans/pedagogy_fixes.md)
corrects lines staged above that the code had made untrue, and gives five of them whole, so that
release day splices one version of each rather than a chain of phrase changes. Each replaces every
version above it.

- **The paragraph after the list** (P5). The lookup section's version says that a screen visit or a
  tap carries nothing but the details about verb pages and searches, and that nothing on the screen
  is sent. Later sections add details to taps that concern neither: whether a verb was starred,
  which collection was shared, how a practice set was shared, whether the reminder was turned on,
  and a shared challenge's level. A collection's name, a level, and a star are on the screen. The
  paragraph now points at the details listed, and keeps only the promise about what is typed. The
  lookup section's version also dropped the published sentence about the tutor's messages, which
  is still true, so it returns.
- **The taps bullet**, whole. `tapViewLeaderboard` and `tapViewAchievements` carry `source` `tab`
  from the Quiz tab and nothing from Settings, which no line said; the practice-hub section judged
  the bullet's wording enough, but with the paragraph above it must be listed. The bullet also
  loses the "and" before sharing a collection, which a phrase-by-phrase splice would have left in
  the middle of the list.
- **The first quiz bullet**, whole (P7). Its custom quiz said "(not which)", untrue since a custom
  quiz over the modal verbs sends `collection` `modals`, and its practice set said nothing of
  `customChoice` or `collection`, which a practice set's `startQuiz` sends as a custom quiz's does.
  Both now share one sentence after the list, which says what Josh's D14 made true: the modal verbs
  and the verbs with sein by name, an ablaut group only as one, and nothing else of the choice. (A
  custom quiz offers the frequency bands, not the `top100` collection, so only those two lists can
  be named.) The lifecycle list gains closing the app during a quiz, which `abandonQuiz` reports
  with the quiz's `source` and which only the level and progress bullets named.
- **The practice-record paragraph**, whole (P6). It names two things the device keeps and it did
  not: the wrong answers kept for the tutor (`QuizErrorHistory`, the 200 most recent, each with the
  verb, what was typed, and the right answer), and the key conjugations that opening a strong
  verb's page puts into the record (`PracticeStore.recordLookup`). Reset Practice erases both. The
  review card's dismissal day, which the Mastery-links section asked this phase to weigh, stays
  out: it is a date, not practice, it is never sent, and these paragraphs have never listed what
  the device keeps for the interface's sake, such as the settings or a custom quiz's choice.
- **The collection bullet**, whole. `viewCollection` named every ablaut group by its key, `ablaut-`
  and its exemplar, as the browse plan decided, and for eighteen groups the exemplar is the group's
  only verb. Every line was literally true, since the paragraph after the list speaks of a verb's
  page and this bullet said "an ablaut group", but a reader would not guess that the group's name
  was a verb. Josh left the call to the session (2026-11-29), which stopped the signal rather than
  explain it: a group of one verb is now viewed as `ablautGroup`, as a quiz or a share names any
  group, and a group of several keeps its key. The bullet says so.
- **Handoff**, a new paragraph (P6). While a verb page is on screen, one opened from a correction
  included, `VerbView` offers it through Handoff with the infinitive in `userInfo`. That predates
  the pedagogy work and goes only to the learner's own devices, but the policy never said so.

The sentence about counts, the section 6 sentence, and the paragraph about the list kept on the
device stand as last given above. So does the practice-set bullet.

### English

The paragraph after the list now reads:

```
A screen visit or a tap is recorded only as having happened, apart from the details listed above. Nothing you type is sent with any event. That you sent the tutor a message is recorded; the message itself is not. That you searched is recorded, with the rough counts above; what you typed is not. That you opened a verb's page is recorded; which verb is not.
```

The bullet about taps in section 2 now reads:

```
- Taps on a few buttons: playing the game, rating or reviewing the app, showing the introduction, viewing the leaderboard or the achievements, and whether from the quiz screen or from Settings, sending a message to the tutor, asking for an error to be explained, deleting the chat history, opening a conjugationgroup's article from a verb's page, sharing a verb's page, starring a verb or removing its star, testing yourself on a verb from its page, revealing the conjugations on a review card, sharing a collection, with which of the three fixed lists it is (the 100 most frequent verbs, the modal verbs, or the verbs with sein), or only that it is an ablaut group, never which, sharing a practice set, as a link or a QR code, and whether it holds conjugationgroups, verbs, or both (not which), keeping a shared practice set as your own quiz, resetting your practice record, turning the daily reminder on or off, and whether you allowed notifications, and sharing the result of a daily challenge, and at which level
```

The bullet about collections, which follows the one about review cards, now reads:

```
- Which collection of verbs you opened, such as the modal verbs or an ablaut group of several verbs (a group of one verb is recorded only as an ablaut group), and whether you opened it in the app, from a shared link, or from another link
```

The first quiz bullet in section 2 now reads:

```
- Quiz lifecycle events (starting, quitting, completing a round of questions, closing the app during a quiz, and how many questions its rounds have asked), and where the quiz was begun: the quiz screen, your own verbs, a verb's page, a collection, and which of the three fixed lists it was, or only that it was an ablaut group, never which, a quiz you put together, a practice set someone shared with you, and whether it came as a link or a QR code, a review of your due questions or of your mistakes, the Verb Essentials exercise, the practice of an ablaut group, alone or mixed (not which group), the Name the Conjugation exercise, the Sentences exercise, the Speed Round, the daily session, and whether you began it from its reminder, the daily challenge, and whether you began it from the quiz screen, from a link someone shared with you, or from the quiz widget, or a link from outside the app. For a quiz you put together or a practice set, whether it holds conjugationgroups, verbs, or both, but not which, except that the modal verbs and the verbs with sein are named as such, and an ablaut group only as one. When you finish a daily session, roughly how many days in a row you have finished one (1, 2 to 6, 7 to 29, or 30 or more)
```

The practice-record paragraph now reads:

```
The app also keeps a practice record: which conjugations you have practiced in quizzes and on review cards, whether your last answer to each was right, when each is due for review, the results of your last quiz, your best Speed Round, your best score at each quiz level, and the days on which you finished a daily session, so that it can show review cards, bring back what you missed, show how your last quiz went, show which conjugations you have mastered, show your bests, and show your streak. Opening the page of a strong verb, such as singen, puts its key conjugations into the record too, so that review cards can offer them. The record also holds your most recent wrong answers, up to 200, each with its verb, what you typed, and the right answer, so that the tutor can suggest what to practice; the tutor runs on your device. The record stays on your device and is never sent. Reset Practice in Settings erases it. The daily reminder, if you turn it on, is scheduled on your device, which writes what it says from the record; nothing about it is sent. The results of the daily challenges you took lately, counted from your first answer, are kept on your device too, so that the app can show today's and let you share it, and are never sent unless you share them yourself.
```

A new paragraph follows it:

```
While a verb's page is open, the app offers it through Handoff to your other Apple devices signed in to the same Apple Account, so that you can open the same page there. Handoff, which Apple provides, passes the verb's name only between your own devices; the app sends it nowhere else.
```

### German

Der Absatz nach der Liste lautet nun:

```
Ein Bildschirmbesuch oder ein Antippen wird nur als Ereignis erfasst, abgesehen von den oben genannten Angaben. Nichts, was Sie eingeben, wird mit einem Ereignis gesendet. Erfasst wird, dass Sie dem Tutor eine Nachricht gesendet haben, nicht aber die Nachricht selbst. Erfasst wird, dass Sie gesucht haben, mit den oben genannten groben Zahlen, nicht aber, was Sie eingegeben haben. Erfasst wird, dass Sie die Seite eines Verbs geöffnet haben, nicht aber, welches Verb.
```

Der Punkt über das Antippen in Abschnitt 2 lautet nun:

```
- Das Antippen einiger Schaltflächen: das Spiel starten, die App bewerten oder rezensieren, die Einführung anzeigen, die Bestenliste oder die Erfolge ansehen, samt der Angabe, ob auf dem Quiz-Bildschirm oder in den Einstellungen, dem Tutor eine Nachricht senden, einen Fehler erklären lassen, den Chatverlauf löschen, den Artikel über eine Conjugationgroup von der Seite eines Verbs aus öffnen, die Seite eines Verbs teilen, ein Verb mit einem Stern markieren oder den Stern entfernen, sich auf der Seite eines Verbs zu diesem Verb abfragen lassen, die Konjugationen auf einer Wiederholungskarte aufdecken, eine Sammlung teilen, samt der Angabe, welche der drei festen Listen es ist (die 100 häufigsten Verben, die Modalverben oder die Verben mit sein), oder nur, dass es eine Ablautgruppe ist, nie aber, welche, ein Übungsset als Link oder QR-Code teilen, samt der Angabe, ob es Conjugationgroups, Verben oder beides enthält (nicht aber, welche), ein geteiltes Übungsset als eigenes Quiz behalten, den Übungsstand zurücksetzen, die tägliche Erinnerung ein- oder ausschalten, samt der Angabe, ob Sie Mitteilungen erlaubt haben, und das Ergebnis einer täglichen Herausforderung teilen, samt der Angabe, auf welcher Stufe
```

Der Punkt über Sammlungen, der dem über Wiederholungskarten folgt, lautet nun:

```
- Welche Sammlung von Verben Sie geöffnet haben, etwa die Modalverben oder eine Ablautgruppe mit mehreren Verben (eine Gruppe mit nur einem Verb wird nur als Ablautgruppe erfasst), und ob Sie sie in der App, über einen geteilten Link oder über einen anderen Link geöffnet haben
```

Der erste Punkt über das Quiz in Abschnitt 2 lautet nun:

```
- Quiz-Lebenszyklus-Ereignisse (Starten, Abbrechen, Abschließen einer Fragerunde, Schließen der App während eines Quiz und wie viele Fragen seine Runden gestellt haben) und wo das Quiz begonnen wurde: auf dem Quiz-Bildschirm, mit Ihren eigenen Verben, auf der Seite eines Verbs, in einer Sammlung, samt der Angabe, welche der drei festen Listen es war, oder nur, dass es eine Ablautgruppe war, nie aber, welche, in einem selbst zusammengestellten Quiz, in einem Übungsset, das jemand mit Ihnen geteilt hat, samt der Angabe, ob es als Link oder als QR-Code kam, bei der Wiederholung Ihrer anstehenden Fragen oder Ihrer Fehler, in der Übung „Verb-Grundlagen“, in der Übung einer Ablautgruppe, allein oder gemischt (nicht aber, welcher Gruppe), in der Übung „Konjugationen bestimmen“, in der Übung „Lückensätze“, in der „Blitzrunde“, in der täglichen Übung, samt der Angabe, ob Sie diese über ihre Erinnerung begonnen haben, in der täglichen Herausforderung, samt der Angabe, ob Sie diese auf dem Quiz-Bildschirm, über einen Link, den jemand mit Ihnen geteilt hat, oder über das Quiz-Widget begonnen haben, oder über einen Link von außerhalb der App. Bei einem selbst zusammengestellten Quiz oder einem Übungsset, ob es Conjugationgroups, Verben oder beides enthält, nicht aber, welche; nur die Modalverben und die Verben mit sein werden als solche genannt, eine Ablautgruppe nur als Ablautgruppe. Wenn Sie eine tägliche Übung abschließen, ungefähr, an wie vielen Tagen in Folge Sie eine abgeschlossen haben (1, 2 bis 6, 7 bis 29 oder 30 und mehr)
```

Der Absatz über den Übungsstand lautet nun:

```
Die App führt außerdem einen Übungsstand: welche Konjugationen Sie im Quiz und auf Wiederholungskarten geübt haben, ob Ihre letzte Antwort darauf richtig war, wann jede wieder zur Wiederholung ansteht, das Ergebnis Ihres letzten Quiz, Ihren Bestwert in der „Blitzrunde“, Ihren Bestwert auf jeder Quizstufe und die Tage, an denen Sie eine tägliche Übung abgeschlossen haben, damit sie Wiederholungskarten zeigen, Verfehltes wiederholen, zeigen kann, wie Ihr letztes Quiz lief, welche Konjugationen Sie beherrschen, was Ihre Bestwerte sind und wie lang Ihre Serie ist. Wenn Sie die Seite eines starken Verbs wie singen öffnen, kommen auch seine wichtigsten Konjugationen in den Übungsstand, damit Wiederholungskarten sie anbieten können. Der Übungsstand enthält außerdem Ihre letzten falschen Antworten, bis zu 200, jeweils mit dem Verb, Ihrer Eingabe und der richtigen Antwort, damit der Tutor Ihnen vorschlagen kann, was Sie üben sollten; der Tutor läuft auf Ihrem Gerät. Der Übungsstand bleibt auf Ihrem Gerät und wird nie gesendet. „Übungsstand zurücksetzen“ in den Einstellungen löscht ihn. Die tägliche Erinnerung wird, wenn Sie sie einschalten, auf Ihrem Gerät geplant, das ihren Text aus dem Übungsstand schreibt; nichts davon wird gesendet. Die Ergebnisse der täglichen Herausforderungen, die Sie zuletzt angenommen haben, gezählt ab Ihrer ersten Antwort, bleiben ebenfalls auf Ihrem Gerät, damit die App das heutige zeigen und Sie es teilen können, und werden nie gesendet, es sei denn, Sie teilen sie selbst.
```

Ein neuer Absatz folgt:

```
Solange die Seite eines Verbs geöffnet ist, bietet die App sie über Handoff Ihren anderen Apple-Geräten an, die mit demselben Apple Account angemeldet sind, damit Sie dieselbe Seite dort öffnen können. Handoff, ein Dienst von Apple, gibt den Namen des Verbs nur zwischen Ihren eigenen Geräten weiter; die App sendet ihn sonst nirgendwohin.
```

## Hashed, not salted (2026-11-29)

No new signal, key, or value. This corrects a published line rather than adding one, so it goes
into **section 4**, replacing its first bullet, not after the taps bullet in section 2. The
published policy says identifiers are "salted and hashed" on the device. `AnalyticsReal` calls
`TelemetryDeck.Config(appID:)` with no salt, and TelemetryDeck's Swift SDK (2.11.0) then salts with
an empty string, so the identifier is hashed with SHA-256 on the device and not salted. Found by
Conjuguer's pedagogy fix plan, whose app had the same line. **Josh chose to reword the line rather
than set a salt (2026-11-29)**, since a salt set now would change every install's hash, and the
dashboard would count each as new once. The server's second hashing is unchanged, so the bullet
after it and the paragraph about reconstructing identifiers stand.

### English

The first bullet of section 4 now reads:

```
- On your device, any identifiers are hashed before leaving the app.
```

### German

Der erste Punkt von Abschnitt 4 lautet nun:

```
- Auf Ihrem Gerät werden alle Kennungen vor dem Verlassen der App gehasht.
```
