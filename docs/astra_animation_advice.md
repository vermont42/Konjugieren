# Astra's Animation Advice

GPT-6.3 Astra's advice on animating the video in [`plans/song_video.md`](../plans/song_video.md), run on 2026-12-25
with the brief in [`plans/astra_animation_advice.md`](../plans/astra_animation_advice.md). It saw the script, the
ten-second test, and some stills, but not how the test was made. Decisions come first, and the advice follows as Astra
wrote it. It cited no outside sources. Its three prototypes are in
`~/Desktop/workspace/Video/work/langer_atem/astra_proofs/`.

## Decisions

These are Claude's. The ones that change the script wait for Josh, in
[`plans/song_video_build.md`](../plans/song_video_build.md).

| Advice | Decision |
|---|---|
| Write foot contacts first, with separate heel, ball, and toe, and shift the hips over the loaded foot | Accepted. The test pinned the feet but had no weight |
| Give each hand a job: one makes a frame, and the other changes it | Accepted. It is the best idea in the document |
| Aim a hand that covers the face at what the camera sees, not at the head | Accepted. The prototype measured the error |
| Hands with a real palm, thumb, and knuckles, and a small library of shapes | Accepted |
| A moving shoulder blade, a bending spine, and a neck with two joints | Accepted. This is the cure for the mannequin look |
| Write dances as text, one line for each part of the body | Accepted, and simpler than the test's list of poses |
| Its keys for a walk, turn, spin, dip, and jump | Accepted as starting points |
| Move the dancer and the camera on separate curves | Accepted. The test did so by luck, and Astra measured it |
| Three levels of detail for crowds | Accepted |
| Block the whole film in rough form first | Accepted. The plan already said so |
| Sheets of every drawing, a second fixed camera, and plots of each joint | Accepted |
| Change each caption on the cut | Accepted. In the test, "klingen" appears one drawing early |
| Check every vowel against the recording before cutting | Not needed. Josh watched the test, which cuts on the beat, and said that the cuts land |
| Mark the i in the infinitive in red as well | Declined. The app marks only the letters that change |
| Rebuild the renderer in WebGL, with depth | Not yet. The test's canvas made the look that Josh approved, at a third of a second for each drawing. Crossed limbs are its weak point, so test that first and switch only if it fails |
| Cheaper versions of the five riskiest shots | Recommended to Josh. Most are better jokes, too |

## The advice

### 1. Dancers

**Make a promise with the hands and keep it through the camera move.** In the gold shot, the first big shape invites us in. Five drawings later she shuts the door on us with her palm. That change of attitude is the part I would spend the film's animation budget on.

**Evidence.** I read the script, stepped through all 142 drawing pairs in the 284-frame movie, checked the two strips and ten full-size stills, and used the supplied word and beat data. At 480 × 270, the median mean absolute luma change within a pair was about 0.005 on a 0–255 scale, between drawings 18.3. Hold the *whole composite* on twos. I use **T** for zero-based local test drawings and **D** for zero-based master drawings. No outside sources opened. The original method, camera parameters, skeleton and actual vowel nuclei are unknown. All dimensions, lens choices, thresholds and performance targets below are my proposals.

| Test | What I see | Direction to keep |
|---|---|---|
| T62–71, I | Mouth fills frame, palms burst out, big V by 64–65. One arm scythes down as the other stays up through 68. Both fold in at 69, one over face, one across waist. Room still moves through 71. | Open, disagree, conceal. Give the audience three exposures of the answer. |
| T72–82, A | Tiny figure beyond a sloped lip, quick lunge into the space under her, elbows square by 74–75, open again by 77. Knees frame the torso. Hem keeps changing after the arms arrive. | Get low *before* pushing in. The near knee is a foreground shape. Keep the second arm break big enough to read between the knees. |
| T83–102, U | Lean, frame brow and breast at 87–88, lifted knee, sudden low wide base at 92–93. A fan fills in behind her. The real hands stay on the thighs through 96, then rise. | The extra arms bloom while the principal hands are conspicuously occupied. Keep the second release at 97. |
| T103–141 | Overhead gold swing, low red counter-angle at 114, blue from above at 124. One body gives way to six around a hole at 133–134. | Repeat a verb with a new spatial rule. The second blue shot pulls away from the dancer. |

#### A rig designed for these silhouettes

I would pose in 3D and design the final contour in the shot. Use height H = 1, Y up, +Z toward the front camera, sides named on the performer. The root travels on a floor path. A second control moves the pelvis relative to it. These are rest lengths, before perspective.

| Control | Starting value in H | Design decision |
|---|---|---|
| Ankle, hip, sternum, head center | heights .045, .54, .795, .936 | Leave some knee bend. Let I's dot part company with the neck by up to .04. |
| Thigh, shin, foot | .268, .260, .14 | Model the heel, forefoot pivot, toe and visible sole independently. |
| Upper arm, forearm, wrist to middle tip | .176, .167, .12 | A long fashion hand, enough forearm to cut back across the face. |
| I | head diameter .116, shoulder/hip socket spans .18/.10 | Thread waist, displaced dot, long reaches. She gets to the thought early, then withholds it. |
| A | .105, .245/.125 | Triangular porcelain collar points, a high hard shoulder line, heavy flaring train and wide second position. She stamps and arrests. |
| U | .135, .205/.155 | Curved sides, pleated bell and clean space inside the U. Lead with one shoulder, finish with a whole-body ripple. |

Build sacrum → lumbar → lower ribs → sternum → neck base → skull → separate icon/face. Each side gets a sliding clavicle/scapula, ball shoulder, elbow hinge, upper and forearm twist, wrist, cupped palm and thumb plus four articulated rays. Legs get a hip ball, directed knee, ankle, foot roll and toe hinge. Keep costume, neon letters and arm fan on their own sockets. One skeleton, three rest shapes and three ways of spending the beat.

**Author** foot placements, transfers of support, root path and unwrapped yaw, pelvic tilt, rib translation/turn, clavicle reach, neck line, gaze, wrist paths, palm facing, elbow/knee direction, finger shapes and the odd impossible silhouette. **Solve** lengths, contacts, reach, secondary motion and visibility. Use forward rotations in free arcs, position targets at stops and touches. At a switch, capture the current solved transform in the destination space, then blend over 1–2 drawings. Never interpolate between a world vector and a face-local vector as if they shared a basis.

For either elbow or knee, let S be the socket, T the target, a,b the bone lengths and P a direction chosen by the animator.

```text
u = normalize(T-S)
p = normalize(P - u*dot(P,u))
d = length(T-S)
x = (a*a - b*b + d*d) / (2*d)
joint = S + x*u + sqrt(max(0,a*a-x*x))*p
```

Check reach first. When nearly straight, carry the previous bend plane forward and blend toward the requested pole as the limb folds. Preserve its sign through foreshortening. If the ankle won't reach, move the hip into the intersection of the two legs' reach volumes or shorten the step. For a hand, bring the clavicle forward, change the target depth, then consider up to 3% deliberate stretch on a single accent. Log every exception. A clipped solver that silently lets a planted toe move will ruin a long take.

#### A score the next model can edit

Use a tiny line grammar, one track per line. Resolve named poses from a compact library of joint angles, local points and hand shapes. Keys inherit only within the same track. Expand mirrors, repeats and phase offsets into an inspectable list of absolute drawing numbers. Store per-shot fixes as sparse overrides. Here is a two-beat version of the idea from T62–71, with my own step. Times in the body are drawing offsets. The next shot starts at +11.

```text
phrase veil  actor=I  start=beat[192]  side=performer
grid       0=beat  3=and  6=beat  8=and  11=out
contacts   L.flat[0,8)  R.flat[0,2)  R.flat[6,11)  R.carry_out
feet       R 0=back  3=pass_high  5=reach  6=plant(-.115,0,.175)
pelvis     0=receive_L  1=down  3=over_L  6=catch_R  7=deep  9=over_R
chest      0=left  3=twist(+23)  5=through  7=twist(-20)  10=lift
arm.L      0=high  3=V.fan  5=crown.edge  6=face.cover  8=brow  10=peel
arm.R      0=fold  3=V.fan  4=cut_out  5=hem.edge  6=waist.blade  10=ribs
head       0=sing  3=look_lens  5=turn_away  6=hide  8=peek
override   6..10 L.wrist=screen(dot,veil_curve) depth=.091H pole=out_down
```

Define a hand target by **space, anchor, offset, palm normal, middle-finger axis, shape, pole and path through the last breakdown**. For example, the left hand can travel in sternum space, briefly lock to the projected dot, then leave in an arc about the elbow. For the opposite side swap anatomical names, reflect local X, rebuild handed bases, reverse yaw and roll, preserve text orientation. A compiler should reject duplicate keys after rounding, undeclared support gaps, stale locks and incompatible hand targets. On collision, keep the hit and preceding silhouette, drop the least important in-between.

For an eight-count, write a movement argument before coding it. Counts 1–2 offer both palms then hide. 3–4 hold one elbow as a shelf, turn the other hand like a page, let the eyes escape. 5–6 repeat the frame down at the hip during a low traveling step. 7 wind the arms in, 8 turn and land with the original frame upside down. Let I tease, A slice each corner square, U carry the same path down the chain in canon. A shared phrase helps sell one narrator.

#### Drawings, beats and vocal cuts

One drawing is 83⅓ ms. At exactly 140, a beat is 36/7 drawings, a half 18/7, a bar 144/7. A seven-beat span is 36 drawings. Accumulating fives loses a drawing every seven beats. Interpolate *the actual beat times* before rounding.

```python
import math
beats = [t for t, count in timing["beats"]]
def D(t): return math.floor(12*t + .5)
def grid(i,f=0): return D(beats[i] + f*(beats[i+1]-beats[i]))
```

Beat index 192 is 82.45002 s. The next four beats and their halves give D989, 992, 995, 997, 1000, 1002, 1005, 1007, then 1010. The extra drawing can land anywhere. Use the beats for changes of support or level and the halves for arm *accents*. A palm turning over or the eyes appearing between two fingers can be a whole accent.

| Drawing relative to a major hit | What I would draw |
|---|---|
| −3 | Keep the last hand picture. Start moving pressure and gaze. |
| −2 | Anticipate 8–12% opposite the coming reach. Compress and fold the wrist. |
| −1 | One designed passing silhouette, elbow leading, hand edge-on, about 35% along the arc. |
| 0 | Snap the remaining distance to a completely legible hand and foot picture. |
| +1 | Stop the palm if touching. Let the chest travel another .01–.02 H or free fingers rotate 5–10° past. Absorb in hip and knee. |
| +2 or +3 | Settle on the half beat. A small wrist flip or a newly visible eye. |
| +3 to +5 | Keep the big angle. Let breath, head or train finish while the next transfer begins. |

These overlap. For a two-drawing half, draw hit → bent passing shape → next hit. For three, add a hold or a delayed fingertip. Never squeeze the whole table into each half. On the six-drawing beat put the extra exposure where the audience should look. On a cut, do the incoming anticipation in preroll and share its direction with the outgoing shape.

#### Weight, travel and the floor

**Start with the contact sheet in the literal sense.** Write the heel, ball and toe locks on the floor before posing above them. For a moving cart or a roadie's shoulder, save each target in that support's local frame. During a roll, solve ankle = locked point − rotated ankle-to-pivot vector. Transfer at the instant both pivots agree. Double support for one drawing is usually worth the cost. Put a sharp little occlusion shape underneath the loaded shoe. Leave air under the other. The big soft spotlight in T106 can't tell us which foot is working.

For a cheap diagnostic, average segment centers with weights .50 trunk/pelvis, .08 head, .05 each arm, .16 each leg. Ignore the weight of neon copies and graphic hair. During a sustained balance, project that point onto the floor and check against the hull of the loaded contacts. Try to keep it within about .02 H of the hull. Shift the pelvis .04–.09 H toward the stance side and counter with the ribs. A fast turn or a fall can take it outside. Inspect whether the *next* foot catches that trajectory. Never attract the pelvis to the midpoint of two feet every frame.

| Move | Keys I would actually write |
|---|---|
| Runway walk, 5 intervals | 0 front foot lands near centerline, rear ball still down. 1 lower pelvis .03–.05 H and release rear heel. 2 knee passes close, toe clears. 3 stance leg grows tall, free hip swings through. 4 reach from the thigh with toe pointed. 5 new contact .20–.30 H ahead. Alternate hips about 8–14° in yaw, opposite ribs. On the two “Schritt”s use D872 and 879, seven drawings apart. Spend the difference on resistance to the cart. |
| Low traveling step | Drop over one bent leg. Keep the torso high while the other foot flicks forward on the half. Retract under the hip and switch support on the beat. Use two of these duckwalk accents under a completely calm, level hand frame. Show at least one in side silhouette. |
| Quarter turn | Step across, unlock heel, fix ball, rotate pelvis about it through 0°, 18°, 65°, 90°, set the other foot, lower heel. The knee follows the toe. Carry facing separately from path direction, so she can strut backward. |
| Full spin | Two beats can include wind, turn and stop. Example unwrapped yaw in degrees at +0…+10 is −32, −38, 0, 40, 105, 190, 270, 324, 355, 367, 360. Pull hands in during the fast middle. Open them to brake. Spot the lens, let the head lag, whip it ahead near the back view. Plant the recovery foot on 355. Use an asymmetric highlight, a bent free knee and the train to identify direction. |
| Dip, about four beats | 0–4 finish a turn over the supporting forefoot, other leg reaching. 5–8 fold the support leg under and sweep the extended heel out. 9–10 bring the outside hip and a bracing hand or forearm to the floor, open ribs back, one leg long and pointed. Let the head and hair arrive last. 11–14 hold the diagonal and frame the face above it. 15–20 turn onto the hip, gather the foot underneath and press up. Key the floor pose first. Change supports explicitly. Give the head clearance and keep a wedge of floor visible under the arch. |

**Jump.** Key a low anticipation for two drawings and one long extension off the ball. For equal launch and catch heights and N airborne intervals, set T=N/12, vertical lift of the mass center to `g*T*T*u*(1-u)/2`, u in [0,1]. Six intervals give .307 m at the apex using g=9.81 m/s², roughly .17 H for a 1.8 m character. Keep horizontal velocity through flight. Draw the legs up *under* that arc. Recompute the pelvis so the changing limbs don't lift the mass twice. At contact 0, ball touches and stops sliding. +1 heel arrives and pelvis compresses .07–.10 H, +2 deepest rib follow, +3–5 spring into a different pose. An entire preparation, flight and recovery won't fit every ten-drawing hook. For “springen”, cut from I's launch to A already crossing the lens to U's receding chain and catch. One jump shared by three bodies.

#### Hands and the rest of the acting

**Write a sentence with two hands.** One makes a place, the other changes its meaning. A flat blade under the chin, a vertical forearm at the temple, a ninety-degree wrist break to close the rectangle. Leave a window. Slide the chin through it. Hold one fingertip in place while the elbow goes from down to out, then exchange top and bottom on a single crossing drawing. Show palm, edge, back. Run the same sequence against the hip for the next line. Five spread spikes on every count read as jazz hands.

* Build a tapered palm wedge, opposed thumb with a visible web, four unequal knuckles on an arc, two or three tapered phalanges per finger and a separate nail sliver. Middle length 1, index .90, ring .94, little .69. Move fingers as index, middle/ring, little, thumb groups. Save fan, blade, broken wrist, pointing, pinch, hook, fist, soft curl and edge views. Hand keys include which surface faces us. Roll the forearm to turn the palm.
* For a flick, let the elbow carve, wrist lag, then reverse the wrist as the fingers open. Lead with index, let little finger finish one drawing later. Pose negative shapes between the thumb and index and between the two hands. At hook size check these at 480 px wide. Group fingers if the gaps close. In the “muss” point show the bent fingers and a thumb around a foreshortened pad, let one sliver of index side survive. A circle filling the lens alone could be I's dot.
* Compose around a **projected landmark**. Given eye E, forward unit F, desired face-plane mark M at depth z = dot(M−E,F) and a hand .09 H nearer, put the wrist at `E + (M-E)*(z-.09*H)/z`. Then solve back to shoulder. For a fingertip lock subtract the oriented wrist-to-tip vector first. Constrain depth and ease the offset in and out. Keep the head motion independent so the hand can actually reveal it.
* In U's fan, store six additional pairs on a rear arc with progressively rotated target directions, one clear wedge between adjacent tips. Unfold inside-out over 2–3 drawings. Stagger fingers in groups, dim the back rank, keep the primary pair bright with all five digits. Give the fan a clean hold. At distance simplify it into one pleated crown. Do not give twelve copies equal acting privileges.

**Proof.** Twelve poses in two views (`phrase.png`) and the runnable solver (`phrase.py`) use one set of world joints. On +6 through +10 wrist keys applied in fixed world axes missed my chosen screen mark by .69, .80, .91, 1.06 and 1.26 head radii on the high camera. The ray correction keeps the wrist on the intended locus. The high view covers the mouth while the locked view puts the same fingers up at the brow. The coded flat contacts had zero ankle/toe drift and lengths held to numerical precision. This establishes the geometry only. This blocking study uses a simple paint order, approximate palm shapes and no dynamics.

**Break the torso rhythmically.** Move the sternum sideways .02–.05 H while the belt stays put. Distribute twist through the waist and upper ribs, for instance 30/70. Shorten the compressed flank, lengthen the other contour. When a hand goes overhead, slide that shoulder up and forward .02–.035 H, rotate the shoulder line 8–18°, leave room at the other ear. Pull the opposite shoulder back on a cross-body hit. Keep one armpit open in silhouette. Start a challenge with eyes, then nose or dot tilt, then sternum one drawing later. Reverse that order for a recoil. Give the neck two pivots so the chin can travel forward while staying level. The side of the pelvis taking weight rises as the free side releases. A held pose may breathe by .005 H and turn a wrist without unsetting its main diagonal.

**Late cloth and hair.** Use 8–12 radial strips on A's train, 6–8 pleats on U, three tapered locks on any swinging hair. Key a rest curve and a wind shape. Sample the root direction at delays of 0, 1, 2, 3 drawings down a strip. Add a small deflection opposite root acceleration and a hand-keyed overshoot at stops. Transform back into the current root frame, project each segment to its length, push outside thigh capsules and above the floor twice. Keep the top seam attached. For a spin use delayed *unwrapped* yaw. Cache a lead-in, or evaluate the same past poses on demand, so out-of-order renders match. Let A's hem reverse after her shoulders as at T77–82. No random flutter on a still body.

**Can the faces take a close-up?** The mother's profile at T14/28 can. It has lip planes, a wet highlight, a tooth, a jaw contour and a graphic action. I would give the dancers a short confrontation. Several seconds of naturalistic lip acting would exhaust the existing marks. I's black O easily reads as one giant pupil. Show it close, flatten for closure, open to a narrow singing slit, show a tiny tooth or lower-lip crescent, then pull far enough to see the hand answer it. A acts with the cant, length, blackout and re-ignition of the visor. Move a reflection *against* the turn. U's two crescents need independent lids and a small look to lens before they close. Build front, three-quarter and profile curve sets on a shallow head surface. Key the mouth on the stressed sound, closure a drawing early. Save details for when the head is large. Keep Cliff and family entirely faceless.

#### Foreshortening and ink

Use tapered oval sections through shoulder, biceps, elbow, forearm and wrist, bridged by bend-dependent rings. Do the same at hip and knee. Push volume to the outside of a bend and put one short fold on the inside. Bias a close hand's width or swing a pole a few degrees in screen space when needed. T119 is the warning case. Both hands disappear into the thighs while bright trails advertise where they went. Bring one palm **over** a kneecap, kick the opposite elbow clear and leave a triangular gap to the waist.

Rasterize opaque shapes with depth, normals, performer ID and part ID. Ink the visible union at its exterior. Inside it, draw on significant depth jumps between unrelated or crossing surfaces, plus a short whitelist of designed creases. Suppress adjoining shoulder/upper arm and thigh/knee seams unless genuinely folded over. Place the stroke on the owning visible surface, depth-test neon trim and clip a rear limb's rim at the crossing. A whole-arm sort cannot handle a hand in front of the face with its elbow behind the chest. Clip triangles against the near plane before projection. If entering a mouth, hand or skirt, switch to a designed interior silhouette while it fills the picture. Never send a joint through zero depth and hope the outline survives.

### 2. Many bodies at once

Use the same choreography compiler at three resolutions. Above roughly 180 projected pixels give featured figures full joints and hands. At 60–180 px instance a simplified torso and tapered limbs with a small set of palm silhouettes. Below that use code-drawn silhouettes in an atlas of eight facings and 8–16 sampled poses, then merge the farthest ranks into moving bands. Bucket by pose, view and costume. Include a separate depth for the rows, plus a small hysteresis band when changing detail. Do the switch during an occlusion or a held pose. Keep true depth for near figures passing the camera.

* **Forty weak verbs.** Construct one gray mesh and exactly forty persistent IDs on a folded queue spline sampled at equal arc length. Carry one bit of state for who has been stamped. Start with military sameness, even the same idle chin angle. A single gap propagates back as they all take one prim half-step, delayed by rank. One polite hand raises a ticket. In the last drop let the same movement turn into a shoulder pop and keep the tags. The joke is that the queue has choreography.
* **Three legions.** Three separated streams with three leading shields, three different stripe counts and three clean lanes of light between the columns and forest edges. Continue ranks offscreen. Use one marching cycle with a common heel hit and a slight delayed shield bob down the file. Hide ranks with real trunk depth or an animated traveling matte. Leave the exit conspicuously empty. A loose helmet rolls into that space. No battle imagery.
* **Last drop.** Assign everyone to rings or wedges around the six-body motif in T139. Give the senator one unmistakable wet umbrella, monks round lowered hoods, the legion one shield wave. Put the snail near the lens on a rail. Group the grays by tag. Near guests can do separate business, the rest share two or three phrases with phase offsets of 0, ±1 drawing by cluster. Snap all clap contacts together at D3869 and following beats, vary only the preparations. Darken the zone behind the lead's hands. Preserve the empty center of the last overhead picture. The readable unit at that height is a sector.

### 3. Unbroken shots

**One view, many small sets.** A 40-second take is 480 drawings. The first one here actually spans about 55 seconds, D331–988 inclusive. Design a strip of 6–10 key compositions per 40 s with a few very fast passages *between* sustained pictures. Give each passage a traveling subject such as the dot, a rim, a rolling wheel or a hand. The camera can move violently if the viewer knows where to look next.

Each section exports the camera transform and velocity, lens, roll and roll rate, actor roots and contacts, plus the projected position, scale, tangent and depth of the shared object. Build adjoining sets about that object. Overlap them for 6–12 drawings. One camera clock runs through both. Stream the previous set away only behind an occluder, through an aperture or outside the frustum. No visible edit or full-frame dissolve. Where scale changes, treat the aperture as a portal and map the camera and its velocity through the same similarity transform. A shared contour at rest for even one drawing can expose a join if it was accelerating before.

**Camera recipe.** Draw a floor plan, then key the target's screen coordinates and size as well as the track. For a subject of transverse size h filling p pixels vertically, start at depth `f_px*h/p`, where `f_px = 436/tan(verticalFOV/2)` for the test's 872-line picture. Dolly to change parallax. Keep focal length mostly constant within a move. Use a cubic Hermite path with shared nonzero boundary velocities, a distance lookup table and an authored distance-versus-time curve. Parallel-transport the prior right vector perpendicular to the new view direction, then apply explicit unwrapped roll. A world-up look-at can flip directly overhead. Use modest aiming corrections to hold the speaking hand or face. Let the subject leave center on purpose.

| Shot family | Screen evidence | My first blocking pass |
|---|---|---|
| I | Gold head width falls from roughly 15% to 10% to 7.5% of picture width at T63–65. | About 45° vertical field, above and close. Race backward, decelerate early enough for the face cover. In the overhead variation lock the gold floor disk near the middle and swing the torso across it. |
| A | T72–76 reveals the underneath of the skirt in about a third of a second. T114 approaches from the other slant. | Start .04–.09 H above stage, about 65° vertical, 15–25° bank. Rush from outside a foot to just inside the stance. Unbank against a bent elbow. Let a passing triangle change the light. |
| U | At T83 the runway is a diagonal pointing at the light. By T96 it is close to axial. | About 35–45° vertical. Track from afar, drift across the axis. Give the nearest rings real spacing so their edges overtake us. Put the face just clear of the bright rim. Reverse the scale change in the well. |

**A measurable counterpoint.** The stripe analysis (`clapper.py`) samples two annuli outside I's disk and finds the best angular alignment between successive drawings. For T103→113 the inner ring gives approximately `−15 −41 −57 −34 −10 | +10 +37 +58 +41 +13` degrees per drawing, clockwise positive. The other annulus agrees within a few degrees. Repetition, perspective and partial occlusion make these estimates of **image motion**. They cannot tell us what rotated in 3D. The head is farthest left at T106, about 11.5% of screen width left of the disk center, already swinging back while the stripes still go left. The stripes reverse near T108. At T111 the head is 11% of width to the right. I would fit separate curves to those offsets and the room roll. Driving both with one sinusoid destroys this passage.

#### The route I would build

| Master drawing or stretch | Handoff and staging |
|---|---|
| Before D331 | Descend from the Moon to a wet reflection on the crank. Follow the crank to the player and door. Keep the door still while the sign writes. The last stroke lights the door jamb. |
| 331–495 | The opening door uncovers a descending rail. Use the eight bars to establish, pass six silhouettes and empty the stair. Each landing gets one era-defining head or gesture. A near newel post wipes the material change while the rail and fall speed remain continuous. |
| 496–649 | Increase intervals between bodies, then remove them. Take away walls, then the rail, decelerate toward the last pin of light. Relock exposure before it grows. The dot keeps its screen position while her body steps underneath. |
| 650–728 | D661 hat tip. Come around the open elbow as it becomes a lapel. D688 draw apart two edges of the coat, perspective stars are already moving behind them. D711 one shared flash for “Sternen”. Cross the lapel plane while both edges are still moving out. |
| 729–811 | Pull the points onto a rotating sphere and keep the rotation as facets light at D758. Tilt down its shaft of light to the empty floor, leaving a door in the bright patch. A single long snout peers through, pauses, withdraws. Door closes D799. Let it stay there for the next opening. |
| 812–890 | People come through the same door. D840 elbows link, track their line down to the axle. Sprout grass from the floor seams. Ramp into wheel roll while tracking the hub. Give the feet a comparatively stable part of the frame at D872/879. |
| 891–988 | Let the tangent to the wheel become I's flight line. D922 grass combs into light. Follow one strand to the mouth, re-establish both profiles as at T28, accelerate down the strand into the ear at D968. The spiral eats the bar of light, its center grows to gold, then the hook can cut into the singing mouth. |
| First return upstairs and verse 2 | The proposed last U of this drop begins D1298, at the stairs cue. Start the climb in the blue space, find A's shoulder along the last curved trail, cross the doorway on that shoulder. Condensation branches into frost and detaches into snow. Begin the lyric on the approach, clear to white for “Land”. |
| 1510–1616 | A moves along one colonnade. Older reflections wave and disappear behind frame edges. Let bark crawl over the frames. Reveal three ranks already marching. Snap the trunks across them at D1564. Keep panning along the rolling helmet at D1581 to the senator's shoes. Tilt up the rope to his ticket, pass the rejecting hand to A for “wild”. |
| 1616–1811 | “Alt” at D1623 points along the rope to coat check. Match ticket to tag. D1688 stamp into lens, retract along its stem to the three silhouettes sharing one outline. D1730 clap dots into place. I steps forward. D1771–1790 reverse just the recent walk, camera and split with one remapped time curve, then lock A on “sang”. |
| Solo | Follow the crank pin into a wheel-relative camera. Keep the hub near center while keys supply near misses. Freeze on the string break, follow its vibrating arc into the club. From D2388 pass eight prebuilt door frames on one rail at about one per bar. Let the last room fall away in a reflection or at the edge, where we can see it. |
| Cliff | Use one nearly static window plane. Snow and church behind, finger and condensation on it, harbor farther through the transparent writing. Draw the name with a distance-along-path mask and preserve the exact stroke field. Dark sea appears through it at D2716. Lights climb the hill in groups. Pull focus back to the glass, erase the fog from the edges, reveal the small print low, re-fog over the original stroke field. Only D2974, 2983, 2994 restore gold, red, blue. No face in reflections. |
| Drums through D3284 | Use the two spare bars of the eight here for street and rope, the other six for the rooms. Carry a blue line into the monk's pen. Margin spiral gives the snail a close silhouette. Pen upstroke grows into U. Start with roadies already crouched either side. Match their lifted shoulder line to the flyer edge, the hammer stroke to the first copy. The speaking thread unwinds from the copies and straightens into the edge of the lit path. |
| 3285–3498 | Light each tile just under the arriving toe. Two dots bounce off the landing, settle over U and carry into Ö. The released pointing hand opens to reveal the six backs. Use their circular formation to start the tree rings, flatten into grooves at D3432, follow the needle across a dark groove into a light crescent of teeth. Widen to reveal the tongue as a curved stage, flick along the old needle tangent at D3487. |
| Return and exit | Rope drops across the bottom of a required hook shot. The overhead ring empties on “Ich”. Register all three bodies at skull, sternum and supporting foot so one outline survives. The mic occupies the center formerly left empty. Everyone claps toward us. At house lights, hold the empty geometry before approaching the dedication. End on the dancer's dot perched above the sign. Never add an i to LANGER ATEM. |

### 4. The look

**Keep the graphic audacity. Fix the draftsmanship.** T28's red profile, sparse cool hair, warm ear and fine strand make a beautifully directed image. T96 is recognizable at postage-stamp size. The camera and the three spatial motifs do a remarkable amount of work. The amateur part is easiest to see when a fast pose stops. Some of those stops look like a pin-jointed vector puppet on a very good poster.

| Test | Where the illusion breaks for me | Cheapest useful change |
|---|---|---|
| T64, T106 | The elbows look like tube caps, hips like sockets, highlight strips like trim stuck on sticks. The hands are repeated knives. | Draw a long outside curve through each joint, a short inside compression, redistribute the shine over the bend and design three distinctly different palm silhouettes. |
| T75, T119 | The crowd's near hands look like cardboard cutouts of the same garden glove. The bright triangle grows out of A's head. One arm sweep ends with both hands lost. | Give just four foreground hands different wrist breaks, thumb gaps, sizes and parallax. Offset the triangle vertex. Put a lit nail across a dark thigh. |
| T88, T96 | The fan is a wonderful emblem, but repeated forks and a fixed little face can feel like a logo animation. One leg at T88 nearly vanishes into the catwalk. | Darken two rear pairs, vary curvature, stagger the last knuckles. Let U glance down before the fan opens. Cut a narrow cool floor highlight under the planted foot. |
| T14, T28, T45–46 | The flat back edge of the mouth cavity, isolated white tooth, stock-looking starburst and sudden jump to the spiral give away the construction. | Curve the cavity into the cheek shadow, tuck the tooth under the lip, deform the sparkle along the thread. Start the spiral earlier inside the same ear mask and keep its center and growth rate across the join. |
| T132–134 | Six bodies appear almost at once and the center abruptly empties. | Seed six tips one drawing early, spread them outward behind U, let the last arc of her skirt draw the hole. Keep the abruptness. |

Match the actual frame first. The stills have **104 px black above and below, 1920 × 872 active**, warm cream text (#F6EAD2 at its brightest), tinted near-black silhouettes, hard two- or three-value modeling, fine colored rims, selected white cores, restrained glow, vignette and a toothy grain. The lower bar survives the rolls. T64 and T106 have no red pixels in the caption, whereas the A and U examples do. The written direction asks for all changed vowels in red. I would mark the root **i** too, using an explicit glyph span, and keep each caption change on the picture cut. In the movie “klingen” starts on T102 over the last blue image.

My finish order would be silhouette, overlap, face and hand corrections, one authored smear or tapered trace on the fastest pass, then light. Give the arm sweeping a huge arc one clear bent shape instead of interpolating straight through the head. Vary a contour from nearly nothing on the lit side to 2–4 px on the shadow side at full size. Put a quiet value behind the fingers. Bloom the bright cores only, at two reduced resolutions. One subtle paper field per sequence plus a little grain seeded per drawing, held for both frames. Never shake every vertex. The biggest affordable step toward excellent hand-drawn work is a shot-local layer of authored Bézier silhouettes on the few drawings the eye remembers.

### 5. Renderer and workflow

**My build would be TypeScript under Bun, a single persistent Chrome WebGL2 renderer, Python for analysis and ffmpeg for encoding.** This is a proposed architecture. I have not benchmarked the Vega. I would only bring in Blender through code if a particular set needs mesh construction or camera debugging.

1. **Clock and edit.** Use a pure function of master drawing number, shot ID, score revision and seed. Cache a show-wide cue table. cues.py (`cues.py`) generates 84 candidate shots (`hook_candidates.tsv`), 24 setups. Each has the word time, nearest drawing, proposed beat cut, exclusive out and exception flags. Row IDs take a master-seconds override in the script. The first picture begins at zero. I used the timing file's 346.4 s, so 4,157 drawings or 8,314 frames, 16.7 ms longer than the nominal audio. If an exact 346.000 s deliverable is required, that is 4,152 drawings. Resolve against the master before final conform.
2. **Animatic first.** Block every setup as a silhouette with ground, two depth planes, titles and a moving lens at 480 or 960 wide. Shoot the high hand cover, low knee crossing, blue fan and overhead ring before completing character detail. Then prove one stepped walk, one landing and one long portal. Reuse the actor and camera curves with explicit return variations. Never mirror readable letters. Build the Cliff window early as its own color and timing test.
3. **Modules.** Separate clock/score, rig and contacts, costume/hand/face paths, camera and portals, instance placement, geometry and materials, composition, text, QA. Each shot defines its entry and exit poses plus sparse overrides. Bake stateful tracks once in time order, including joints, cloth and particles. Derive noise from stable IDs. Random access to D1700 must give the same image as a render from zero. Keep hashes and render handles on both sides of every join.
4. **Draw.** Use indexed meshes for room and anatomy, adaptive tessellation for projected curves, instances for ranks, and small procedural textures. Render flat color, depth, surface IDs and packed normals, then visible lines, authored highlights, projected contact shapes, occluded light ribbons, glow and grain. Draw subtitles last with measured glyph positions in the bar. Match the bitmaps at final size. Start native, supersample troubled edges selectively. Use a single context and bounded readback queue. No real-time rendering requirement.
5. **Deliver.** Run a local frame loop controlled by Bun. Send lossless frames in order to ffmpeg or retain a numbered cache by shot. Benchmark 48–96 representative drawings including the full club, readback and encoding. At 1 s per drawing the picture takes 69 minutes, at 5 s about 5 h 46. Uncompressed RGB is about 25.9 GB for the whole show. Stream in restartable chunks, avoid thousands of simultaneous buffers and leave CPU time for encoding. If the GPU struggles, simplify distant hands and glow first.

For consecutive finished 1920 × 1080 RGB PNGs named 00000.png onward, an example silent review encode is

```sh
ffmpeg -framerate 12 -start_number 0 -i frames/%05d.png -vf "fps=24,scale=out_color_matrix=bt709" -c:v libx264 -crf 15 -pix_fmt yuv420p -colorspace bt709 review.mp4
```

Composite captions and grain before duplication. Verify frame count, adjacent-pair similarity, sample colors and the last dot after compression. Mux the supplied master once available. The full recording and the referenced English lyric table are absent here.

**How I would review motion with stills.**

* For each phrase output a 6-column sheet of *every* drawing, timed labels, beat lines, plant markers, a second fixed camera on exactly the same poses, then a 160-pixel silhouette row. Read the first, hit and release alone. Can you say what she did and which leg caught her? Check odd-only and even-only strips to find a gesture that exists on just one exposure.
* Plot wrist, nose, sternum, pelvis, toe and hem at equal time dots. Color the approach and departure differently. For a joint X and projection P, compare `P_now(X_now) − P_now(X_prev)` with `P_now(X_prev) − P_prev(X_prev)`. Their sum gives total screen displacement. This isolates dancer and camera motion. Inspect a camera that cancels a hand snap or doubles it into an unreadable jump.
* Check world-space lock error relative to the support, flag >.002 H, penetrations, pole flips, impossible lengths and offscreen tips on key poses. Compare visible palm area from the ID buffer with an isolated hand render. Flag accidental losses above half. Examine mask separations under 2–3 final pixels. Tag intended occlusions. Sweep through joins at −3…+3, tracking the common edge and flow. Render contact shadows separately once.
* Plot frame luma, changed area, contrast reversals, cut points and light events against the beats. Allocate at most one flash per actual beat across all departments. Inspect high-contrast spinning stripes even if the average stays constant. Review simulated motion by these diagnostics and stills, then give a human a short full-speed sync pass. Still sheets cannot establish groove or exact vocal sync by themselves.

### 6. The script

#### Five shots I would cost down first

| Rank and shot | Likely failure | Cheaper version I would board |
|---|---|---|
| 1 · Final overhead ring, “geschwungen” | The full club must register in as few as seven drawings on the beat plan before the vanishing act. A rapid crane makes everybody into grit. | Show the crowd in sectors from the rope drop onward. Let A's preceding arc draw the circle. Cut straight to the finished overhead geometry with a short pendulum streak inside it. Hold nearly still. All those people disappear on the next cut. |
| 2 · Mirrors swallowing the legions, 2:09 | Seven drawings from “Legionen” to “schluckte”. Showing a column enter, die away and leave an empty exit in that span is hopeless. | Reveal three shield streams in the last mirror *before* the noun. Frames grow bark, three gaps slam shut together. Pan into negative space and let the helmet have the beat to itself. |
| 3 · Every room collapsing, 3:19 | Eight bars, several different scales and a performer gaining limbs. Destruction behind a forward-looking camera is invisible. | Reuse eight shallow portals on a single path. Keep the silver crank hub fixed in the frame. Turn the view partly backward or show retreating frames in its polished face. Fold two flats per room. Reserve the last two bars for the player. |
| 4 · “Gestern” rewind, 2:27.591–2:29.140 | D1771–1790 gives 19 drawings. A literal rewind of the verse needs roughly 16× speed and lands at the wrong action. | Rewind the last change of identity. I backs into A, the dots fly back to the hands, snow rises, and the camera retraces one unmistakable curve. Let the split and dots be a local reversible clip. Stop hard on the visor. |
| 5 · Cartwheel to flying I, 1:11–1:17 | Rotating the audience, moving the ground, introducing a cart and scoring two different steps can bury the feet. | Track beside I. Show the axle and a near spoke, rotate the landscape through a partial arc around that hub, slow the horizon at both contacts, release the tangent as flight. Let a spoke draw the first light strand. |

#### Timing and readability calls

**The hook arithmetic needs fixing before layout.** Two plus two plus four fills eight beats. The tail after the word is part of U's shot. There is no extra reaction budget. The picture changes at T62/72/83/103/114/124 give lengths 10, 11, 20, 11, 10 and a last visible 18. For the first drop, quantizing the first three word starts yields D989/996/1004. The musical 1/3/5 hypothesis yields **D989/1000/1010**, then 1031. The difference for U is six drawings. The alignment file times the start of “ge…”. The changed vowel comes later. My beat map matches the test's spacing much better. Check the actual vowel attacks on the full track and override individually. Preserve 84 vowel shots. Put the reaction *inside* a shot, at its edge or on its last held shape.

| Conflict or overload | Call |
|---|---|
| End of first drop | “Geschwungen” starts at 107.713 and ends at 108.674. The beat plan runs U from 108.164 to 109.878. Start upward travel within U's last shot and carry it into A's stairwell. Don't cut U off at 108. A full eight bars from 109.878 would reach 123.593, after the verse has started. Overlap the first lyric. |
| Forest to Rome | Only seven drawings from “Wald” to “Rom”. Preposition the rope. The helmet can still be rolling when the senator comes into view. |
| Stamp and Ä | Show “-te” already on the machine and hold it on the outgoing chest. Let the split start on “wir”, settle both dots clear of any triangle on “ändern”. The audience will miss a tiny tag introduced only at impact. |
| Cliff | “In” begins at 212.485, “Minster” at 212.711. Let the first word overlap the last two drawings of the solo, cut to black at 212.7, then let the door open. Oran and the meaning of the lights won't identify themselves. Trust the verse, use one distinct repeated rise of a window shade, and keep the handprint still. Split the two compound subtitle lines at “Die Tochter” and “Drum”. Reserve roughly three of the last 5.3 seconds before the boom for a steady dedication. |
| Monks, snail, roadies and Luther | The snail gets 17 drawings after “Lust” to the next line. Give it the foreground. “Haben” to “sein” is five drawings, then three to “Hast”. Show a single tilted lift becoming level. The two names won't read from wardrobe alone. Let the hammer hit release one fan of flyers, then track a single lit strand. |
| Ü, Ö and six endings | “Würde”, “könnte”, “sollte” are five drawings apart. Keep dots stationary and reshape only the body. From “immer” to the end of the line there are 15 drawings, 28 until the next line. Six turning backs plus an English subtitle will only read as a group. Finish the turn on “immer”, array all six square to camera in a readable row, and hold through the gap. |
| Last invitation | Trigger the rope on the “Singen” pickup at D3662. The downbeat is D3664. Use those two drawings for release, reveal the crowd already inside. In the outro, leave the mic out through the return of the beat. Keep flyers bright and still for several beats each. Never make reading compete with a whip pan. |

#### Ten things to do, in order

1. Lock the master length, listen for the changed vowels and correct the 84-shot cue sheet.
2. Match the active aperture and block T62–102 and T103–141 in flat silhouettes.
3. Build the support, pelvis, rib, clavicle and pole-controlled two-bone rig.
4. Make the palm library and solve the face frame from the taking camera.
5. Write and test one eight-count with travel, spin, dip and recovery, plus a separate jump landing.
6. Key the camera and body on separate tracks, matching the measured clapper reversal.
7. Board every long-take handoff and the five cheap versions before building sets.
8. Finish visible contours, face acting and late costume motion on the hero poses, then scale up the crowd.
9. Review every drawing in locked and moving views, check the voice, text, contacts and flash budget, and time a crowded render.
10. Render resumable chunks, duplicate each finished drawing, conform the master and watch the joins, dedication and last dot at speed.
