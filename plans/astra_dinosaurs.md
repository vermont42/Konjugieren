# Astra's Dinosaurs

Brief for GPT-6.3 Astra, run through Codex, asking it to draw its own version of the dinosaur scene in the "Langer Atem" video.
Josh asked for it on 2026-12-27, after he had seen Claude's first version, so that he can compare the two. What became of both is
in [`song_video_build.md`](song_video_build.md) § The dinosaurs.

Everything below the line is the prompt. Run it from a folder that holds `film/` (the code of version 4, without Claude's scene),
`script.md`, `before/` (version 4's drawings 744 to 863), `before_sheet.jpg`, and `draw.py`. Do not include Claude's scene, so that
the attempt is independent. Chrome cannot start in Codex's sandbox, so `draw.py` leaves requests for a small service outside it.

---

You are an animation director and graphics programmer who makes music videos entirely in code. Redraw **one scene**, 1:03.2 to
1:08.8, of the finished video in this folder. Another artist is making a version too, and the director will choose. Work only from
this folder, and do not look for other versions elsewhere on the disk.

**The film:** "Langer Atem", a techno song in German, in which the German verb tells its own history as one night in a club that
goes down through time. `script.md` is the whole script. `before_sheet.jpg` shows the scene as it is now, a drawing every quarter
second, and `before/` has every drawing at full size, by number, 12 to a second. The line is "gut vier Milliarden Jahre sprach man
nicht", "for over four billion years, nobody spoke". At present a dinosaur looks in at the door of the empty club and leaves.

**What the director wants instead:** his song grew out of Terrence Malick's "The Tree of Life", and he wants to recreate part of its
dinosaur scene. In the film a hunter finds a plant eater lying on a riverbank, puts a foot on its head, looks at it, lifts the foot,
and lets it live. He wants the moment when **the carnivore is looking down at the herbivore, not eating it. But make them smile at
each other, with an animated heart showing their love.**

**The place and the animals, as the film shows them:**

- A shallow river in a valley at dawn. Dark conifers on both sides, a misty ridge and a low hazy sun in the gap between them, bright
  water at the left, and a bank of wet round stones at the right and in front. The wide shot has the hunter standing at the right.
- The hunter stands on two legs, slender like an ostrich, with a long neck, a small narrow head, small arms, and a long level tail.
  Its body is brown and mottled, its neck is ringed, and its head is teal.
- The plant eater is young, green, and low on the stones, with a short blunt head. **It is much smaller than the hunter,** about half
  its size. Its crest is a flat, rust-red blade of bone that grows from the whole top of the skull and sweeps back to a point.
  **The crest must not look like an ear.** The director has already sent back a version for these two faults.

**Fixed:**

- Everything is drawn in code with the film's own tools, and looks as if it belongs to this film. No image generators.
- **Verses in this film never cut.** The scene has to be reached and left by one unbroken camera. How is up to you.
- Drawings up to 757 and from 826 on must stay exactly as they are, so the camera, the door, and the people who come in at 1:07.6
  must be where they are now by then. The end of that range is why `CAM_B` keeps its keys from 67.7 on.
- The black bars and the caption stay as they are. Keep everything that matters between y = 104 and y = 976.
- At most one flash per beat, and never more than three in a second.
- Both faces, both smiles, and the heart must read on a phone, at 12 drawings a second.

**The clock:** the words are gut 63.95, vier 64.35, Milliarden 64.60, Jahre 65.27, sprach 65.85, man 66.28, nicht 66.56 to 67.07. The
beats are 63.59, 64.02, 64.45, 64.88, 65.31, 65.74, 66.17, 66.59, 67.02, and 67.45.

**The code:** `film/verse1.js` has the scene (`firstRoom`, `dinosaur`, `doorLeaf`, `CAM_B`), `film/kit.js` has the camera, the brush,
the glow, and the grain, and `film/acting.js` has `through`, which draws inside a shape. Put your drawing in a new file,
`film/dinos.js`, load it in `film/index.html` before `verse1.js`, and change as little as you can in `verse1.js`. All the scripts share
one global scope, so a name that two files declare stops the page. A drawing may depend only on its time, so use the seeded `rng`.
The lines in these files are long, and a `//` comment hides the rest of its line.

**To see your work,** use `python3 draw.py`, whose first lines explain its three forms. You cannot start a browser yourself. Look at
the drawings with your image tool, at full size and also in order, one by one, because most faults show only in one of the two.
Compare drawings 744 to 757 and 826 to 863 with `before/` at the end: rendered with `draw.py NAME render 744:120`, they should be
identical, byte for byte.

**How to work:** decide what the scene is about before you draw. Give the two animals character and weight. Do several rounds of
looking and repairing. Stop when it is good, after about 40 minutes at most. Do not search the web. End with `notes.md`, under 250
words: the idea, the timing, what you would still improve, and what you checked.
