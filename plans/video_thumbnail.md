# Video Thumbnail

Brief for GPT-6.3 Astra, run through Codex, asking for three thumbnail concepts for the finished "Langer Atem" video. Josh
asked for them on 2026-12-26, before Claude thought of its own three. All six are in
[`docs/thumbnail_concepts.md`](../docs/thumbnail_concepts.md).

Everything below the line is the prompt. Run it from an empty folder that holds only `script.md` (a copy of
[`song_video.md`](song_video.md)), `film.mp4` (the finished film), `sheets/` (a frame every two seconds), and `stills/`. Do
not include Claude's ideas, so that the advice is independent.

---

You are an art director who makes thumbnails for music videos on YouTube. Pitch **three thumbnail concepts** for the
finished video in this folder.

Read `script.md` first. Then look at `sheets/`, which shows the film in order, one frame every two seconds, with the first
frame of each sheet at the time in its filename. `stills/` has some moments at full size, named by their time in seconds.
`film.mp4` is the whole film, 5:46, and you can take any other frame from it with ffmpeg.

**What it is:** "Langer Atem", a techno song in German, in which the German verb tells its own history as one night in a
club that goes down through time. The three dancers are the vowels i (gold), a (red), and u (blue), as in singen, sang,
gesungen. People who might click: learners of German, fans of techno, and people who like animation made in code.

**Fixed, by the director:**

- The same themes and the same art style as the film. It should look like a frame of it, at its best.
- **No text at all.** No title, no words, no captions, no sign. YouTube prints the title beside the picture. The dancers wear
  a neon A and U and one has a dot for a head. That is costume, and it may stay, but no concept may depend on reading it.
- It will be drawn by code with the film's own tools: the dancers, guests, rooms, lights, and cameras that you see. New
  poses, new cameras, and new combinations are all possible. No image generators.
- The film's rules hold: no face for Cliff or his family, no pointed hoods, runes, eagles, or heroic warriors, and no straight
  raised arms on the Romans.
- 16:9. It is seen most often between 120 and 360 pixels wide, beside brighter thumbnails, on white and on black. YouTube
  covers the lower right corner with the length of the video.

**For each concept, give:**

1. A name, and the idea in one sentence.
2. The picture: who and what is in it, where each thing sits in the frame and how large, the pose, and the camera.
3. Color and light.
4. Which moment of the film it comes from, with its time, or that it is new.
5. What survives at 168 pixels wide.
6. Why somebody clicks.
7. The biggest risk, and how to avoid it.

Make the three truly different from each other, in idea and not only in arrangement. End by ranking them, with a reason, and
with any idea that you rejected and the reason, in a line each.

**How to work:** Look, think, and answer. Do not draw or render anything, do not search the web, and do not change the given
files. Check that a moment looks the way you say before you cite its time. Keep the answer under 900 words.
