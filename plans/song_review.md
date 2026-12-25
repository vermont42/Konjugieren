# Song Review

Brief for an adversarial review of the German song lyric in [`docs/song_lyrics.md`](../docs/song_lyrics.md)
by GPT-6.3 Astra, run through Codex. No native speaker is available, so this review stands in for one on
the written German. It cannot judge the singing.

Everything below the line is the prompt. Run it from an empty folder that holds only `lyric.md`,
`essay_en.txt`, `essay_de.txt`, and `dedication.txt`, so that the reviewer does not see Claude's reasons
for each line.

---

You are a native-level German editor, a lyricist, and a historian of the German language. Review the
German song lyric in `lyric.md`. Try hard to find what is wrong with it. A German audience will hear this
song, and nobody else who knows German will check it before then.

**The song.** An upbeat techno song at 140 BPM for an app that teaches German verb conjugation. The
narrator is the German verb, speaking in the first person, playful and proud. The breakdown is sincere. It
is about the app developer's grandfather. The hook is a chant of principal parts.

**The constraints a fix must respect.** Every verse and breakdown line has ten syllables, weak-strong
throughout, except where a sentence starts mid-line. Line ends in verse 1 ring on short i, in verse 2 on
short a, and in verse 3 on short u. The breakdown's line ends are free.

**Deliberate choices, not errors.** "Es ward Licht" and "es ist vollbracht" echo the Luther Bible. "Te" in
verse 2 names the weak preterite ending. The hook lists infinitive, preterite, and past participle.
Clipped endings such as "Müh" and "unsern" are normal in verse. You may still say that one of these does
not work, if you can say why.

**Check each line for:**

1. **Grammar and spelling.** Case, agreement, word order, punctuation.
2. **Idiom.** Would a native speaker say or sing this? Name anything that sounds translated from English,
   padded to fit the meter, or stilted without a purpose.
3. **Unintended meanings.** Double meanings, awkward associations, and words a listener would mishear,
   since most people will hear this once and without reading it.
4. **Stress.** Any word whose natural stress fights the meter.
5. **Fact.** `essay_en.txt` and `essay_de.txt` are the only authority on history, and `dedication.txt` is
   the only authority on the grandfather. Report a line that says more than its source supports. Allow for
   a narrator who jokes.
6. **Subtitles.** Any English line that misstates the German.

**Rules for findings:**

- Quote the line exactly. Say what is wrong, how sure you are, and how much it matters: `error` (a German
  would wince or be misled), `weak` (works, but a better line is worth having), or `taste`.
- Support every point of grammar, usage, or stress with a source, preferably Duden or DWDS, and give the
  URL you opened. If you could not confirm it, say so.
- Offer one or two replacements for each `error` and `weak`, and count their syllables and mark their
  stresses to prove that they fit.
- Do not pad the list. A line with no problem needs no comment, and "no errors found" is an acceptable
  result. False alarms cost as much as misses here.
- Judge the breakdown separately, in a short paragraph: does it move a German listener, or does anything
  in it ring false?

End with a verdict: sing it as written, fix the named lines first, or rework it. Answer in English and
quote the German. Do not modify any files.
