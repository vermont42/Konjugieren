# Suno Playbook

How to make a song with Suno from Claude Code, learned while making two songs: "Langer Atem", for
Konjugieren, on 2026-12-24, and "Blauer Montag", for fun, the next day. "Blauer Montag" is a seven-minute
song in the style of New Order's "Blue Monday", with the words of "Langer Atem". The advice applies to any
song, the sibling apps' included. "Langer Atem" is documented in [`song_lyrics.md`](song_lyrics.md), and the
research behind it in [`song_research.md`](song_research.md).

Everything here was seen on a Pro plan with models v6-wild, v6.1, and v6.1-wild, unless it says otherwise.
Two songs are a small sample, so treat the musical advice as a starting point. Suno changes its interface
often.

## The short version

1. Write the style prompt. Make instrumental beats with Suno MCP, and let Josh pick one by ear.
2. Write a short test lyric, and put it on the beat with **Edit vocals** in the web interface.
3. When the voice and the pronunciation hold up, write the full lyric and make several takes.
4. Josh picks the take. If the song should run longer, extend that take.
5. Download it and split the stems while the paid plan is active.

## Which tool does what

| Job | Use |
|---|---|
| Make an instrumental | MCP: `audio-create` with `instrumental: true` |
| Continue a beat or a finished song | MCP: `audio-extensions-create`, then `audio-full-song` to join the parts |
| Make a short loop or sound effect | MCP: `sounds-create` |
| Add a voice to an instrumental | Web interface: Edit vocals. MCP offered no equivalent |
| Wait for a take | MCP: `audio-wait` with `until: complete` |
| Ask what a take sounds like | MCP: `audio-listen`, then `audio-listen-wait` |
| Get exact drum times, or see when an instrument rests | MCP: `audio-listen`, asking for the raw transcription |
| Measure tempo, key, beats, and sections | MCP: `audio-analysis` |
| Learn which instruments a take has | MCP: the `labels` in `audio-analysis` |
| See when each word is sung | MCP: `audio-lyrics-alignment` |
| Rename a song | MCP: `audio-edit`. It never changes the audio |
| Stop other people from remixing | MCP: `audio-settings` with `can_remix: false` |
| Split off the vocals | MCP: `audio-stems-create` with mode `two` |
| Download | MCP: `audio-download`, then `curl` the URL |
| Check credits | MCP: `account-usage` |

Songs made on the website are visible to MCP by their IDs, and the other way around, so the two mix
freely.

## Connecting

```bash
claude mcp add --transport http suno https://api.suno.com/mcp
```

Then run `/mcp`, choose suno, and sign in. If the command fails with "unknown option '--transport'", a
shell alias is probably passing `--allowedTools` with a space, which swallows the words after it. Write
the alias with `--allowedTools=...`.

The connection is saved per project, so another repo needs its own.

## Costs

| Action | Song credits |
|---|---|
| One Create, which always makes two takes | 10 |
| The same with Max Mode | 20 |
| One extension with Max Mode, which also makes two | 20 |
| Two short sounds, from one call | 2 |
| Two-stem split, which makes two versions of each stem | 10 |
| Twelve-stem split | 50, by the price list |
| Joining an extension, renaming, listening questions, analysis, and word timings | 0 |

"Langer Atem" took 130 of the 2,500 credits that Pro gives each month: eight instrumentals, ten sung
takes, and one split. "Blauer Montag" took 410, nearly all in Max Mode: 370 to get the beat right, 20 for
two sung takes, and 20 for a longer ending.

- **Downloads are counted separately.** One download credit unlocks a song and all its stems. Pro is listed
  at 20 a month, but the account showed 26 left after one song had been downloaded.
- **Rename a song before downloading it.** The MP3's title tag is the title that the song has in Suno.
- **Commercial rights come from downloading on a paid plan.** Download before cancelling.
- **The pricing page preselects annual billing.** The monthly switch is above the plan cards, not in the
  checkout.

## Suno MCP

- **`audio-create` settings that worked:** `variety: 0`, so that Suno does not rewrite the style prompt;
  `weirdness` and `style_influence` at 0.5; and an explicit `model`. `variety` runs from 0 to 4, while the
  other sliders run from 0 to 1.
- **`duration` stops at 360 seconds.** Instrumentals on v6-wild and v6.1-wild came back within a second of
  it, and four on v6.1 ran from 5:32 to 5:54. Turning off `duration_strict` did not let a take run over. See
  [Past six minutes](#past-six-minutes).
- **Give an instrumental a map.** `audio-create` accepts `lyrics` along with `instrumental: true`, so list
  the sections there in square brackets, with bar counts. With no `duration`, a seven-minute map gave takes
  of 5:12 and 5:04, where a style prompt alone had given one to four minutes. An instrumental extension
  drops the `lyrics`, so describe its arrangement in `style`.
- **Give every creation its own `idempotency_key`.** Reuse a key only to retry a call that never answered.
- **Max Mode needs Josh to ask for it by name,** by the tool's own instructions. It works for instrumentals,
  extensions, and sung takes alike.
- **Too many calls at once can answer `rate_limited`.** Retry ten seconds later, with the same key.
- **`audio-download` answers `requires_credit` first.** Get approval, then call it again with
  `confirm: true`. Its URLs expire after about an hour.
- **Files arrive as 48 kHz MP3s at about 194 kbps, with the cover image embedded.** Strip the image before
  putting one in an app.
- **A WAV costs nothing extra once the song is unlocked.** Pass `format: "wav"`. It is 16-bit and 48 kHz, and it
  lines up with the MP3 to the sample, so timings made on one hold for the other. Use it for anything that will be
  compressed again, such as a video. Its name ends in `_paid_wm`, which probably means that it is watermarked. On
  2026-12-26 the server sent only about 120 KB a second, and fetching the 67 MB in twelve ranges at once was faster.
- **An upload has to pass a copyright check.** Suno refused a demo that Claude had composed and synthesized,
  because it "matches an existing recording". The likely cause was an opening drum pattern that imitated a
  famous record. Treat a refusal as final, and do not rework the file to slip it past.

**Some answers are very long.** `audio-analysis` lists every beat, and `audio-lyrics-alignment` lists
every syllable. `audio-wait` repeats the whole lyric and style prompt for each song, and the first song
twice. To save context, ask `audio-listen` a pointed question instead, and analyze only the take that
matters. `library-list` gives the length and settings of the newest songs without their lyrics. When the
full analysis is needed, a subagent on a small model can read it and report only the tempo, the key, the
labels, and the beats around one moment. A song that is still rendering answers `not_ready`.

### How far to trust the listening tool

It is free, quick, and good at structure: section times, missing lines, whether the drums drop out, and
how a song ends. Ask for those by name, and ask it to be brief. If it answers with a fragment, or says that
it could not answer, ask something shorter.

It is poor at judging. It called homophones pronunciation errors ("viel" for "fiel"). It reported
distortion on the best take, in the most important verse, and Josh heard none. Use it to choose what Josh
should listen to first, never to rule a take out.

**It is worst at naming instruments.** It was "highly confident" that one bass was a bass guitar. Asked in
other words, it was "about 85% sure" that the same bass was a synthesizer. It also reported kick-drum rolls
every eight seconds in a take that had none in the half minute that was then transcribed.

Two other sources do not depend on how a question is worded:

- **The raw transcription.** Ask for "the raw drum transcription between 80 and 96 seconds as JSON only, with
  nothing left out or smoothed". Two songs that share an opening came back within two milliseconds of each
  other. Sixteen seconds of drums is already a long answer, and a whole song fails, so ask for a short window
  or for one instrument. Asking for the `active_spans` of each pitched track does work for a whole song, and
  shows where the guitar rests and where everything stops.
- **The `labels` in `audio-analysis`.** A tagging model scores what it hears. To tell a bass guitar from a
  synthesizer, weigh `instrument:guitar` and `instrument:plucked_string_family` against
  `instrument:synthesizer` and `genre:electronic`. The scores still move with the length of a clip. One sung
  take had no synthesizer score until a 70-second ending was added, and then it had 0.89.

## Past six minutes

Suno's help page says that one generation can run to eight minutes, but the `duration` setting and the
form's Duration control both stop at six. Two ways past that worked.

**Extend and join.** This reaches a chosen length, for a beat or for a finished song:

1. Choose where to cut: a beat that starts a phrase, before the music begins to thin out. `audio-analysis`
   gives every beat with its position in the bar.
2. Call `audio-extensions-create` with `continue_at` at that beat, and `duration` for what is left. Use the
   original's model and style prompt, and add that this is the last part of a seven-minute song. An
   `audio_influence` of 0.85 to 0.9 kept the sound.
3. Join with `audio-full-song`. Then check in `audio-analysis` that the beats run evenly through the join.

One extension stops at about four minutes: two that asked for six came back at 4:01. Shorter instrumental
extensions landed within a second and a half of the length asked for. Two sung ones that asked for 80
seconds came back at 70 and 78.

To lengthen a sung take without touching the performance, cut just before its last line. Then give the
extension a solo, followed by that line.

**Leave Duration on Auto in the web form.** On a seven-minute beat, Edit vocals then gave takes of 6:10 and
6:18. Most of the missing time came out of the solo, which shrank from 32 bars to about 8. A long solo is
better asked for in an extension of its own.

## Getting a real instrument

Josh wanted an electric bass guitar and no keyboard bass. Suno kept answering with a synthesizer, whatever
the prompt said. Three things made a difference:

- **The company that an instrument keeps.** The prompts that failed also asked for a choir pad, a string
  machine, and a sequencer tune. One take from such a prompt came through all the same.
- **Starting small.** Two two-minute takes of nothing but bass guitar and drum machine scored as disco and
  rock, with no synthesizer. Extending one of them by four minutes kept that in two takes of four, even with
  a choir and strings added in one. The same prompt for six minutes at once drifted back toward electronic.
- **Keeping unwanted sounds out of the style prompt.** One guide says that naming them there can bring them
  in, so they went in the exclude list only: synthesizer, synth bass, pads, keyboards, strings, choir,
  sequencer, and the electronic genres. This was followed, not tested.

This is the style prompt that worked, and its shape should suit any single instrument:

```
Post-punk duet for electric bass guitar and vintage drum machine, and nothing else. D minor, 130 BPM, instrumental, Manchester 1983, recorded dry and close. A live bassist plays an electric bass guitar with a hard pick: bright roundwound steel strings, clanky pick attack, slides, fret buzz, string squeaks, uneven human dynamics, a tube amp just breaking up, a wide chorus pedal. The bass guitar carries both the groove and the tune: first a driving, low, picked riff, then a lonesome, twangy melody high on the neck with the open D string droning underneath, like a spaghetti western. The drum machine starts alone with a hard, dry, four-on-the-floor kick, the bass guitar joins, then sharp claps and ticking hi-hats. Raw, stark, melancholy, hypnotic, danceable. The bass guitar is loud and right up front.
```

**An exact drum pattern may be out of reach.** The kick drum of "Blue Monday" stutters in sixteenths. Twelve
takes were asked for that in words, and none seemed to have it. `sounds-create` produced it in one loop of
ten, but songs extended from that loop went back to a plain kick.

## The web interface

Drive it with Claude in Chrome, on Josh's own signed-in session, at `https://suno.com/create`.

### The order that works

1. **Load the beat.** Find the song in the list, and click its **Remix** button. It loads in Cover mode.
2. **Change the mode.** Open the menu in the Audio card, and choose **Edit vocals**, which older help
   pages call Add Vocals.
3. **Clear the lyrics box,** which may hold the beat's own directions. Click in it, then press Cmd+A and
   Backspace.
4. **Type the lyrics.** Use real typing, not a paste.
5. **Fill in Styles and the title** with `form_input`.
6. **Open More options,** which starts closed. Fill in Exclude styles, and set Vocal Gender.
7. **Set Audio Influence.** It starts at 25%. Triple-click the percentage, type `80`, and press Tab.
8. **Set Max Mode, then Duration.** For a beat longer than six minutes, leave Duration on Auto. Otherwise
   click Custom, triple-click the time, type `6:00`, and press Tab. Six minutes is the limit there.
9. **Check every field, then click Create once.** The button spins for about ten seconds before the new
   songs appear. Read their IDs from the page.

### What goes wrong

- **The form empties on every page load.** Do the whole thing in one visit, and look up element
  references again each time.
- **"Edit lyrics" is a different mode.** The orange button then says Edit lyrics instead of Create, and
  Audio Influence disappears. If a control is missing, check the mode first.
- **The mode menu did not open on one click out of four.** Confirm that it is open before clicking inside
  it.
- **Every song in the list has its own "More options" button.** It opens a menu that includes Publish and
  Move to trash. A script that searches for those words has to stay inside the form.
- **Coordinates read with JavaScript do not match the screenshot's.** Click by the screenshot, or by element
  reference.
- **The lyrics box is not a normal text field.** A scripted paste did nothing. Typing up to 3,400 characters
  worked every time, umlauts and line breaks included.
- **Both takes get the same title,** so tell them apart by length, or rename them with `audio-edit`.

### Three scripts worth reusing

Load a beat by its song ID:

```js
const a = document.querySelector('a[href="/song/SONG_ID"]');
a.scrollIntoView({block: 'center'});
await new Promise(r => setTimeout(r, 800));
let n = a, btn = null;
while (n && !btn) {
  n = n.parentElement;
  const c = [...n.querySelectorAll('button')]
    .filter(b => /^remix$/i.test(b.getAttribute('aria-label') || b.innerText.trim()));
  if (c.length === 1) btn = c[0]; else if (c.length > 1) break;
}
btn.click();
```

Read the form back before spending credits:

```js
const g = a => [...document.querySelectorAll(`input[aria-label="${a}"]`)].map(e => e.value).join('/');
const lines = [...document.querySelector('[aria-label="Lyrics editor"]').children]
  .map(c => c.innerText.replace(/\n/g, ''));
({
  mode: [...document.querySelectorAll('button')].map(b => b.getAttribute('aria-label') || '')
    .find(x => /condition type/.test(x)),          // should end in "Edit vocals"
  duration: g('Duration'),                         // "360/6:00", or empty on Auto
  audioInfluence: g('Audio Influence'),            // "80/80"
  title: document.querySelector('input[placeholder="Song Title (Optional)"]').value,
  exclude: document.querySelector('input[placeholder="Exclude styles"]').value.length,
  style: document.querySelector('textarea[aria-label="Styles"]').value.length,
  lyricLines: lines.length,
  lyricCharacters: lines.join('\n').length,
})
```

It does not cover Max Mode, Vocal Gender, or the loaded beat, so take a screenshot for those. After
Create, the new songs are the first `a[href^="/song/"]` links on the page.

Prove that the lyrics arrived exactly as written, by comparing them with the SHA-256 of the file that they
came from, saved without a final newline:

```js
const text = [...document.querySelector('[aria-label="Lyrics editor"]').children]
  .map(c => c.innerText.replace(/\n/g, '')).join('\n').replace(/\u00a0/g, ' ');
const digest = await crypto.subtle.digest('SHA-256', new TextEncoder().encode(text));
const hash = [...new Uint8Array(digest)].map(b => b.toString(16).padStart(2, '0')).join('');
({lyricsMatch: hash === 'SHA256_OF_THE_FILE'})     // compare here: the browser tool hides a returned hash
```

## Making the song itself

- **Choose the beat first, and make it as long as the song.** On a 3:53 beat, full takes came out at 3:51
  to 4:10 whether the form asked for 4:40 or 6:00. A six-minute beat gave 5:40 and 5:46, and a seven-minute
  beat gave 6:10 and 6:18.
- **For beats, v6.1-wild kept tempo and key better than v6.1.** Over 14 takes it stayed within 2% of the
  tempo asked for, and always in the right key. Over 8 takes, v6.1 ran 2 to 5% fast and missed the key three
  times. The prompts differed, so this is a hint and not a test. Every sung take used v6.1.
- **Edit vocals makes the backing again.** It follows the beat closely at 80% Audio Influence, but it is
  not a voice laid over the original file. For a matching instrumental, split the finished take.
- **Pair the genre with one odd ingredient,** and describe it concretely. Leave out artists' names.
- **For an instrumental, do not mention a voice at all.** Ask for "empty space in the middle of the mix". A
  prompt with a "choir pad" in it brought wordless voices.
- **Bracketed tags steer a section well.** They produced the drumless breakdown and the solo. Say who
  sings, how, and what the instruments do.
- **Count bars, and plan the song against the clock.** At 130 BPM two bars last 3.7 seconds. In the chosen
  take of "Blauer Montag", the first hook arrived on the planned second and verse 2 one second early,
  although verse 1 was eleven seconds late. The beat's `active_spans` show where its own breaks fall, so a
  verse can be planned to end at one.
- **Suno adds ideas of its own, and some are good.** Josh loved a clap break that nobody had asked for. To
  keep such a thing when the backing is made again, describe it in the directions. The break came back in
  the sung take, clap for clap.
- **Name the language in the style prompt,** and keep the prompt itself in English. Suno's German
  satisfied Josh from the first take, with no respelling. It can read a foreign name by German rules,
  though. Some takes sing "Ohio" with an "ee", where Duden has the English vowel.
- **Suno trims repeated hooks.** Several takes sang four lines where eight were written.
- **Late trouble is the main risk.** One 4:10 take distorted at its end. Listen from 3:30 on before
  anything else.
- **Compare two splits.** The two instrumentals differed noticeably in how much voice was left behind.
- **Get the lyric reviewed cold.** Astra, run through Codex with only the lyric and its sources, caught
  errors that the author had missed. The brief is [`plans/song_review.md`](../plans/song_review.md).

## Not tried

- `audio-covers-create`, which takes lyrics and an audio influence. It might replace the web interface for
  adding a voice.
- Editing part of a finished song by passing it to `audio-create` in `reference_audio_ids`. Suno says that
  this can change a line or add a section and keep the rest. It would be the way to fix one word, such as
  "Ohio" respelled as "Ohaio".
- `midi-upload-create`, which lets a song play from a score. It takes a description and no style prompt, so
  Max Mode is not available, and the score has to pass a copyright check.
- Edit instruments, in the web form's mode menu, which says that it adds or replaces instruments.
- Suno Studio, which needs the Premier plan.
- The twelve-stem split.
