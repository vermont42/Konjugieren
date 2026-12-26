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
- **Phase 3, the hooks: approved.** Nothing feels like a repeat, and no shot is too busy to read. `song_video_build.md` still says that this phase waits for his verdict, so update it.
- **Phase 4, Cliff's verse: not started.** Claude proposed it and asked "Shall I go ahead?" Josh has not answered that question. Ask him.

## Phase 4: Cliff's verse, 3:32.7 to 4:10

Story and timing are approved. Leave them alone and raise only the drawing:

- better snow, glass, fog, and light, and a boy's hand that looks like a boy's hand
- keep Oran's lights burning behind the glass when the name returns at 4:05. It was an accident, and it stays
- keep the small handprint, which the cave hands at 0:43 set up
- no faces, no neon, no dancers, and no color until "Drum sing ich hier"
- the music decides the timing: near silence at 3:34, bass back on "Krieg" at 3:46.4, bass out at 4:01 just after "heim", drums at 4:10

The code is in `film/scenes3.js`: `minster`, `fogGlass`, `oran`, `pane`, `hand`, `cliffSnow`, and the scene that starts at 212.7. Give Josh this verse alone as a short video.

## After that

- **Phase 5, verses, stairs, and solo.** These scenes still use the first skeleton (`perf`, `skeleton`, `poseAt`, `drawDancer`). Move them to the new one (`score`, `solve`, `drawBody`, in `film/rig.js`). Replace the plain cuts inside verses with continuous moves. The build plan lists their times.
- **Phase 6, guests and the last drop.** The guests look like cardboard beside the dancers.
- **Phase 7, finish.** Full 1080p render, flash check, credits, and `docs/song_credits.md` § Before publishing.
- **Small known flaws:** I's open mouth reads as an eye from the side; the pointing finger at 4:39 looks like a thumb; U's shadow in "geklungen" is not under her feet.

## The code

Everything is in `~/Desktop/workspace/Video/work/langer_atem/`. **`film/` is current.** `look_test/`, `rough_cut/`, and `dancers/` are finished stages, kept for reference.

- `kit.js`: camera, brush, glow, grain. `rig.js`: the new dancers and their notation. `dancers.js`: costumes and the old skeleton. `guests.js`: guests, text, the ß player.
- `shots.js`: the three rooms, the crowd's hands, and the whisper. `hooks.js`: 24 setups that make 84 shots.
- `scenes.js`, `scenes2.js`, `scenes3.js`: everything between the hooks, in song order.
- `film.js`: the clock, captions, and saving. `timing.json`, `captions.json`, `voice.json`: data from the song.

Run these from `film/`, where OUT is any new folder:

- Sample frames, by song time in seconds: `bun server.js frames OUT at=212.9,223,240`
- A range at 1080p, by drawing number, 12 to a second: `bun server.js frames OUT full=1 from=2552 to=3005`
- One hook shot everywhere it occurs: `bun server.js frames OUT hooks=1 full=1 only=klingen2` (0 is i, 1 is a, 2 is u)
- All hooks: `./hooks_reel.sh OUT hooks_v2.mp4 SONG`
- Join drawings with the song: `python3 join_segments.py OUT out.mp4 SONG start:count`
- Flash check: `python3 flash.py OUT`. Ignore `check.py`'s flash report, which is too crude.

SONG is `Konjugieren/audio_sources/langer_atem_full.mp3`, which is gitignored. For the whole film, run five copies at once with `part=0 of=5` to `part=4 of=5`, and expect exactly 4,157 drawings. `film/` has not been rendered from start to finish since the new dancers went in, so look at every scene when it is.

## Lessons that cost time

- Count the drawings after every render. Log lines from parallel parts arrive out of order.
- Look at drawings in sequence, not only samples. Contact sheets every quarter second found most of the faults.
- A drawing depends only on its number, so redraw just what changed.
- After changing files with a script, confirm that the change was saved. Text matches failed silently more than once.
- Compare the film with the script before showing it. The last hook shot had drifted from what Josh approved.
- Claude sees stills and cannot hear. Say so, and ask Josh about timing and music.

## Josh's rules for this project

- Everything is drawn in code, with no image or video generators.
- Captions in the hooks are white, with each vowel in its dancer's color: gold i, red a, blue u.
- He loves the camera angles and energy of "Voguin'".
- No pointed hoods, runes, eagles, or heroic warriors. No faces for Cliff or his family.
- At most one flash per beat, and never more than three in a second.
- The usual rules in `CLAUDE.md` apply: no em dashes, a journal entry for each chunk of work, and new files listed in `docs/project_structure.md`.

## What is backed up

- **Both repos were committed and pushed on 2026-12-25:** the documents in Konjugieren, and the code in the private Video
  repo, under `work/langer_atem/`.
- **The finished MP4s are only on this laptop.** Video's `.gitignore` leaves them out. They can be rendered again from the
  code in minutes, given the song, which is also ignored by git and is in Josh's Suno library.
