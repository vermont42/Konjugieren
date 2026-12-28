# Song Video Build

How to make the video in [`song_video.md`](song_video.md), after Astra's advice in
[`docs/astra_animation_advice.md`](../docs/astra_animation_advice.md).

**Status, 2026-12-25:** Josh approved the script changes, the rough cut, the new dancers, the captions, and the hooks:
nothing in them feels like a repeat, and no shot is too busy to read. He approved Phase 4, Cliff's verse, on
2026-12-26. He approved Phase 5, the verses, stairs, and solo, the same day: `film/verses_v1.mp4`. He approved Phase 6,
the guests and the last drop, that day too: `film/guests_v1.mp4` has the main stretches that changed, and `film/film_v2.mp4`
is the whole song. He approved Phase 7, the finish, the same day: `film/film_v3.mp4` is the finished film, and
`film/ending_v1.mp4` is the only part whose drawing changed. He will ask for some tweaks in a later session.
Everything is in
`~/Desktop/workspace/Video/work/langer_atem/`:

- **`film/` is the current code,** with the new dancers and the new guests everywhere.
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

## What the verses settled, 2026-12-26

Josh approved Phase 5: "All good. The hurdy-gurdy animation is incredible." `film/verses_v1.mp4` has every stretch that changed, with its music.

- **One world for each verse.** The plain cuts came from scenes that each had their own coordinates. Now a join is a place
  that the camera goes past, or into. Each file begins with a comment that says where everything stands.
- **How each cut was closed:**

| Time | Instead of a cut |
|---|---|
| 0:27.6 | The camera goes through the club's door, and the stairs are already visible in it |
| 0:54 | The dot stays where the stairs left it. A stem falls from it, a letter i, and the stem is a dancer |
| 0:57.4 | Her coat opens on deep space, and the camera goes in |
| 1:04 | The mirror ball lights the room it hangs in |
| 1:11 | The walls of the dance floor fall outward, grass comes up, and the ball is the sun |
| 1:14 | The wind lifts her off her last step |
| 1:17.3 | The mother breathes in the wind, and I with it, and then whispers |
| 1:49.5 | A's coat crosses the lens inside the last shot of the drop, and she climbs ahead of us |
| 2:03 to 2:23 | One tracking shot to the right, from the top of the stairs to the stage |
| 2:29.1 | The rewind ends with one dancer, and the camera drops to the floor as the lights come up red |
| 3:05.3 | The camera dives at the wheel, and there is one cut, on the bass |
| 3:19 | The broken string bends into the first door frame |
| 4:13 to 4:23 | Through the door, and then down through three floors as if in a lift |
| 4:26.5 | The page turns, and the blue U on it is hers |
| 4:30.3 | The lift is a picture on Luther's flyer |
| 4:31.7 | A flyer covers the lens |
| 4:33.4 | The last face falls away, and U is behind it. The strand of light becomes the edge of her path |
| 4:36 | Her landing sends out the rings that are the next room |
| 4:40.5 | The finger withdraws, and the camera backs away from one dancer to six |
| 4:44 | The lights go out on the other five, and rings spread from her feet: a tree, then a record |
| 4:47.5 | The record softens into a tongue |

- **I has lips.** Her mouth was a hole that read as an eye. This also changes the approved hooks.
- **The finger at 4:39 is a finger,** and U's shadow in "geklungen" is under her feet.
- **The hurdy-gurdy is a model in three dimensions,** with a wheel, strings, nine keys, and a crank, because the solo opens
  with close-ups of its parts. It is also the one on the street.
- **Each century on the stairs has its own walls,** from concrete to clay.
- **The Ü and Ö in the corner at 4:37 are gone.** Nobody could have written them there, and her neon says the same thing.
- **The ending has the new dancers too,** since no other phase covered it. Its staging did not change.
- **Still to do:** the guests, in phase 6.

## What the guests settled, 2026-12-26

Josh approved Phase 6 the same day.

- **The guests are on the dancers' skeleton,** in `film/cast.js` (bodies, dances, and `guest()`) and `film/wardrobe.js`
  (clothes and things to carry). Clothes hang from the joints, so a coat, a shield, or a tag turns with its owner. The first
  skeleton is gone from `film/`.
- **Feet are planted.** No guest's foot slips by more than 1.5 centimeters, which is the least that the check reports.
- **There are no levels of detail.** Astra advised three, to save time. Full bodies everywhere cost none: the film still renders
  in just over five minutes. Outlines, folds, and fingers thin out with size instead, so nobody changes shape as the camera
  passes.
- **Each century has its own dance:** 1995 jumps with glow sticks, 1925 does the charleston, 1725 a minuet with a fan, the
  1500s a galliard, and the first people stomp. The regular verbs do the robot, always in unison.
- **Forty weak verbs are forty.** They are in the last ring and in the last crowd, and the code stops if the crowd has any
  other number.
- **The last ring has the whole cast:** six dancers, then sixteen guests, then the forty in two rings.
- **The snail is in the last drop,** on the edge of the stage at 5:06 and 5:10.
- **No straight raised arms,** for the Romans above all, and no goose step.

**Added to the script, and approved with the phase:**

| Time | What |
|---|---|
| 0:21 | The line looks up as the neon comes on, one head after another |
| 0:37 | The monk who should not be there is raving, sees us, and prays |
| 1:07 | One of the first people is a child, who takes two steps to everyone else's one |
| 2:09 | The shields are numbered XVII, XVIII, and XIX, the three legions that Varus lost |
| 2:14 | The senator checks his ticket after he is refused |
| 5:05 | The hands near the lens come out of sleeves: a monk's, a regular verb's, a legionary's |
| 5:22 | The last crowd stands on steps, and the credits hang above the dancers |

**Fixed on the way:** the ß had been missing from the street, at 0:14 and at 4:10, since Phase 5. An edit had put a
comment in the middle of the line that draws him.

## What the finish settled, 2026-12-26

**Josh approved Phase 7 the same day:** "Everything looks good." Everything before 5:18 is what he had approved already, without
the clock and the word DRAFT.

- **The sign goes dark on the boom.** It had gone dark at 5:43.3, on a beat that Suno's analysis names. The sound itself has
  the boom at 5:43.75.
- **The ending is one move from 5:37.9.** It was four pictures with cuts between them.
- **The credits** say "Beratung" and "Inspiriert von". They had said "Rat", which looks like an animal to a reader of English,
  and "Danke", which suggests that the people named took part.
- **The song comes from Suno's WAV,** so it is compressed once and not twice.
- **The colors are converted for video.** Earlier files kept the color format of the drawings, which are JPEGs, and a video
  site could have shifted them.

**Changed or added at the end, and approved with the phase:**

| Time | What |
|---|---|
| 5:18 | She holds the microphone. It had floated in front of her hand. A and U, behind her, keep their hands on their hips |
| 5:37.9 | The crowd vanishes between two drawings, and the same room is there under the house lights. Forty tags that say *-te* lie where forty regular verbs stood, with the senator's umbrella, the ravers' glow sticks, and the seven flyers on the wall |
| 5:38.4 | The camera backs out through Cliff's window. The breath fogs the glass, and the street in Ohio replaces the club behind it. The dedication can be read for three seconds, as before |
| 5:41.4 | The dot of the i in "Clifford" turns gold, and the camera goes into it |
| 5:42.8 | It is I's head. She is sitting on the sign, on the T, and swinging her legs |
| 5:43.75 | The boom. Everything goes dark except the dot, which goes out with the last of the sound |

"Langer Atem" has no i, so the script's "dot of an i" had come from nowhere. Now it comes from Cliff's name.

**Checks on the finished film:** 4,157 drawings of 4,157. No flashing over the limit, and at most two flashes in any second. No
foot slides by more than 3 centimeters. All 34 captions match the table in [`docs/song_lyrics.md`](../docs/song_lyrics.md). Of the
drawings before 5:17.9, every eighth one was drawn again with the approved code, and all 477 are identical.

## What changed after the finish, 2026-12-26

**`film/film_v4.mp4` has one repair.** Whenever a raver raised an arm, the shoulder stood clear of the body, because the skeleton
lifts the joint and the narrow top hid the skin between them. The first person in the tunic had a milder version of it.
`bareShoulders` in `film/wardrobe.js` draws the skin that was missing.

- **Only those two guests changed.** Every sixth drawing was compared with the approved code: 133 of 693 differ, all in scenes with
  one of the two.
- **The checks pass:** 4,157 drawings of 4,157, no flashing over the limit, and no foot that slides by more than 3 centimeters. The
  sound is identical to version 3's.

## The dinosaurs, 2026-12-27

**Approved, in Astra's version, and in `film/film_v5.mp4`.** Josh asked for the moment in Terrence Malick's "The Tree of Life" when a
hunter looks down at a fallen plant eater and does not eat it, but with smiles and an animated heart. It replaces the dinosaur that
looked in at the door. Claude drew two versions, and Astra drew one from [`astra_dinosaurs.md`](astra_dinosaurs.md) without seeing them.

- **Josh's choice:** "Let's go with Astra's version. I like how the dinos bob in time with the music. No need to change the
  mirror-ball or door-slam timings. I like how Astra's cut gives the dinos more time." Claude had proposed to hold the mirror ball
  longer and to shut the door sooner. **Do not do that.**
- **The code:** `film/dinos.js` is the scene, and `film/verse1.js` has five small changes that call it.
- **The verse still has no cut.** The camera goes out through the door at 1:03.8 and comes back through it at 1:07.2.
- **Only drawings 760 to 809 changed.** Every sixteenth drawing of the whole film was compared with version 4's code, and all the
  others are identical. There is no flashing.
- **The credits changed with it,** with Josh's approval: the flyer for the animation, 5:31.7 to 5:33.7, now names Claude and Astra
  side by side, where it used to say "Beratung: GPT-6.3 ASTRA". That is drawings 3980 to 4004. The description for YouTube in
  [`docs/song_credits.md`](../docs/song_credits.md) says who drew what.
- **One flyer for all who inspired it, in `film/film_v6.mp4`.** At Josh's request, the two that said "Inspiriert von" are one, and Terrence
  Malick is on it. It keeps the time of both, 5:33.7 to 5:37.8, and all four names have the same size. So six flyers hang in the
  empty hall, not seven, and the last is taller. That is drawings 4005 to 4083.
- **What Josh said about Claude's first version** holds for any later change: the plant eater must be clearly smaller than the hunter,
  and its crest must not look like the ear of a mouse.
- **Claude's second version** is kept in `claude_dino/`, beside `film/`. `astra_dino/` has Astra's notes, and the small service that drew
  pictures for it, since Chrome cannot start in Codex's sandbox.

## Josh's feedback on version 6, 2026-12-27

Josh watched version 6 and wrote [`prompts/video_edits.md`](../prompts/video_edits.md). `film/film_v7.mp4` has all of it,
and he approved it the same day: "All good." Claude
showed him options for the fonts and the letter first. They are in `options/`, beside `film/`.

| Time | What changed |
|---|---|
| Everywhere | **The lettering is Federo,** Olexa Volochay's version of the Feder-Grotesk that Jakob Erbar drew in 1909. Josh wanted Art Deco, the Berlin of the 1920s, and "Metropolis". He chose it over Righteous, which Claude had preferred, and Limelight |
| 0:43 | The painted hands have long fingers, in pads with gaps at the joints. They had looked like the prints of paws |
| 1:06 | The heart is blue, with its yellow and white kept. The dinosaurs are fond of each other, not in love |
| 1:11 to 1:15 | The cart is in line with the man nearest to it. He steps between two handles and pushes it like a wheelbarrow, and the handles go up on one beat and down on the next |
| 3:40 to 3:43 | The boy's thumb and pointing finger grow out of his hand. Each had ended in a dark, round edge that made it look folded back. Josh's note said 3:31, and he confirmed that he meant 3:41 |
| 4:24 to 4:27 | The monks' page is the start of the Gospel of John, as Luther translated it, in modern spelling. Its first letter is the two dinosaurs, wrestling, after the Book of Kells |

- **Some lettering keeps its old font, Avenir Next:** the sign over the door, the shields and the ticket of the Romans, and the body of
  the ß. The names on the window are drawn by hand, as before. In the code, `FACE` is Federo and `OLDFACE` is the other.
- **Federo has one weight,** so `letters()` in `kit.js` also draws an outline around each letter, thicker where a heavy weight is
  asked for. It also makes the capitals as tall as Avenir Next's, for which every sign was measured.
- **The page is set in Missaali,** a font by Tommi Syrjänen after a missal that Bartholomäus Ghotan printed in Lübeck in 1488. Josh had
  suggested Fraktur, and then said that anything would do that "screams late-medieval German manuscript". Fraktur is a little too late.
- **The letter is the one picture in the film that is not drawn in code.** GPT Image painted it, and Josh preferred it to Gemini's. It
  is a salute to Grace Ryan, Cliff's Irish-American wife. `film/initial.py` takes it off its parchment. The original is only in
  `options/`, which git ignores, and the prompt is beside it.
- **The blue U is smaller.** It used to be the page's first letter. Now the quill writes it in "Und", and it still becomes U's neon.
- **The land at 1:11 is flatter.** It used to curve so much that the cart, which is farther along it, sank below the man's feet and
  looked closer to us than he is. The pole at the front of the cart is gone, since nobody pulls it.
- **Checks:** 4,157 drawings of 4,157, no flashing over the limit, and no planted foot that slides by more than 3 centimeters. Every
  drawing was compared with version 6, without the caption bar. 3,151 are identical, and every stretch that differs has something in it
  that Josh asked for.

## Astra's review, and versions 8 and 9, 2026-12-27

GPT-6.3 Astra watched and listened to version 7, and to part of version 8, and Claude fixed what it agreed with. [`docs/video_qa.md`](../docs/video_qa.md) lists every
finding and what became of it. What a later change to the code should know:

- **Order is everything.** Most of the faults were things painted in the wrong order: a handprint over a dancer, a door frame over a
  senator, a boat under its own reflections. When something new is added, ask what can stand in front of it.
- **`lost: 'R'`** in `drawBody` hides one forearm and hand, for a shot that draws its own.
- **`CTX.skirt`** pushes a skirt behind the body, in metres, for a pose in which the two would trade places.
- **`said(t)`** is `voice(t)` with the lips closed on each m, b, and p of verse 1. The times are in `LIPS`, in `acting.js`.
- **A guest's `twice`** gives a weak verb a second ticket.
- **`faded(u, f)`** in `acting.js` mixes whatever `f` draws with what was there before, so that something can arrive or leave by degrees.
- **`thigh`** in `drawBody` pushes the thighs behind a tunic, in metres, and leaves the shins alone.

## Rules for every phase

- **A drawing depends only on its number,** so that any one can be redrawn alone and parts can render in parallel.
- **Times come from [`song_timing.json`](../docs/song_timing.json).** Never add up a rounded beat.
- **Look at every drawing in order,** not samples. Stills hid a skirt that vanished for two drawings in the test.
- **Astra's prototypes are studies, not parts.** Use its cue sheet, and rewrite the rest.
- **Shipping code goes in `~/Desktop/workspace/Video/tools/`,** and work in progress in `work/langer_atem/` there.
