# Suno Playbook

How to make a song with Suno from Claude Code, learned on 2026-12-24 while making "Langer Atem" for
Konjugieren. It applies to any song, the sibling apps' included. The song itself is documented in
[`song_lyrics.md`](song_lyrics.md), and the research behind it in [`song_research.md`](song_research.md).

Everything here was seen on a Pro plan with models v6-wild and v6.1, unless it says otherwise. One song
is a small sample, so treat the musical advice as a starting point. Suno changes its interface often.

## The short version

1. Write the style prompt. Make instrumental beats with Suno MCP, and let Josh pick one by ear.
2. Write a short test lyric, and put it on the beat with **Edit vocals** in the web interface.
3. When the voice and the pronunciation hold up, write the full lyric and make several takes.
4. Josh picks the take. Download it and split the stems while the paid plan is active.

## Which tool does what

| Job | Use |
|---|---|
| Make an instrumental | MCP: `audio-create` with `instrumental: true` |
| Add a voice to an instrumental | Web interface: Edit vocals. MCP offered no equivalent |
| Wait for a take | MCP: `audio-wait` with `until: complete` |
| Ask what a take sounds like | MCP: `audio-listen`, then `audio-listen-wait` |
| Measure tempo, key, and sections | MCP: `audio-analysis` |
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
| Two-stem split, which makes two versions of each stem | 10 |
| Twelve-stem split | 50, by the price list |
| Listening questions, analysis, and word timings | 0 |

"Langer Atem" took 130 of the 2,500 credits that Pro gives each month: eight instrumentals, ten sung
takes, and one split.

- **Downloads are counted separately.** One download credit unlocks a song and all its stems. Pro gives
  20 a month.
- **Commercial rights come from downloading on a paid plan.** Download before cancelling.
- **The pricing page preselects annual billing.** The monthly switch is above the plan cards, not in the
  checkout.

## Suno MCP

- **`audio-create` settings that worked:** `variety: 0`, so that Suno does not rewrite the style prompt;
  `weirdness` and `style_influence` at 0.5; and an explicit `model`. `variety` runs from 0 to 4, while the
  other sliders run from 0 to 1.
- **`duration` works for instrumentals.** Asked for 360 seconds, its maximum, Suno returned 6:00.4 and
  5:59.8.
- **Give every creation its own `idempotency_key`.** Reuse a key only to retry a call that never answered.
- **Max Mode needs Josh to ask for it by name,** by the tool's own instructions.
- **`audio-download` answers `requires_credit` first.** Get approval, then call it again with
  `confirm: true`. Its URLs expire after about an hour.
- **Files arrive as 48 kHz MP3s at about 194 kbps, with the cover image embedded.** Strip the image before
  putting one in an app.

**Some answers are very long.** `audio-analysis` lists every beat, and `audio-lyrics-alignment` lists
every syllable. `audio-wait` repeats the whole lyric and style prompt for each song, and the first song
twice. To save context, ask `audio-listen` a pointed question instead, and analyze only the take that
matters. A song that is still rendering answers `not_ready`.

### How far to trust the listening tool

It is free, quick, and good at structure: section times, missing lines, whether the drums drop out, and
how a song ends. Ask for those by name, and ask it to be brief.

It is poor at judging. It called homophones pronunciation errors ("viel" for "fiel"). It reported
distortion on the best take, in the most important verse, and Josh heard none. Use it to choose what Josh
should listen to first, never to rule a take out.

## The web interface

Drive it with Claude in Chrome, on Josh's own signed-in session, at `https://suno.com/create`.

### The order that works

1. **Load the beat.** Find the song in the list, and click its **Remix** button. It loads in Cover mode.
2. **Change the mode.** Open the menu in the Audio card, and choose **Edit vocals**, which older help
   pages call Add Vocals.
3. **Type the lyrics.** Use real typing, not a paste.
4. **Fill in Styles and the title** with `form_input`.
5. **Open More options,** which starts closed. Fill in Exclude styles, and set Vocal Gender.
6. **Set Audio Influence.** It starts at 25%. Triple-click the percentage, type `80`, and press Tab.
7. **Set Max Mode, then Duration.** Click Custom, triple-click the time, type `6:00`, and press Tab. Six
   minutes is the limit.
8. **Check every field, then click Create once.** Read the new song IDs from the page.

### What goes wrong

- **The form empties on every page load.** Do the whole thing in one visit, and look up element
  references again each time.
- **"Edit lyrics" is a different mode.** The orange button then says Edit lyrics instead of Create, and
  Audio Influence disappears. If a control is missing, check the mode first.
- **The mode menu did not open on one click out of four.** Confirm that it is open before clicking inside
  it.
- **The lyrics box is not a normal text field.** A scripted paste did nothing. Typing 3,000 characters
  worked every time, umlauts and line breaks included.
- **Both takes get the same title,** so tell them apart by length, or rename them with `audio-edit`.

### Two scripts worth reusing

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
  duration: g('Duration'),                         // "360/6:00"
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

## Making the song itself

- **Choose the beat first, and make it as long as the song.** On a 3:53 beat, full takes came out at 3:51
  to 4:10 whether the form asked for 4:40 or 6:00. A six-minute beat gave 5:40 and 5:46.
- **Edit vocals makes the backing again.** It follows the beat closely at 80% Audio Influence, but it is
  not a voice laid over the original file. For a matching instrumental, split the finished take.
- **Pair the genre with one odd ingredient,** and describe it concretely. Leave out artists' names.
- **For an instrumental, do not mention a voice at all.** Ask for "empty space in the middle of the mix".
- **Bracketed tags steer a section well.** They produced the drumless breakdown and the solo. Say who
  sings, how, and what the instruments do.
- **Name the language in the style prompt,** and keep the prompt itself in English. Suno's German
  satisfied Josh from the first take, with no respelling.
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
  this can change a line or add a section and keep the rest.
- Suno Studio, which needs the Premier plan.
- WAV downloads, and the twelve-stem split.
- Max Mode for an instrumental.
