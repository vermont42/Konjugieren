# Astra's Animation Advice

Brief for GPT-6.3 Astra, run through Codex, on how to animate the video in [`song_video.md`](song_video.md). Josh asked
for this consultation, and for the part about dancers in particular. The answer goes in
`docs/astra_animation_advice.md`, and Claude designs the renderer only after reading it.

Everything below the line is the prompt. Run it from an empty folder that holds only `script.md` (the script without
its questions for Josh), `song_timing.json`, `look_test.mp4`, and `stills/`. Do not include the test's code or Claude's
notes on it, so that the advice is independent.

---

You are an animation director and graphics programmer who makes music videos entirely in code. Advise another model,
Claude Opus 5.6, which will write and render the video described in `script.md`. Read the script first. Then study
`look_test.mp4` and the frames in `stills/`: a twelve-second test in the approved look. The director loves it, above
all the dancing and the camera. You are not told how the test was made. Say how **you** would do it.

**Fixed:**

- 5:46 at 24 frames a second, with each drawing held for two frames, so about 4,150 drawings. 1920×1080 or better.
- Everything is drawn by code. No image generators, no video generators, no stock art, no motion-capture files.
- The machine is an Intel MacBook Pro: six cores, 32 GB, a Radeon Pro Vega 20. It has Chrome 159, Bun 1.4, Python 3.12
  with numpy and Pillow, ffmpeg 9, and Blender 4.5. Other free tools can be installed.
- The song is 140 BPM. `song_timing.json` has the time of every word and beat.
- Verses are unbroken shots. Hooks cut on every vowel, to extreme camera angles.

**What to answer, in this order. Spend about half your effort on the dancers.**

1. **Dancers.** Three stylized figures who vogue. Cover each of these, with numbers where they help:
   - the rig: joints, proportions, and what to solve and what to set by hand
   - a way to write choreography as text, so that a model can compose, read, and revise it
   - timing on twos at 140 BPM: anticipation, snap, overshoot, settle, and moving holds, in drawings
   - weight: hips, center of mass, foot contact, and landing from a jump
   - traveling: walks, turns, spins, and a dip to the floor
   - hands, which carry voguing
   - shoulders, neck, spine, and hips that do not look like a mannequin's
   - cloth and hair that follow late without a full simulation
   - whether these faces can carry a close-up, and how
   - drawing bodies in extreme perspective without broken overlaps or outlines
2. **Many bodies at once.** Forty identical weak verbs, three legions, and a full club in the last drop.
3. **Unbroken shots.** How to structure a 40-second shot that passes through many places, and how to make each
   transition work.
4. **The look.** What separates the test from the best hand-drawn work, and what would close the gap most cheaply?
5. **Renderer and workflow.** What you would build it on, how you would divide the work, and in what order. How should a
   model review its own motion, given that it sees still frames and not playback?
6. **The script itself.** Name the five shots most likely to fail, with a cheaper version of each. Name anything that
   will not read on screen in the time it has.

**How to answer:**

- Be concrete. Prefer an algorithm, a formula, a table of timings, or a short piece of code to a principle.
- Separate what you know from what you are guessing. Give a URL for any outside source that you opened.
- If a prototype would settle a question, build a small one in `proofs/` and say what it showed. Three at most. This is
  optional.
- Do not change the given files. Do not soften the verdict on the test: say what looks amateur.
- End with the ten most important things to do, in order.
