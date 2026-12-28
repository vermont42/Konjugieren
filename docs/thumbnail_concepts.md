# Thumbnail Concepts

Six concepts for the YouTube thumbnail of "Langer Atem", three by GPT-6.3 Astra and three by Claude, made on 2026-12-26.
Josh asked for the film's themes and art style, and for no text, since YouTube prints the title beside the picture. Astra was asked
first, with [this brief](../plans/video_thumbnail.md), and Claude wrote its own three down before reading the answer.

**Status: the file to upload is `thumbnail_v2.jpg`, [J1, On the Sign](#j1-on-the-sign), which is Josh's own idea, of 2026-12-28.** It
replaces C3, Fourteen Arms, which he chose on 2026-12-26 and which is kept as `thumbnail_v1.jpg`.

Everything is in `~/Desktop/workspace/Video/work/langer_atem/thumbnail/`. The six concepts are `a1.jpg` to `c3.jpg`, each 1920 by 1080
and under a megabyte. `sheet.jpg` shows those six together, large and at 168 pixels, on white and on black, with YouTube's clock in
the corner. Josh ruled on 2026-12-26 that the neon A and U are not text.

## Drawing them

`thumbs.js` draws them with the film's own scripts, from `../film`, and changes none of them. All seven take about two seconds. From
the `thumbnail/` folder:

- **All, or some:** `bun server.js .` or `bun server.js . only=a2,c3`
- **The one to upload:** `bun server.js . only=j1` writes `j1.jpg`, and `thumbnail_v2.jpg` is a copy of it
- **The sheet:** `python3 sheet.py . sheet.jpg`

Drawing all of them writes over the JPEGs of 2026-12-26. A3 and C2 would then differ from them in a few places, because the film has
changed since.

The JPEGs are ignored by git, like the film. Bodies are brighter inside their outlines than in the film, because a dark dancer
turns into a black shape at 168 pixels. The picture fills the whole frame, without the film's bars.

## J1. On the Sign

**I sits on the neon sign over the club's door, under the moon.** Josh picked the moment from the finished film, and it is the only
one of the seven with the title in the picture.

- **From:** 5:43.67 in version 9, the last drawing before the lights go out. The pose is the film's.
- **What differs from the film:** There are no bars. The camera is closer and lower, so that the sign nearly fills the width and
  the moon is whole. I's gold is brighter. She sits 20 centimeters further left, so that her legs go around the stem of the T
  and "ATEM" can be read.
- **At 168 pixels:** The title can be read, and her yellow head stands out. She is small, because a title on one line limits how
  close the camera can come.

## Recommendation, before J1

**C3, now that they are drawn.** Before that it was A2. At 168 pixels C3 is one clear shape in the three colors of the film, and it
shows all three dancers. In A2 the lips and the light are as strong as expected, but the dancer is thin and gets a little lost.

**Second, A2,** which explains the title better than any other. **C2** has the clearest joke, but says the least about techno.

In the film, the frame at 1:17 is the mother breathing in, with I on her way into the mouth. As a still it looks like breathing
out, which is what A2 and C1 want.

**What differs from the pitches:** A2 has a few red and blue strands in the light. In C2, I is in the front row, so that no suit
covers her.

## Astra's three

As Astra wrote them, with letters added to the numbers. The three moments that it cites were checked against the film.

I’d pitch three different ways into the film. The first sells the invention behind the song, the second sells the sound of it, and the third sells the night out.

All three would use the full 16:9 canvas, without the film’s caption bars. Keep the lower-right corner expendable. I checked the source frames at 168 pixels wide as well as at larger sizes.

### A1. One Verb, Three Bodies

*Catch the instant a single dancer splits into three, before the three have quite come apart.*

**The picture.** A faces us dead center, elbows out, knees bent, her pointed shoulders high. Gold i springs out over her left shoulder and blue U over her right. Their hips still overlap behind A’s skirt, but their heads are well separated. All three are doing the same move. Straight-on camera, close enough to cut them off just below the knees. The group fills four-fifths of the width.

**Color and light.** Three overlapping cones of gold, scarlet and cobalt on near-black. Let the narrow white-hot bar across A’s eyes be the brightest thing. Keep the gold head a solid, delicious yellow.

**Source.** **2:23.25**, when i and U step out of A. A new, tighter staging, borrowing the alignment of the three bodies at **5:18**.

**At 168 px.** Three distinct heads, three colors, one unmistakable silhouette spreading apart.

**Why click.** Anyone who has learned *singen, sang, gesungen* gets the pleasure of discovering what that familiar sequence looks like. Everyone else gets an impossible dance move.

**Biggest risk.** It could look like a publicity shot of a trio. Keep the waists together and the outer bodies leaning away at alarming angles. The separation must look unfinished.

### A2. Riding a Breath

*A woman opens her mouth and a dancer comes flying out on a stream of gold light.*

**The picture.** Extreme profile close-up. The enormous red lips occupy the left third, cropped above the upper lip and below the chin. From the opening, the strands flare across the picture. Inside them, i flies headfirst toward the upper right, one arm reaching, one knee folded back. Give her nearly half the picture’s width. Camera exactly side-on.

**Color and light.** Cherry red, black plum, incandescent gold. Part the strands above and below i so that her dark body and floating yellow head have a clear patch of darkness behind them.

**Source.** **1:17.00**. This extraordinary composition is already in the film for a fraction of a second. Enlarge the dancer and simplify the strands.

**At 168 px.** Lips, a burst of light, a little person flying. The whole sentence is visible.

**Why click.** It makes you want to hear whatever sound could do that. It also gives *Langer Atem* a visual meaning that belongs to this particular song.

**Biggest risk.** The dancer disappears into the gold. In the source frame the upper bundle already crosses her shoulder. Give her silhouette priority over every strand.

### A3. The Fan Dance

*A lady in a powdered wig opens her fan, and a techno dancer answers with a fan of twelve arms.*

**The picture.** U crouches squarely in the middle of the red triangular room, knees wide, arms radiating almost edge to edge. At left, bring the woman in lavender forward, her pink fan open beside her cheek. At right, a spiky-haired raver with a glow stick. Both guests turn toward U. Low camera at the foot of the stairs, looking up. Crop the guests at the waist and U at the shins.

**Color and light.** Electric cyan against the vermilion staircase. Let the guests fall a stop darker. Keep the warm triangle directly behind U’s dark round head.

**Source.** **4:54.75**, the last drop. The arms, the fan, the wig and the raver are all there. Restage the two guests to make the visual joke explicit.

**At 168 px.** A blue human firework against a red tunnel. The period joke rewards a second look.

**Why click.** Techno fans get the drop in a single picture. Animation fans get a glimpse of what the choreography can do when anatomy is programmable.

**Biggest risk.** A tangle of limbs. Lose the other guests and leave a clean red gap between every pair of blue arms.

### Ranking

1. **Riding a Breath** — The most original image, the clearest little story and the strongest connection to the title.
2. **One Verb, Three Bodies** — The best identity for the song and the strongest invitation to German learners.
3. **The Fan Dance** — The most immediate promise of a great music video, though the historical joke needs more room.

**Rejected — U dancing on the tongue, 4:49.** Wonderful gag, but at thumbnail size the teeth make it look like a children’s dental video.

**Rejected — The microphone handoff, 5:22.** A lovely invitation once you know the dancers, but it gives away the ending for a relatively familiar image.

## Claude's three

C3 was called "One Verb, Three Bodies" too, until Astra's answer arrived with the same name. The phrase comes from the
script. Nothing else was changed.

### C1. The Long Breath

**The title, drawn.** A huge pair of red lips breathes out, and the breath is a river of light with the dancers riding in it.

- **Picture:** The lips and nose in profile fill the left third, cut off by the edge. The breath starts at one point between
  them and widens until it fills the right side. I, in gold, flies at the front, about half the frame high, reaching for us. A
  and U tumble behind her, smaller.
- **Color:** Near black behind, red lips, gold light, with one red strand and one blue.
- **From:** 1:16.9 to 1:18, where the mother breathes in the wind and then whispers. The film never shows all three dancers in
  the breath, so that is new.
- **At 168 pixels:** Red lips on the left, a gold blaze on the right, a small figure in it.
- **Why click:** "Langer Atem" means "long breath", so the picture and the title beside it explain each other.
- **Risk:** Lips alone can look like an ad for lipstick. The flying dancer has to be big enough to prevent that.

### C2. The Odd One

**The film's best joke, in one look.** Rows of identical gray regular verbs, and in the middle of them one gold dancer, singing
at the top of her lungs.

- **Picture:** Gray cube heads fill the frame from edge to edge, seen from a little above, all facing us with the same flat
  eyes. I stands among them, right of center, twice as large, with her head back and her red mouth wide open. The two nearest
  cubes have turned to look at her.
- **Color:** Everything is gray except her, and her light falls on the nearest suits.
- **From:** New. It joins the line of weak verbs at 2:18 with I's singing mouth at 2:45. The *-te* tags come off, because they
  are text.
- **At 168 pixels:** One gold circle in a field of gray squares.
- **Why click:** Everybody knows the feeling, and learners of German will get the joke about strong and weak verbs later.
- **Risk:** So much gray can look dull, and it says little about techno. Her light has to be strong.

### C3. Fourteen Arms

**The three dancers as one creature.** I sings in front, A's neon triangle and U's neon tubes rise behind her head like a crown,
and a fan of gold, red, and blue arms opens to both sides.

- **Picture:** Straight on, from the hips up. Her head is at the center, about a third of the frame high. Some fourteen arms
  spread as wide as the frame, each with a hand in a voguing pose.
- **Color:** Black behind, with neon in the film's three colors.
- **From:** 5:19 to 5:21, where the three stand as one, joined with U's fan of arms from 4:54.
- **At 168 pixels:** A gold head in a burst of three colors, and it is symmetrical, so it reads at once.
- **Why click:** It is the strangest and most danceable of the three, and it is also what the song is about: one verb, changing
  its vowel.
- **Risk:** The arms can tangle. Give each color its own sector, and leave black between the hands.
