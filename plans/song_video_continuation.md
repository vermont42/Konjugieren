# Song Video: Continuation

A handoff for a fresh session, written 2026-12-25 because the old session's context was 89% full and the MacBook's battery was dying. It assumes no memory of that session. Josh starts it with: "Read plans/song_video_continuation.md and continue."

## What this is

A 5:46 music video for "Langer Atem", Josh's techno song in which the German verb tells its own history. Claude draws every frame in code. The concept is Die Starken: one night in a club that goes down through time, with three dancers who are the vowels i, a, and u.

## Read first, in this order

1. `plans/song_video.md`: the approved script. It is the authority on what happens when.
2. `plans/song_video_build.md`: the seven phases, what each finished one settled, and the known gaps.
3. `docs/astra_animation_advice.md`: Astra's advice, with a decision on each point.
4. `docs/video_concepts.md` and `docs/video_observations.md`: only if a question about the look comes up.
5. The last eight or so entries of `docs/blog_notes.md`.

## Where things stand

- **Phase 1, the rough cut: approved.** Josh: the story makes sense and does not drag, Cliff's verse is right, all jokes land.
- **Phase 2, the dancers: approved.** "Both the new dancers and captions look great."
- **Phase 3, the hooks: approved.** Nothing feels like a repeat, and no shot is too busy to read.
- **Phase 4, Cliff's verse: approved on 2026-12-26.** "Looks great." It is `film/cliff_v1.mp4`. What changed is in `song_video_build.md` § What Cliff's verse settled.
- **Phase 5, the verses, stairs, and solo: approved on 2026-12-26.** "All good. The hurdy-gurdy animation is incredible." It is
  `film/verses_v1.mp4`, and `film/film_v1.mp4` is the whole song. How each cut was closed is in `song_video_build.md`
  § What the verses settled.
- **Phase 6, the guests and the last drop: approved on 2026-12-26,** with the small additions. It is `film/guests_v1.mp4`,
  two minutes with the main stretches that changed, and `film/film_v2.mp4` is the whole song. What changed is in
  `song_video_build.md` § What the guests settled.
- **Phase 7, the finish: approved on 2026-12-26.** "Everything looks good." That was `film/film_v3.mp4`, and
  `film/ending_v1.mp4` is its last half minute, the only part whose drawing changed. What changed is in `song_video_build.md`
  § What the finish settled.
- **`film/film_v9.mp4` is the current film,** made on 2026-12-27 after Astra's review, on the full authority that Josh gave Claude. **He
  approved it the same day:** "Fan-freaking-tastic." It has about 45 small repairs and four small jokes, all listed in [`docs/video_qa.md`](../docs/video_qa.md). Its
  drawings are in `drawings_v9/`. `film_v8.mp4` is a step on the way, without the last 17 repairs.
- **`film/film_v7.mp4` is the film before the review,** made on 2026-12-27 from Josh's notes in `prompts/video_edits.md`. It has a new font, a man
  who pushes the cart, and a page of scripture with an illuminated letter, among other changes. **Josh approved it the same day:** "All good." See
  `song_video_build.md` § Josh's feedback on version 6.
- **Version 6** is version 4 with a new scene at 1:04, two dinosaurs drawn by Astra, and with new credits for the animation and the
  inspirations. See `song_video_build.md` § The dinosaurs. Version 4 had one repair, to the shoulders of two guests.

## Cliff's verse is finished, 3:32.7 to 4:10

Leave it alone unless Josh asks. The code is `film/cliff.js`, and the dedication at 5:40 uses the same window. To make the
short video again, render `full=1 label=CLIFF from=2546 to=3005` and join `2546:459`.

## What is left

- **Tweaks.** Josh may have more, so ask. The drawings of version 9 are kept in `drawings_v9/`, beside
  `film/` (3 GB, ignored by git), and those of version 6 in `drawings/`. So a tweak needs only its own drawings:
  `python3 render.py ../drawings_v9 first:count q=.98`, and then `master.py`, which takes about four minutes.
- **The thumbnail is chosen:** On the Sign, `thumbnail/thumbnail_v2.jpg`, beside `film/`. It replaced Fourteen Arms on 2026-12-28. See
  `docs/thumbnail_concepts.md`.
- **Publishing,** which is Josh's to do. The credits, the description, and the settings for YouTube are in
  `docs/song_credits.md`. One item is open under § Before publishing: upload it as private first.

## The code

Everything is in `~/Desktop/workspace/Video/work/langer_atem/`. **`film/` is current.** `look_test/`, `rough_cut/`, and `dancers/` are finished stages, kept for reference.

- `kit.js`: camera, brush, glow, grain. `rig.js`: the skeleton and its notation. `dancers.js`: the dancers' costumes and I's mouth.
- `cast.js`: the guests' bodies and dances. `wardrobe.js`: their clothes. `guests.js`: only text, planes, and lamps.
- `acting.js`: tools for the unbroken shots: cues in song time, walks, portals, and things that pass the lens.
- `shots.js`: the three rooms, the crowd's hands, and the whisper. `hooks.js`: 24 setups that make 84 shots.
- In song order: `scenes.js` (the street and the stairs down), `verse1.js`, `dinos.js` (the dinosaurs behind its door, by Astra), `verse2.js` (from the stairs up), `solo.js` (and
  the ß), `cliff.js` (and the window that the dedication shares), `verse3.js` (from the drums' return), `scenes3.js` (from
  5:18). Each verse is one world, and its file begins by saying where everything stands.
- **Lettering:** `letters()` in `kit.js`, and the fonts `federo.ttf` and `missaali.otf`, which are open source. `initial.webp` is the
  illuminated letter, made by `initial.py`.
- `film.js`: the schedule, captions, and saving. `timing.json`, `captions.json`, `voice.json`: data from the song.

Run these from `film/`, where OUT is any new folder:

- **Contact sheets, the quickest way to look:** `python3 look.py OUT 54 59 step=2`, from and to in seconds. Step 1 is every drawing.
- **Render at 1080p, in parallel, and count:** `python3 render.py OUT 0:4157`, or any `first:count`. The whole film takes about five minutes.
  Add `label=DRAFT` for a clock in the top bar, so that notes can name a time. Without it the picture is clean.
- **Make the finished film:** render all of it with `q=.98`, and then `python3 master.py OUT film_v8.mp4 WAV`. It converts the color for
  video sites, which `join_segments.py` does not. WAV is `Konjugieren/audio_sources/langer_atem_full.wav`, also gitignored.
- **The guests, apart from the film:** `bun server.js frames OUT lineup=turn full=1` shows everyone from five sides, and
  `lineup=charleston`, or any dance or guest, shows a dance in half beats.
- **Three checks:** `python3 flash.py OUT` for flashing, `python3 pops.py OUT` for a thing that jumps for one drawing, and `./slips.sh` for feet that slide.
- Sample frames, by song time in seconds: `bun server.js frames OUT at=212.9,223,240`
- A range at 1080p, by drawing number, 12 to a second: `bun server.js frames OUT full=1 from=2552 to=3005`
- One hook shot everywhere it occurs: `bun server.js frames OUT hooks=1 full=1 only=klingen2` (0 is i, 1 is a, 2 is u)
- All hooks: `./hooks_reel.sh OUT hooks_v2.mp4 SONG`
- Join drawings with the song: `python3 join_segments.py OUT out.mp4 SONG start:count`
- Ignore `check.py`'s flash report, which is too crude.

SONG is `Konjugieren/audio_sources/langer_atem_full.mp3`, which is gitignored.

**All the scripts share one global scope,** so a name that two files declare stops the page. `look.py` checks for that before
it draws.

## Lessons that cost time

- Count the drawings after every render. Log lines from parallel parts arrive out of order.
- Look at drawings in sequence, not only samples. Contact sheets every quarter second found most of the faults.
- A drawing depends only on its number, so redraw just what changed.
- `pops.py` cannot see a cut inside a fast pan. Look at the eight drawings around every join.
- After changing files with a script, confirm that the change was saved. Text matches failed silently more than once.
- A cue in a score can be a time in the song: `armL @55.09:brim`. Plain numbers are beats from the start.
- Two renders must not write to the same folder at once.
- A new entry in a shared table, such as `ARM.grip`, silently replaces an old one with the same name. Search for the name first. On
  2026-12-27 a pose for the man with the cart took away the one with which I holds her neon bar in the hooks.
- To prove that a change left the rest of the film alone, draw the same numbers with the committed code and with the new code,
  and compare the files. They should be identical, if both runs draw the same numbers in the same order: a few drawings vary by an
  invisible amount with the one drawn just before them. Comparing with an old MP4 shows only its compression.
- A beat in `timing.json` is not always a sound. The last boom is at 5:43.75, and the nearest beats are at 5:43.2 and 5:43.6.
- The lines are long, and a `//` comment hides the rest of its line. The ß vanished from the street that way.
- Parts of a body are painted from far to near. From a camera on the floor, a chest is farther away than a waist.
- Compare the film with the script before showing it. The last hook shot had drifted from what Josh approved.
- Claude sees stills and cannot hear. Say so, and ask Josh about timing and music.

## Josh's rules for this project

- Everything is drawn in code, with no image or video generators. The one exception is the illuminated letter at 4:25, which he asked for.
- Captions in the hooks are white, with each vowel in its dancer's color: gold i, red a, blue u.
- He loves the camera angles and energy of "Voguin'".
- No pointed hoods, runes, eagles, or heroic warriors. No faces for Cliff or his family.
- At most one flash per beat, and never more than three in a second.
- The usual rules in `CLAUDE.md` apply: no em dashes, a journal entry for each chunk of work, and new files listed in `docs/project_structure.md`.

## What is backed up

- **Version 9 of the film was committed and pushed to both repos on 2026-12-27,** with Astra's reports and the scripts that ran them, in
  `astra_qa/` in the Video repo.
- **Version 7 of the film was committed and pushed to both repos on 2026-12-27,** with its fonts and the illuminated letter as the film uses
  it. GPT Image's original of the letter is only on this laptop, in `options/`.
- **Version 6 of the film was committed and pushed to both repos on 2026-12-27,** with the thumbnail's code and the repair to the shoulders.
  The thumbnail itself is a JPEG, which Video's `.gitignore` leaves out, so it is only on this laptop, as the films are.
- **Phase 7 was committed and pushed to both repos on 2026-12-26.**
- **Phase 6 was committed and pushed to both repos on 2026-12-26.**
- **Cliff's verse and Phase 5 were committed and pushed to both repos on 2026-12-26.**
- **Both repos were committed and pushed on 2026-12-25:** the documents in Konjugieren, and the code in the private Video
  repo, under `work/langer_atem/`.
- **The finished MP4s are only on this laptop.** Video's `.gitignore` leaves them out. They can be rendered again from the
  code in minutes, given the song, which is also ignored by git and is in Josh's Suno library.
