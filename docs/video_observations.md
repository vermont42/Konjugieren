# Video Observations

What two music videos teach about making one for "Langer Atem", as [`prompts/video.md`](../prompts/video.md)
asks. Studied on 2026-12-25 by stepping through frames in Chrome. The song is documented in
[`song_lyrics.md`](song_lyrics.md), and its word and beat times are in [`song_timing.json`](song_timing.json).

| | "After the Pop" | "Voguin'" |
|---|---|---|
| Maker | Degenerative Pixels | Dan Kieft |
| Link | [YouTube](https://www.youtube.com/watch?v=AUvAf_BZUgM), 5:00 | [YouTube](https://www.youtube.com/watch?v=BKDrtzJktO0&t=55s), 0:55 to 1:59 |
| Made with | GPT-6.3 Astra in Codex, all in code | Seedance 2.5, a video generator |
| Cuts found | None | 60 in about 63 seconds |
| Take from it | The look, and how one image becomes the next | Where to put the camera |

They are opposites. One never cuts, and the other cuts about once a second.

## "After the Pop"

### It is one unbroken shot

A scan of the whole video flagged 17 sudden changes. Stepping through each one, a drawing at a time, found
no cut. Every scene turns into the next, in one of six ways:

| Joint | Example |
|---|---|
| **Fly through an opening** | 1:35: into a second pupil in an eye, which holds a theater |
| **Pull back to find the container** | 3:41: a city at sunset is under a glass dome, on a dinner plate |
| **Rhyme a shape** | 1:02 to 1:09: the grooves of a record bend into a fingerprint |
| **Follow the spark** | 0:24: a spark runs along a wire from a clock to a row of street lamps, which go out as it passes |
| **Let an object become another** | 4:21 to 4:30: a skyline becomes the teeth of a key, which turns in a lock |
| **Go inside a small thing** | 1:16 to 1:23: a window, a face, a tear, and a whole city inside the tear |

The last one takes about seven seconds and is the best thing in the video.

### A few objects carry the story

- **A spark** is on screen in most of the frames sampled. It tells the eye where to look, so the camera can
  move fast without losing anyone.
- **A window with four panes** returns as a clock face, a pupil, and the last
  light on the end card.
- **Others return too:** a fingerprint, a black hand, a jagged red line, a clock tower, and a yellow bird.

### It moves like hand-drawn animation

- **24 frames a second, 12 drawings a second.** Each drawing is held for two frames, which animators call
  working "on twos". All eight stretches tested do this, and the camera holds too. That makes about 3,600
  drawings for the video.
- **Hits last two or three drawings.** At 2:08 a feather flares into a monster and is a feather again a third
  of a second later.
- **Old animators' tricks are there.** The bird blinks to cover the turn of its head (2:02).
- **It rests.** At 1:50 a bird sits on a perch in the dark, and almost nothing moves. At 2:45 the picture
  changes more than 20 times as much from one drawing to the next.

### The look has a short recipe

1. A nearly black navy ground. Most of the video is dark, and brightness is saved for what matters.
2. Four color families: teal, orange to gold, crimson, and plum. Cool is the world, and warm is the subject.
3. Flat shapes with hard-edged shadows, like cut paper.
4. Tapered brush strokes along the edges, often doubled and slightly off the shape they outline.
5. Grain inside the shapes, so that nothing looks like clean vector art.
6. Soft glow on the light sources only.

Each step is ordinary drawing code. The skill is in the drawing of the objects and in the joints.

### What it avoids

- **People.** There is one face in profile, a mask, eyes, and hands. Nobody walks, and nobody sings.
- **Words.** No lyrics appeared in any sampled frame. The title comes only on the end card.

## "Voguin'"

### The cutting

The median shot is 0.73 seconds. The first 17 seconds have only three cuts, for three slow introductions. By the
last 15 seconds the median is about half a second. It speeds up as it goes.

### The camera

| Position or move | Where | What it does |
|---|---|---|
| **Sideways performer** | 0:59, 1:05, 1:09 | She floats across the frame with a name set beside her. No floor, so no up |
| **Comet to close-up** | 0:55 to 0:59 | A distant streak of light tumbles in and turns out to be her |
| **She holds the camera** | 1:13, 1:43 | An arm runs out past the lens, like a selfie |
| **Giant and tiny together** | 1:29, 1:33 | Her face fills one side, and she also stands far behind it at full length |
| **Extreme close-up** | 1:30, 1:36, 1:55 | An eye in a bar of light, the spikes of a crown, a boot heel at floor level |
| **Hero from below** | 1:39 | Low camera, sky behind |
| **Straight up the stairs** | 1:40 | From behind, symmetrical, with the steps narrowing to a point |
| **Through the dancers** | 1:51 to 1:52 | Arms and legs sweep past, nearly touching the lens |
| **Black shape on red** | 1:28, 1:31, 1:38 | Many arms fan out behind one body |
| **Pull back and break the spell** | 1:57 to 1:59 | From the group to a wide shot that shows the film crew |

### Why it feels wild

- **Neighboring shots differ a lot in size.** A whole body is followed by an eye, then by a silhouette.
- **Something is close to the lens** in many shots, which gives depth.
- **The camera is somewhere a person could not stand,** or somewhere that person should not be.
- **Each performer has one place and one color,** so the viewer is never lost. Lula is silver and blue, Kai is
  red and white, and Namiko is sky blue and pink.

The subtitles are small, yellow, and centered at the bottom of a letterboxed picture. They stay readable over
everything. "Langer Atem" needs English subtitles, so this is worth copying.

### What not to borrow

The faces, fabric, and hair. A video generator made them, and drawing code will not match them. The camera
positions need no realism, and they suit ink and brush.

## What this could mean for "Langer Atem"

These are starting points for the concept, not decisions. Three concepts built on them are in
[`video_concepts.md`](video_concepts.md).

- **The title is an argument for one unbroken shot.** "Einen langen Atem haben" means to have staying power,
  and literally to have a long breath. A verb that has lasted five thousand years could be followed in one
  breath.
- **The hook is an argument for cuts.** Its three words land two beats apart, on beats 1, 3, and 5 of 8. That
  is 0.86 seconds, close to the pace of "Voguin'". One wild angle for each vowel would show the ablaut:
  singen, sang, gesungen.
- **So the two videos could share the song.** The verses flow without a cut, and the hooks cut on the vowels.
- **The verb needs a body.** The spark is the model: small, bright, and able to become anything.
- **The breakdown could be where the camera finally holds still.** Stillness is rare in both videos, and the
  verse about Cliff has earned it.
- **More than a third of the song has no words.** That is about 2:09 of 5:46, including 41 seconds before
  verse 1 and the 35-second solo. Those parts have to be scripted from the beat.
- **Flashing needs a limit.** The usual safety rule is at most three flashes in any second. One flash per beat
  is 2.3 a second and passes. Two per beat does not.

## The timing data

[`song_timing.json`](song_timing.json) holds the start and end of all 59 sung lines and 329 words, 808 beats, and
Suno's section boundaries. Suno supplied it free, for the clip `fe93980d-53f2-4f07-8aa3-77e621368d6f`.

- **The lines match the lyric.** The take sings the first drop twice, though the lyric prints it once.
- **The beat is steady.** It is 140 BPM throughout and strays from a perfect grid by at most 44
  milliseconds, about one frame. Read the listed beats rather than computing them. The last few seconds slow down.
- **Line starts look right to about a tenth of a second.** 38 of the 59 lines begin cleanly enough to measure
  against the audio, and 27 of those were within a tenth of a second. Words inside a line were not checked.
- **Check two lines by ear:** "Ich singe heute" (2:26) and "Du hast mich auf der Zunge" (4:48). The voice seems
  to enter about 0.4 seconds after Suno says it does.
- **The beat does not fit 24 frames a second.** A beat lasts 10.3 frames. Restarting the two-frame hold on each
  beat would keep hits on time.

## Notes on process from others

- **Opus has done this job in a simpler style.** Claude Opus 5.5 animated
  ["LGTM"](https://www.youtube.com/watch?v=3TNpOD6bov8), by the maker of "After the Pop", in TypeScript and
  three.js. That video is mostly moving type, cards, and simple shapes. It does not show that Opus can paint
  like "After the Pop".
- **[claudia.gallery](https://claudia.gallery/wiki/recipe/)** documents several films, one of them made without
  any generator. A subagent read these pages, some of them only in part:
  - Make every frame depend only on the song time, so that
    [frames can be rendered in any order](https://claudia.gallery/wiki/toolkit/#18-the-renderer).
  - Make the [whole film small and moving first](https://claudia.gallery/wiki/recipe/#when-computing-the-whole-film-is-the-better-way),
    with its sound, before finishing any part.
  - Do not judge motion from stills. On
    ["WHITE LIE"](https://claudia.gallery/record/white-lie/readme/), stills hid an arm that flipped between
    neighboring frames.
  - Use a [software canvas](https://claudia.gallery/wiki/toolkit/#18-the-renderer). A graphics-card canvas kept
    old pixels there, and several of the contact sheets for this document came back blank.

## How this was measured

Both videos were played in the browser, and frames were copied to a canvas in the page. Nothing was
downloaded.

- **"After the Pop":** every 5 seconds or closer, seven passages at half a second to 1.4 seconds, six moments
  drawing by drawing, and eight crops at full 4K size. The search for cuts ran at double speed, which skips some
  frames, so "no cuts" means that none was found.
- **"Voguin'":** every 2 seconds, then most of it again every 0.4 seconds. Cuts were counted from sudden changes
  in brightness, so the count is approximate.
