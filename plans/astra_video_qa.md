# Astra's QA Pass on the Video

**Run on 2026-12-27.** The results are in [`docs/video_qa.md`](../docs/video_qa.md), and versions 8 and 9 of the film came of them. The upload
described below did not work over a weak connection. To run another pass, use the scripts that the results describe.

How to have GPT-6.3 Astra watch and listen to the finished "Langer Atem" video and report small faults. Josh asked for this on
2026-12-27, after he approved version 7. It assumes no memory of the session that made the film. For the film itself, read
[`song_video_continuation.md`](song_video_continuation.md) first.

**What Josh wants:** a review that uses both picture and sound. No suggestions for major changes. Additional visual jokes are
welcome but not required.

## Use the API, not Codex

Astra accepts audio directly, and it reads video with a tool called `video_read`, which picks its own time ranges and frame rates.
Both work in OpenAI's Responses API. On 2026-12-27 no way was found to give Codex a video or a soundtrack: `codex exec` attaches only
images, and its feature for sound was listed as "under development". Read these before writing any code, since they may have changed:

- https://developers.openai.com/api/docs/guides/tools-video-understanding.md
- https://developers.openai.com/api/docs/guides/audio-understanding.md
- https://developers.openai.com/api/docs/models/gpt-6.3-astra.md

**Cost.** This is billed to API credits and not to Josh's ChatGPT plan. The first estimate was $10 to $20. Input is $8 for a million
tokens and output is $40, and a request with more than 272,000 input tokens costs more per token. A picture of 768 by 432 is about 400
tokens, and a minute of sound is billed as 1,200. Measure the cost of the first minute of the close pass, work out the total, and
**ask Josh before going on if it would pass $25.** `~/.claude/skills/gpt-image/.env` holds an `OPENAI_API_KEY`. Load it without printing it.

## Prepare

1. **The film** is `film_v7.mp4`, in `~/Desktop/workspace/Video/work/langer_atem/film/`. It is 1.1 GB, and an upload may be 512 MB at
   most. Make a copy at 1080p for review in the scratchpad, with the sound copied and not compressed again:
   `ffmpeg -i film_v7.mp4 -c:v libx264 -preset medium -crf 20 -maxrate 9M -bufsize 18M -c:a copy review.mp4`
2. **Upload it** with `purpose=user_data`, and set it to expire after a day in case the last step is forgotten.
3. **Gather what Astra may read:** the script (`plans/song_video.md`), the lyric with its subtitles (`docs/song_lyrics.md`, § Lyric
   and § Subtitles), and `film/captions.json`. Leave out the build plan, the journal, and any doubts of your own, so that the review is
   independent.

## The passes

1. **Trust test.** Ask when three things happen, without giving the answers: the stamp comes down on the lens (2:20.7), Luther's hammer
   hits the nail (4:31.4), and the sign over the door goes dark on the last boom (5:43.75). If Astra is off by more than a quarter of a
   second, treat all of its times as approximate and say so in the report.
2. **The whole film,** at about one picture a second with all of the sound, for story, pace, and continuity.
3. **The close pass,** in pieces of about a minute that overlap by five seconds, with the sound. The film has 12 drawings a second, so a
   higher rate shows nothing new. Ask for 12 in the hooks and in what is new in version 7: 0:42 to 0:55, 1:05 to 1:16, 3:39 to 3:44, and
   4:23 to 4:34. Four a second is enough elsewhere.
4. **Coverage.** A read can return only pictures or only sound, even when Astra asks for both. Log every `video_read_call` with what came
   back, and repeat any stretch that is missing either one. The report must say what was seen and heard, and at what rate.
5. **One list.** Give Astra its own findings from all of the pieces, and ask it to merge, rank, and cut them to 15.

## Afterward

- **Check every finding** against the drawings in `drawings_v7/`, whose number is the time in seconds times 12, and mark it confirmed,
  wrong, or a matter of taste. Claude cannot hear. Measure a finding about sound where that is possible, and otherwise leave it to Josh's ear.
- **Write `docs/video_qa.md`** with the findings, the verdicts, the jokes, the coverage, and the cost. List it in
  `docs/project_structure.md`, and add an entry to `docs/blog_notes.md`.
- **Change nothing in the film** until Josh chooses.
- **Delete the upload** from OpenAI.

Everything below the line is the prompt. Send it with every pass, and add one sentence that says which stretch to review.

---

You are doing quality assurance on a finished music video, just before it is published. Watch it and listen to it. Judge picture and
sound together, because much of this film depends on things that land on a beat or on a word.

**The film:** "Langer Atem", 5:46, a techno song in German. The German verb tells its own history as one night in a club that goes down
through time. The three dancers are the vowels i (gold), a (red), and u (blue), as in singen, sang, gesungen. The script, the lyric, and
the English captions are attached. Every frame is drawn in code, except one illuminated letter at 4:25. An earlier session of your own
model drew the dinosaurs at 1:04. Do not go easy on them, or on anything else.

**The film is finished, and the director likes it.** He wants the small faults that he and its makers can no longer see. Do not suggest
new scenes, new cuts, new timing, another font, another staging, or any change to the song. Every fix must fit inside a shot that exists.

**Look and listen for:**

1. **Sync.** Cuts, footsteps, the cart at 1:11, the stamp at 2:20, the hammer at 4:31, and mouths, against the beat and the sung words.
2. **Sound.** Clicks, dropouts, distortion, a sudden change of level, or an ending that is cut off.
3. **Words.** Captions that come early or late, or say something other than what is sung. Spelling, in German and in English. Lettering
   that is hard to read.
4. **Picture.** Hands, feet, and limbs that look wrong. Things that pop in, vanish, or pass through each other. A rough join where a verse
   should flow without a cut. Anything important that is hidden, too dark, or too small to read on a phone.
5. **Meaning.** Anything that a viewer could misread, above all as offensive or cruel.

**Already decided, so not faults:**

- The verses never cut. The hooks cut on every vowel, and their words are white with one colored vowel.
- The mirror ball at 1:03 is brief, and the door at 1:07 is closed for only a moment. Both leave more time for the dinosaurs.
- The sign over the door, the shields and the ticket of the Romans, and the name on the window have lettering of their own. All the rest is in
  the font Federo.
- Nobody in the verse about Cliff, 3:32 to 4:10, has a face. That verse is quiet, dark, and slow on purpose.
- The monks at 4:23 copy Luther's German, though he comes later. They also look a little like DJs, and the director enjoys that.
- The snail, the wet senator with his umbrella, and the forty identical weak verbs are jokes, and they stay.

**Report at most 15 findings, the most serious first.** For each one give the time, to a tenth of a second if you can; what you saw or
heard; whether it is a fault, a rough edge, or a matter of taste; how sure you are; and the smallest fix. Say whether you noticed it with
your eyes, your ears, or both. If you did not see or hear something well enough to judge it, say that and do not guess. "Nothing wrong
here" is a good answer, and a short true list is better than a long one.

**Then, only if you have good ones, up to three visual jokes.** Each must fit into the background or the margin of a shot that exists,
without changing its camera, its timing, or what it is about. Put none in the verse about Cliff or in the dedication at 5:38. No joke may be
at the expense of a people, a faith, or the dead. Zero is a fine number.
