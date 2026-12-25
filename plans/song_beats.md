# Song Beats

Three Suno style prompts for instrumental beats, written 2026-12-24. They are step 1 of the process in
[`docs/song_research.md`](../docs/song_research.md): Josh picks a beat by ear, and only then does
Claude write a test lyric to fit its tempo.

**What "beat" means here.** A beat in this file is a whole instrumental track, the song without its
lyrics, probably about three minutes long. In a tempo or a time signature, a beat is one pulse: one
kick-drum hit, just under half a second at 128 BPM. Four of those make a bar.

Each prompt starts from something Josh likes and pairs it with one odd, concrete ingredient. A pairing
that no existing record has is the best-attested defense against a take that sounds like stock music.

| Beat | Starts from | Odd ingredient | Tempo | Syllables per verse line |
|---|---|---|---|---|
| A, Arcade | "Pong" | Blips that bounce between the speakers | 132 BPM | 9 to 12 |
| B, Drehleier | "Firestarter" | A hurdy-gurdy in place of the guitar | 140 BPM | 9 to 12 |
| C, Festzelt | Voguin | Tuba and accordion, cut up like samples | 128 BPM | 9 to 13 |

All three share a three-note motif on a synth that passes through the vowels ee, ah, and oo, then
rests. That is the rhythm and the vowel path of "singen, sang, gesungen", so the winning beat already
contains the hook.

## Settings

Use the Advanced form, and open More Options.

| Control | Value | Why |
|---|---|---|
| Model | v6-wild for all three | It is the one the research covers. Suno also lists v6.1-wild, so try the winning prompt there too |
| Instrumental | On | No lyrics yet |
| Variety | Off | Otherwise Suno rewrites the style prompt |
| Max Mode | Off for round 1 | Anabology's setting, but it costs several times the credits. Consider it for the winning beat |
| Weirdness, Style Influence | 50% each | The defaults, until there is a reason to change them |
| Duration | Auto | The full length comes later, with the lyric |
| My Taste | Off | It would pull the three beats toward each other |

Keep the songs private, and leave remixing by other people off. Suno's terms make such a remix joint
property that can never be used commercially.

## Beat A: Arcade

```
Playful industrial techno built like an old arcade cabinet, 132 BPM, E minor, 4/4, instrumental. A hard, dry kick on every beat and a driving sixteenth-note analog bass in the electronic body music tradition. Two square-wave blips bounce from the left speaker to the right and back, like a ball between paddles, and become the main riff. A synth lead with a vowel filter answers with a three-note motif, one vowel to a note, ee, ah, oo, then a rest. Metal-pipe hits on the backbeat, crisp off-beat hats, handclaps in the drops. Verses strip down to kick, bass and blips, with plenty of empty space in the middle of the mix. One breakdown falls to the blips alone, then a full bar of silence, then the kick returns. Mischievous, bouncy, precise, very danceable, clean modern mix.
```

## Beat B: Drehleier

```
Big beat techno with a medieval engine, 140 BPM, D Dorian, 4/4, instrumental. A hurdy-gurdy plays the main riff through a blown-out guitar amp, buzzing and snarling over its own drone. Chopped, distorted breakbeats roll on top of a solid kick on every beat. A rubbery synth bass drops out and slams back in. A synth lead with a vowel filter answers with a three-note motif, one vowel to a note, ee, ah, oo, then a rest. Siren swells on the builds, tambourine and stamping feet in the drops. Verses strip down to drums, bass and drone, with plenty of empty space in the middle of the mix. One breakdown leaves the hurdy-gurdy alone in a stone hall before the breakbeats return. Rowdy, grinning, high-energy, very danceable, loud modern mix with punch.
```

## Beat C: Festzelt

```
Tech house from an imaginary Bavarian beer tent, 128 BPM, F major, 4/4, instrumental. A fat, round kick on every beat and a tuba playing a syncopated two-bar bassline, sampled and tightened like a synth bass. Chopped accordion stabs land on the off-beats, where the open hi-hat would sit. Shuffled shakers, finger snaps, handclaps and a cowbell carry the swing. A synth lead with a vowel filter answers with a three-note motif, one vowel to a note, ee, ah, oo, then a rest. Verses strip down to kick, tuba and snaps, with plenty of empty space in the middle of the mix. One breakdown filters the accordion down to a murmur, then a full bar of silence, then everything returns. Sunny, cheeky, loose-hipped, very danceable, deep club low end, clean modern mix.
```

This is a wink at the polka that Josh passed over for techno. Minster, Ohio, where his grandfather was
born, has held an Oktoberfest every fall since 1975.

## Exclude styles, the same for all three

```
vocals, singing, vocal chops, spoken word, rap, choir, stock music, corporate, epic cinematic, orchestral strings, big room EDM, supersaw, dubstep, trap hi-hats, lo-fi, ambient, polka, schlager, folk, yodeling
```

"Polka" and "folk" are there to keep beats B and C in a club.

## Running them

If Josh has connected Suno to Claude Code (see [`docs/song_research.md`](../docs/song_research.md)),
Claude can do steps 1 and 3, and Josh only listens.

1. Press Create once per prompt. Each Create makes two takes, so this is six takes.
2. Listen to every take to the end.
3. Run the best prompt once more, for two more takes of it.
4. Download only the finalists, since Pro allows 20 downloads a month, and put them in
   `~/Desktop/Slopcore`.

## Round 1, 2026-12-24

Claude made two takes of each beat through Suno MCP, for 30 credits in all. They are private in Josh's
Suno library, with remixing off. Both takes of a beat share a title, so go by length.

| Beat | Take 1 | Take 2 |
|---|---|---|
| A, Arcade | 2:54 | 2:12 |
| B, Drehleier | 3:53 | 3:42 |
| C, Festzelt | 1:15 | 2:01 |

**Josh first chose B, take 1.** It measures a steady 140 BPM in D minor, with no voice. Suno's listening tool
hears the three-note vowel motif at both drops (0:41 and 2:03), but no definite hurdy-gurdy, only a
buzzing synth drone. The lyric written to it is in [`docs/song_lyrics.md`](../docs/song_lyrics.md).

## Beat D: Langer Atem, the winner

Josh asked for a six-minute beat along Drehleier's lines. Two takes came back, and the second, 5:59.8,
carries the finished song. "Einen langen Atem haben" means to have staying power. Settings: v6-wild,
instrumental, duration 360 seconds, Variety off, Weirdness and Style Influence at 50%, Max Mode off, and
the exclude list above.

```
Big beat techno with a medieval engine, 140 BPM, D minor, 4/4, instrumental, a full six-minute arrangement. A hurdy-gurdy plays the main riff through a blown-out guitar amp, buzzing and snarling over its own drone. Chopped breakbeats roll on top of a solid kick on every beat. A rubbery synth bass drops out and slams back in. A synth lead with a vowel filter answers with a three-note motif, one vowel to a note, ee, ah, oo, then a rest. Siren swells on the builds, tambourine and stamping feet in the drops. Verses strip down to drums, bass and drone, with plenty of empty space in the middle of the mix. After the third drop, one long, unhinged, virtuoso hurdy-gurdy solo, wilder every eight bars, cuts off dead into a quiet breakdown of drone alone, no drums. Then a rising build, a last verse, the biggest drop, and a clear final ending. Rowdy, grinning, high-energy, very danceable, clean, punchy modern mix.
```

## What to listen for

- **Does it make you move within ten seconds?** This outranks everything below.
- **Does the hook fit?** Say "singen, sang, gesungen" over it, with a stress on every second beat.
- **Is there room for a voice** in the verses?
- **Does it hold together to the end?** The Fable take that was thrown out came apart in its second
  half.
- **Have you heard it before?** If it could be the bed of a commercial, reject it.

## What Claude needs back

The letter and the take, and what you would change. Mixing is fine: "A's groove with C's accordion" is
a usable answer. Claude then measures the take's real tempo, because Suno does not always keep the one
requested, and writes the test lyric to it. Josh then adds that lyric to the beat with Suno's Add
Vocals, which the Pro plan includes.
