## The Master's conjure and throw on Play (dice plan step 2, docs/RECEIPTS.md "#61: dice plan steps 2-3 rewritten",
## "#62" and "#63"): he hands his bow to his fiddle hand, his empty bow hand comes up palm up at his chest, dips and
## swings up toward the player in an underhand toss; the dice leave his hand on RELEASE. Step 3 plays it in ui/room.gd;
## this file only holds the frames' facts.
## The frames: SpriteCook c8498f31 (run 3, pixel-engine-v1.5 from the relit Master bcad9828) frames 1-6, then SpriteCook
## 13960d21 (8 frames, pixel-engine-v1.5 from 7aa0ebb9, run 3's frame 7 repainted with an open palm-up hand). Ben's cards
## (#63) "Build on them (Recommended)" and "Drop old frame 7 (Recommended)" (the toss's first frame is that frame
## repainted). The hand changes from curled to open between grid frames 5 and 6: Ben's card "Leave the cut, judge in play
## (Recommended)".
## Laid as a THROW_GRID grid of square frames, read left to right, top to bottom, its last cells empty, the outline taken in
## by one pixel and enlarged as the bowing file's (assets/art/master/README.md). A new file needs HAND measured again (tests/master_throw_test.gd).
extends RefCounted

const THROW_ART := "res://assets/art/master/master_fiddle_throw_14f.png"
const THROW_GRID := Vector2i(4, 4)   # columns and rows of cells: 14 frames, then two empty ones
const FRAME_PX := 640.0              # each frame's side as first made: HAND and PALM_PX are measured on it
const FILE_PX := 1280.0              # each frame's side in the file (#78: tools/master_sharp.py)
## Where each grid frame comes from (build/master_throw/raw_v3/sheet.png for run 3, build/master_throw/v4/toss_sheet.png
## for the toss), to find them again.
const SOURCE_FRAMES := ["run 3 #1", "run 3 #2", "run 3 #3", "run 3 #4", "run 3 #5", "run 3 #6",
	"toss #1", "toss #2", "toss #3", "toss #4", "toss #5", "toss #6", "toss #7", "toss #8"]
## The first grid frame (from 0) with his palm open and up (6, the toss's first): the dice form in it from here.
const OPEN := 6
## The grid frame (from 0) on which the dice leave his hand: the toss's frame 6, its first open-hand frame (Ben's card
## "Build on them (Recommended)"). At Room.BOW_FPS (16) it starts 11 / 16 = 0.69 s in (Ben's card "About 1 s
## (Recommended)": about 0.6 s of his move, then the 0.4 s flight; "Drop old frame 7 (Recommended)" keeps it inside).
const RELEASE := 11
## The middle of his bow hand's palm in each grid frame up to RELEASE, in FRAME_PX pixels of the frame (scaled by
## Room.MASTER_PT / FRAME_PX into the Master's square). Read by eye off 1:1 crops (#62) and 2x crops (#63) with a 20 px
## grid, about +-10 px; 10 again off a 4x crop (#64: 275 was toward his wrist; Ben's card "Move to mid-palm
## (Recommended)"). Frames 0-5 hold or hand over the bow (no dice shown yet); 6 the open palm up at his chest; 7-9 the
## dip toward his waist; 10 rising; 11 the open hand, palm to the player.
const HAND := [Vector2(185, 375), Vector2(190, 375), Vector2(195, 385), Vector2(215, 365), Vector2(245, 345),
	Vector2(265, 315), Vector2(260, 330), Vector2(258, 388), Vector2(262, 428), Vector2(268, 430), Vector2(289, 380),
	Vector2(290, 305)]
## His palm across, in FRAME_PX pixels: about 40-50 in run 3's frames 7-9 at 3x (#62), about 45-55 in the toss's frames
## 1-6 at 2x (#63; foreshortened). The dice's size in his hand is set from it in step 3 (plan #61: "dice hand-sized in
## his palm").
const PALM_PX := 45.0
