# Song Research

Research of 2026-12-24 for the song that [`prompts/lyrics.md`](../prompts/lyrics.md) describes: a
techno song about the history of the German verb, sung by Suno, for Konjugieren's onboarding and
end-of-game scene and for a YouTube video. No lyrics exist yet. A session that writes them should
start here, because the good sources are scattered and much of the advice about Suno is untested.

Where it matters, a claim is marked **measured** (counted or timed, here or by its source),
**reported** (someone's experience), or **asserted** (stated without a test).

## Decided by Josh

- The subject is the history of the German verb, from the formation of the Solar System to today, as
  told in `Info.verbHistoryText`.
- The genre is techno, and the song runs four to six minutes.
- It should be very upbeat and danceable, which is what Josh likes about Voguin.
- Claude writes the lyrics, and Suno makes the song, starting on the $10 Pro plan.
- The lyrics are in German, and the video carries English subtitles. See [Language](#language).
- The verb is the narrator and tells its own story, in the first person.
- Each verse's line ends ring on one of the hook's vowels: i, then a, then u.
- The beat is chosen by ear before the lyric is written.
- The song opens on the hook, then goes back to the dying stars.
- The tone is playful and energetic.
- Onboarding gets an instrumental version. The vocals are kept for the end-of-game scene and YouTube.
- The lead voice is female. Claude proposes keeping it clear and natural in the verses, so that learners
  can follow the German, with a group chant or a robotic voice for the hook only.
- Josh's grandfather, Clifford August Schmiesing, is in the song, in its one sincere moment.
  `Info.dedicationText` is the only source for what it says about him. Claude proposes the breakdown,
  where the drums fall away.
- GPT-6.3 Astra reviews the finished lyric adversarially, since no native speaker is available.

Nothing else waits on Josh except his choice of beat.

## Process

1. Claude writes style prompts, which are in [`plans/song_beats.md`](../plans/song_beats.md). Josh
   makes instrumental beats from them in Suno and picks one by ear.
2. Claude measures its tempo and writes a German test lyric to fit: the hook and one verse. Josh adds
   it to the beat with Suno's Add Vocals, and judges the pronunciation.
3. Claude writes the full lyric, and Astra reviews it. Josh reads it aloud, runs it, and names what
   stumbles. Only those lines are rewritten.
4. Josh picks the take by ear.

**The beat comes first because the song must be danceable.** Voguin was made this way: a tech-house
instrumental, then lyrics over it, then a new style. It also fixes the tempo before any syllables are
counted, and it gives onboarding an instrumental early.

**The risk is losing the beat.** Voguin's maker uploaded his as a reference and restyled it, and said
that the sung version came out as a totally different song. Suno's
[Add Vocals](https://help.suno.com/en/articles/6882817) is the closer fit. It layers a sung lyric on an
existing instrumental, and its Audio Strength slider sets how closely the result keeps to that
instrumental. The help page dates from July 2025 and calls the feature a beta, and no source here
tested it on v6.

**The lyric is finalized after the first takes, not before.** Fable's lyric changed in seven lines
once its first takes stumbled on them. WHITEPILL's chorus was rewritten because Suno crushed words
in lines that the scansion scorer had passed. BLISS, whose lyric never changed after the first
takes, was the exception.

**Josh picks the take, because Claude cannot hear one.** On Fable, the model chose from word checks
and a written description of each take. The director rejected that choice as the worst of the
fourteen, and the whole film was made again.

## The hook: "singen, sang, gesungen"

Assonance keeps a vowel and changes the consonants around it. Ablaut keeps the consonants and
changes the vowel. The hook is therefore the subject of the song, and assonance can carry the story
rather than polish it: a verse whose line ends all ring on short i, then one on a, then one on u,
takes the song itself through ablaut.

- **It scans.** Its stresses alternate, SING-en SANG ge-SUNG-en, so each can land on a kick drum.
- **It is for chanting, not holding.** All three vowels are short. WHITEPILL's research found that
  the short vowel of "pill" could not be stretched either.
- **Its speed needs care.** At 128 BPM, one stress per beat is 4.3 syllables a second, faster than
  the 3.6 that Fable reaches. One stress every second beat is a comfortable 2.1.
- **It is familiar.** English speakers know "sing, sang, sung" by heart, and anabology's research
  credits ESCAPE VELOCITY's success to a hook that quoted what its audience already said.

- **It can be danced to.** "Springen" (jump) and "schwingen" (swing) rhyme with it in all three parts,
  so one chant can be both a conjugation drill and instructions to the dancers.

The backup is "trinken, trank, getrunken", which has the same vowels and rhythm.

The corpus holds 115 verbs with this vowel pattern (ablaut groups `singen`, `finden`, and
`gelingen`). Seventeen are simple two-syllable verbs, so any of them fits the hook's slot:

- **Rhyming with "singen" in all three parts:** dingen, dringen, klingen, ringen, schlingen,
  schwingen, springen, wringen, zwingen
- **Sharing its vowels:** binden, finden, schwinden, sinken, stinken, trinken, winden

## Scansion targets

Josh's artifact, [Scansion & Assonance in FABLE](https://claude.ai/artifact/KhDkwwxd5qdmjEj42gc8Wb),
times each word of that song (**measured**, to about a quarter of a beat). Each verse line gets two
bars, reaches its rhyme word about seven beats in, and leaves the last beat for breath. Fourteen
syllables fill the slot at 3.6 a second, and ten leave room at 2.6. The same rates at other tempos:

| Tempo | Two bars last | Syllables per verse line |
|---|---|---|
| 117 BPM (Fable) | 4.1 s | 10 to 14 |
| 128 BPM | 3.8 s | 9 to 13 |
| 132 BPM | 3.6 s | 9 to 12 |
| 140 BPM | 3.4 s | 9 to 12 |

Ten to twelve is a safe target. Anabology's own guide says 10 to 13 for spoken lines and 6 or 7 for
sung hooks. Suno does not always keep the tempo requested: two of his songs ran 1 to 5 percent fast,
and one much more. Measure the take rather than trusting the style field.

Other rules from the artifact and the guide:

- Write natural sentences. Very short lines get dragged, and a list of names reads as a roll call.
- Start verse lines on a weak syllable, and avoid three heavy syllables in a row.
- Leave out small linking words in the hook, because those are what Suno crushes.
- Make the topic plain in the first two lines, and put the hook in the first ten seconds.

Scores are a minimum, not a goal. ESCAPE VELOCITY, his techno song with a reported 20 million views,
scores lowest on both scansion and assonance of the seven songs his guide lists.

## Word budget

| Song | Length | Words | Per minute | Counted from |
|---|---|---|---|---|
| Fable | 4:00 | 468 | 117 | Published lyric |
| Voguin (clip) | 1:02 | 101 | 98 | Published lyric |
| FABLE-OUS | 3:58 | 356 | 90 | YouTube auto-captions |
| ESCAPE VELOCITY | 5:06 | 444 | 87 | Published lyric |
| After the Pop | 5:00 | 415 | 83 | Lyric in the video's description |
| Firestarter (video) | 3:45 | 114 | 30 | YouTube auto-captions |
| Pong (video) | 5:51 | 69 | 12 | YouTube auto-captions |

Josh's slopcore favorites are wordy, and his techno favorites barely speak. The target is about 240
German words in five minutes, which carry what 300 would in English: storytelling verses, and a hook as
bare as "Pong". The German article runs 3,320 words, so more than nine-tenths of it must go. ESCAPE
VELOCITY is the closest model: techno, over five minutes, with spoken verses and a sung chorus.

Voguin shows that danceable need not mean sparse. It is as wordy as the others, but its lines are
short (8 to 10 syllables in the chorus, 5 or 6 in the chant), and many of them tell the listener how
to move. Its pace, about 100 English words a minute, is about 80 in German, so 240 words fill three
minutes and leave two for the beat.

The caption counts are rough. YouTube hides a spoken time label in each transcript row, and counting
those had doubled the figure for "Pong" before they were removed.

## Language

Suno can sing German. How well is unsettled, because Suno publishes no language list that this
research could find, and no source tested the current v6 models.

- One German site calls the pronunciation occasionally clumsy, and suggests 5 to 10 generations per
  song (**asserted**; the site says it did no hands-on test).
- Another names umlauts and hard consonants as weak spots (**reported**, before v6).
- A German creator claims accent-free singing, dialects included (**reported**). The same creator's
  [short video](https://www.youtube.com/shorts/MBx5qE5tp0w) on the question lets Josh judge by ear.

**Decided: German.** Josh's reason is that English makes little sense for a song about German verbs,
and subtitles keep it open to English speakers. German also avoids switching languages inside a line,
where "sang" was the obvious trap because both languages spell it the same. And the subtitles make the
song's point for it: the viewer reads "sing, sang, sung" while hearing "singen, sang, gesungen".

**What that costs.** Every word is exposed to mispronunciation, not only a few. English speakers read
the jokes rather than hearing them. By a rough count of the article's two versions, German words
average 2.1 syllables against 1.7 in English, so the same time holds a fifth fewer of them.

**Checking the German without a native speaker.** Astra can judge the written lyric: grammar, idiom,
stress, and whether each line matches the article. Its brief should ask for a Duden reference with each
objection, because such passes lean toward finding fault, as
[`history_corrections.md`](history_corrections.md) recorded of one. Astra cannot judge the singing. Two
checks can help Josh's ear there: comparing each doubtful word with a German system voice, and running
a German speech recognizer on the vocal stem to see whether it hears the intended words.

The test lyric shows how well Suno copes. Sounds to listen for: the s of "singen" (a z sound), the a of
"sang", the ch of "machte", ü and ö, and the r. If a word fails, respell it in Suno's lyrics field
only, and keep the real spelling in the subtitles and the app.

## Facts that are easy to get wrong

The article is fact-checked, but a lyric squeezes out hedges, and the catchy version is often one
that [`history_corrections.md`](history_corrections.md) or the article rules out. Tie every line to a
sentence in the article.

| Tempting | What the article supports |
|---|---|
| Supernovae made us | Aging giants, supernovae, and merging neutron stars did |
| The Yamnaya rode in on horses | Riding is disputed; they had ox-drawn carts |
| Ablaut survived unchanged | Sound change and analogy carried it, altering it |
| The -te ending comes from "tun" | That is the leading theory, and it is debated |
| Middle High German gave us the future tense | "Werden" became the regular future only after 1350 |
| Luther created standard German | He gave it reach; grammarians settled it later |

## Suno

**Fields.** The lyrics field takes 5,000 characters and the style field 1,000 (**reported**; Suno
does not publish them). Past about 3,000 characters of lyrics, two sources say Suno rushes or skips.
ESCAPE VELOCITY's field, tags included, is 2,956.

**Lyrics.** Put section tags in square brackets on their own lines, and use them for delivery as well
as structure. Suno sings text in parentheses, as backing voices.

**Style.** Suno removes artists' names, so describe the sound. "Techno" alone would miss Josh's
taste: Eisenfunk is industrial and electronic body music, and The Prodigy is big beat. Turn Variety
off, or Suno rewrites the style text (**measured** by one guide). Anabology uses v6-wild with Max
Mode.

**Cost and rights, checked 2026-12-24.** The Pro plan costs $10 a month and includes v6, v6-wild, and
their 6.1 versions, Add Vocals, 20 downloads a month, stem separation, and commercial rights. The free
plan has none of these. Commercial use requires a download made on a paid plan, and the right survives
cancelling. Suno's help center says that a subscriber may [use downloaded songs in film, television,
and video games](https://help.suno.com/en/articles/9601665), and that [reworkings of one's own
songs](https://help.suno.com/en/articles/9604993) qualify too. It does not name apps, but Konjugieren
contains a game. Make every keeper on the paid plan, because Suno's pages disagree about songs made on
the free one. The [terms](https://suno.com/terms) allow only incidental editing outside Suno and
promise no copyright.

**Pro or Premier.** Pro covers everything this song needs. Premier, at $30, adds [Suno
Studio](https://suno.com/studio-welcome), a multi-track editor in the browser that can also generate
single parts to match a song's key and tempo, tune vocals, and export without download limits. Josh is
willing to pay for it. The reason to upgrade would be a beat that drifts in Add Vocals, since separate
tracks should let the instrumental stay untouched while the vocal is redone.

**Claude can operate Suno.** [Suno MCP](https://help.suno.com/en/articles/14551361) connects Suno to
Claude Code on any plan. Through it Claude can make songs from style prompts, lyrics, and uploads,
split stems, and read a take's tempo, key, and lyric timings. Those timings would show where Suno
rushes a line. It does not let Claude judge a take, so Josh still picks by ear. Josh connects it with
`claude mcp add --transport http suno https://api.suno.com/mcp`, and then signs in through `/mcp`.

**The Munich ruling.** On 2026-07-31 the Landgericht München I ruled for GEMA against Suno (42 O
763/25), over six existing songs that Suno had trained on and closely reproduced. The ruling was not
final as of August. By a law firm's account, the court held Suno responsible rather than its users.
Before a release sold in Germany, check the appeal and Suno's terms again, and make sure the chosen
take does not resemble a known song. Checked again on 2026-12-26: an appeal is pending. See
[`song_credits.md`](song_credits.md) § What the checks found.

## In the app

- **Onboarding is reading.** In a [2023 study](https://pmc.ncbi.nlm.nih.gov/articles/PMC10162369/),
  music with lyrics lowered reading comprehension, and instrumental music had no reliable effect.
  Suno's stem separation can supply the instrumental.
- **The player knows one track.** `SoundPlayer.startMusic()` always plays `beethoven`, from a random
  point, at 0.15 volume. Conjugar's `Music` enum already solves this: its `startsAtRandomPosition` is
  false for the onboarding track, which plays at 0.4 volume and fades out when onboarding closes.
- **Size is not a problem.** Five minutes at 192 kbps is 7.2 MB. `beethoven.mp3` is 21.0 MB at 320
  kbps, and re-encoding it at 192 would save 8.5 MB.
- **Keep the paperwork.** Conjugar gitignores its original audio in `audio-sources/` and commits the
  licenses in `asset_licenses/`.

## Reference songs

| Song | Why Josh cited it | Tempo |
|---|---|---|
| Fable, by anabology | Slopcore he likes | 117.45 BPM, published |
| After the Pop, by Degenerative Pixels | Slopcore he likes, and a model for the video | Not measured |
| FABLE-OUS, by Astra Blue | Slopcore he likes | Not measured |
| [Voguin](https://youtu.be/BKDrtzJktO0?t=54), by Dan Kieft | Very upbeat and danceable | About 132 BPM, measured on a 62-second clip |
| Pong, by Eisenfunk | His favorite techno song | Not found for the original |
| Firestarter, by The Prodigy | Techno elements | About 141 BPM, or 71 in half time |
| Invaders Must Die, by The Prodigy | Techno elements | Not found |

Fable and Voguin are in `~/Desktop/Slopcore`. Voguin is K-pop in style but sung in English, so it says
nothing about how Suno mixes languages.

## The video

The video is outside Konjugieren's scope, and Seedance, which made Fable's and Voguin's visuals, is
outside Josh's budget. Two precedents used no video model. "After the Pop" was drawn entirely in code
by GPT-6.3 Astra, according to its description. WHITE LIE was computed in Blender by Claude Opus 5.6,
though it rented about $127 of graphics-card time.

## Sources

- Anabology's [songwriting guide](https://claudia.gallery/wiki/song/) and
  [toolkit](https://claudia.gallery/wiki/toolkit/), which describes how to build his scorer. The
  scorer relies on an English pronouncing dictionary, so it cannot score a German lyric. Scansion has
  to be checked by hand and by ear.
- His records of [Fable](https://claudia.gallery/record/fable/prompts-suno/),
  [WHITEPILL](https://claudia.gallery/record/whitepill/prompts-suno.md),
  [BLISS](https://claudia.gallery/record/bliss/prompts-suno.md), and
  [ESCAPE VELOCITY](https://claudia.gallery/record/escape-velocity/prompts-suno.md)
- Dan Kieft's [prompts for Voguin](https://dankieft.com/aimusicvideo), including the lyric and both
  Suno styles. He does not explain how he wrote the lyric.
- Suno's [terms](https://suno.com/terms), [pricing](https://suno.com/pricing), and
  [help center](https://help.suno.com/en/)
- HookGenius on [v6](https://hookgenius.app/learn/suno-v6-guide/) and
  [character limits](https://hookgenius.app/learn/suno-character-limits/). It sells a Suno guide.
- On German: [KI-Syndikat](https://www.ki-syndikat.de/tools/suno/) and
  [ki-musik-erstellen.de](https://ki-musik-erstellen.de/2026/04/22/suno-ai/)
- On the ruling: [GEMA](https://www.gema.de/de/w/suno-entscheidung-2026), the claimant, and
  [a law firm's note](https://dieurheberrechtler.de/lg-muenchen-gema-suno-ki-musik-urteil/)
