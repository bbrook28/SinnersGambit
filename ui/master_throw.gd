## The Master's conjure and throw on Play (dice plan step 2, docs/RECEIPTS.md "#61: dice plan steps 2-3 rewritten" and
## "#62"): he hands his bow to his fiddle hand, his empty bow hand comes up palm up at his chest, then opens toward the
## player; the dice leave his hand on RELEASE. Step 3 plays it in ui/room.gd; this file only holds the frames' facts.
## The frames: SpriteCook c8498f31 (run 3, pixel-engine-v1.5 from the relit Master bcad9828, 16 frames), Ben's card
## "Cut run 3's sink (Recommended)": its frames 1-9 then 14-16, so the hand's sink to the table (10-13) is never shown.
## Laid as a THROW_GRID grid of square 640 px frames, read left to right, top to bottom, the outline taken in by one pixel
## as the bowing file's (assets/art/master/README.md). A new file needs HAND measured again (tests/master_throw_test.gd).
extends RefCounted

const THROW_ART := "res://assets/art/master/master_fiddle_throw_12f.png"
const THROW_GRID := Vector2i(4, 3)   # columns and rows of frames
const FRAME_PX := 640.0              # each frame's side in the file
## Which of SpriteCook's 16 frames each grid frame is (for finding them again in build/master_throw/raw_v3/sheet.png).
const SOURCE_FRAMES := [1, 2, 3, 4, 5, 6, 7, 8, 9, 14, 15, 16]
## The grid frame (from 0) on which the dice leave his hand: source frame 14, the open hand. At Room.BOW_FPS (16) it
## starts 9 / 16 = 0.56 s in (Ben's card "About 1 s (Recommended)": about 0.6 s of his move, then the 0.4 s flight).
const RELEASE := 9
## The middle of his bow hand's palm in each grid frame up to RELEASE, in FRAME_PX pixels of the frame (scaled by
## Room.MASTER_PT / FRAME_PX into the Master's square). Read by eye off 1:1 crops with a 20 px grid (#62), about +-10 px.
## Frames 0-5 hold or hand over the bow (no dice shown yet); 6-8 the empty palm up at his chest; 9 the open hand.
const HAND := [Vector2(185, 375), Vector2(190, 375), Vector2(195, 385), Vector2(215, 365), Vector2(245, 345),
	Vector2(265, 315), Vector2(255, 325), Vector2(225, 320), Vector2(240, 320), Vector2(130, 320)]
## His palm across, in FRAME_PX pixels, read off grid frames 6-8 at 3x (#62): about 40-50 (foreshortened; wrist to
## fingertips about 80). The dice's size in his hand is set from it in step 3 (plan #61: "dice hand-sized in his palm").
const PALM_PX := 45.0
