# Song Video Build

How to make the video in [`song_video.md`](song_video.md), after Astra's advice in
[`docs/astra_animation_advice.md`](../docs/astra_animation_advice.md).

**Status, 2026-12-25:** Josh approved the script changes, the rough cut, the new dancers, the captions, and the hooks:
nothing in them feels like a repeat, and no shot is too busy to read. He approved Phase 4, Cliff's verse, on
2026-12-26. Phase 5, the verses, stairs, and solo, is next. Everything is in
`~/Desktop/workspace/Video/work/langer_atem/`:

- **`film/` is the current code,** with the new dancers in the hooks and the rough cut everywhere else.
  `film/hooks_v1.mp4` has all 84 hook shots at 1080p, 95 seconds.
- `rough_cut/rough_cut_v2.mp4` is the whole song, 5:46, with a clock in the corner.
- `dancers/dancers_v1.mp4` is the dancer reel, 21 seconds.

## Changes to the script, approved

Astra named the five shots most likely to fail and offered a version of each that is cheaper. Josh approved all five.

| Shot | In the script | Instead |
|---|---|---|
| The forest, 2:09 | Three legions march in, and the trees close | The legions are already marching in the last mirror when its frame grows bark. The trees snap shut, and the helmet gets a beat to itself. There are only seven drawings between "Legionen" and "schluckte" |
| "Gestern", 2:27.6 | The whole shot runs backward | Only the last few seconds do: the dots fly back to her hands, the snow rises, and I backs into A |
| The cartwheel, 1:11 | The camera is strapped to the wheel | The camera travels beside the hub, and the land turns around it. The two steps stay readable |
| The end of the solo, 3:19 | The walls of every room fall away behind us | Eight doorways on one rail, one for each bar. The collapse shows in the polished crank |
| The last ring, 5:16 | We rise until the ring is the whole club | A straight cut to the finished ring, held almost still. The shot lasts only seven drawings |

Four smaller corrections are for timing alone. The stairs begin during the last shot of the first drop. The screen goes
black on "Minster" and not on "In". The *-te* is already on the machine before the stamp. The tags on the six dancers
hold still through the gap after "Schluss".

## Phases

**1. Rough cut.** The whole song, small, with every shot blocked in, using the test's code and simple shapes. Every
transition, every caption, and all 24 hook setups are present. Josh watches it with sound. This comes first because it
tests the story, and everything after it is polish.

**2. Dancers.** The new skeleton, foot contacts, hands, and dance notation. The proof is a short reel: a walk, a turn, a
spin, a dip to the floor, a jump, and a face covered and revealed. Crossed limbs are tested here, which settles whether to
keep the canvas or move to WebGL. Josh watches the reel.

**3. Hooks.** All 84 shots, from 24 setups, since they carry the video. The six in the test are redone with the new
dancers.

**4. Cliff's verse,** by itself, because its look and pace are unlike the rest. Josh watches it alone.

**5. Verses, stairs, and solo.** The unbroken shots, one at a time, each with its joins checked.

**6. Guests and the last drop.** Crowds at three levels of detail.

**7. Finish.** Full render, a check for flashing, credits, and the list in
[`docs/song_credits.md`](../docs/song_credits.md) § Before publishing.

## What the rough cut showed, 2026-12-25

**It holds together.** Every line, hook, and wordless stretch is there: 4,157 drawings, five minutes to render.

**Added while making it:**

- **Painted hands on the walls at 0:43,** one to a beat, below the last people. The stairs had gone dark while the music
  was at full strength. They are the oldest version of the handprint in Cliff's window.
- **Oran's lights stay lit** behind the fogged glass when the name comes back.

**Known gaps, to fix in later phases:**

- **Flashing.** One stretch was over the limit, at 5:08.8, where the camera swung over I's striped floor. The first check,
  `check.py`, was too crude and reported about a dozen. `film/flash.py` measures light the way the guideline does.
  Lowering the contrast of the stripes while the camera swings fixed it in the new hooks.
- **Plain cuts inside the verses** where the script wants one move: 0:54, 1:14, 2:12, 2:16, 2:19, 4:27, 4:30, 4:34, 4:37,
  4:41, and 4:48.
- **I's open mouth reads as an eye** from the side, as Astra warned.
- **The pointing finger at 4:39** looks like a thumb.
- **The credits are a draft.** Compare them with [`docs/song_credits.md`](../docs/song_credits.md).

## What the dancer reel settled, 2026-12-25

- **The canvas stays.** Crossed arms draw correctly in 2D, so there is no reason to move to WebGL.
- **Dances are text.** `dancers/rig.js` reads one line for each part of the body, such as
  `armL 0:vee 1:cover 2:peek`. A beat out of order, or a move that does not exist, stops the render. Six phrases in
  `dancers/reel.js` serve as examples: a walk, a covered face, a turn and spin, a dip, a jump, and a trio.
- **Feet never slip.** The render reports the worst slip, and it is zero.
- **A calmer wall for I** keeps her visible, and the reel has no flashing over the limit. Use it in the hooks too.
- **Still to do:** short close-ups of faces, more mouth shapes for I, and hands that act on their own while the body rests.

## What the hooks settled, 2026-12-25

- **Seven returns, seven looks:** empty, the first people, the reverse side, the new verbs, snow, swapped rooms, and
  everyone, with the rope falling across the lens. "Singen", and "klingen" for i and a, alternate
  between two dances. The other verbs keep one.
- **No flashing over the limit.** The most in any second is two.
- **One shot can be redrawn alone:** `only=klingen2` renders just "geklungen", in seconds. The number is 0 for i, 1 for
  a, and 2 for u.
- **Still to do:** the guests are cardboard until phase 6.

## What Cliff's verse settled, 2026-12-26

- **`film/cliff_v1.mp4` is the verse alone,** 38 seconds at 1080p. The code is `film/cliff.js`, moved out of `scenes3.js`.
- **We are inside the room,** which Josh chose. The camera goes through the flame of a lamp on the sill, and the flame
  becomes its own reflection in the glass. Breath, finger, name, and handprint are on our side, and snow is on the other.
- **Snow falls again from 3:58.6,** in front of Oran, because we are back in Ohio while its lights still burn.
- **The lamplight in the room fades** on "Er kam nicht heim".
- **No drips under the letters.** They were tried, and they looked like the title of a horror film.
- **The dedication at 5:40 uses the same window.** The cave hands at 0:43 are unchanged.
- **No flashing.** The colors at 4:07.8 are multiplied onto the fog, because adding them turned the middle white.

## Rules for every phase

- **A drawing depends only on its number,** so that any one can be redrawn alone and parts can render in parallel.
- **Times come from [`song_timing.json`](../docs/song_timing.json).** Never add up a rounded beat.
- **Look at every drawing in order,** not samples. Stills hid a skirt that vanished for two drawings in the test.
- **Astra's prototypes are studies, not parts.** Use its cue sheet, and rewrite the rest.
- **Shipping code goes in `~/Desktop/workspace/Video/tools/`,** and work in progress in `work/langer_atem/` there.
