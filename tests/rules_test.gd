## Rules as tests (#43, plan step 3; Ben's cards "Those two (Recommended)", "Today's, neck edit (Recommended)"): two of the
## project's rules, checked by file hashes so breaking one fails the suite instead of relying on a session remembering.
## Both rules live here now: their CLAUDE.md Gotchas lines were deleted by Ben's card (#43, "Lust frames line (Rec.)",
## "Measured numbers (Rec.)").
##   1. Lust's animation frames are never regenerated (tools/live_frames_copy.py must not be run for Lust). Her
##      51 frames and play.json are held to the versions committed after the 10 December neck edit (27c0b55, itself an
##      edit of 9e32f42's frames), and her folder must hold exactly those files.
##   2. Measured numbers tied to the current art (new art or fonts mean measuring again): each group of numbers lists the
##      art and font files it was measured on (from the comments beside the numbers). A changed file fails and names the
##      numbers to measure again and the tool to measure with; after measuring, update the numbers and this file's hashes
##      together.
## The .import files are left out: a headless import rewrites them, and their line endings differ between Windows and the
## Mac that runs CI. play.json is hashed with its line endings made the same (git converts them on checkout).
## godot --headless --path . --script res://tests/rules_test.gd
extends SceneTree

const LUST_DIR := "res://assets/art/runtime/sins/live/lust/"
const LUST := {
	"gesture_00.png": "5e4287781b0d88059efc3151f5ff45dfb68cbdc7a7b9974d49fc467339075a2e",
	"gesture_01.png": "e2bd9c07accb5a5e960d14b25b16c0ebcfa90e1fe74df444b188e18df796151f",
	"gesture_02.png": "3235d51b74089ca5d059dcd88d8b4cfd3c921778d5b6cd92d49332c5cb7e8100",
	"gesture_03.png": "9374270385d565dfdfec8364c71aeaa1bebe1d7b72faaba9bf0cbdc67428f27d",
	"gesture_04.png": "bfb0bfcd2bcb53dd0ec03de126043029f2fa908cf6afc530565d9d23083aee56",
	"gesture_05.png": "db548a91673c44d2ad329197b8f3222fa3dbe658eeb2223c47df46e3704930b3",
	"gesture_06.png": "77ef7d7a34084da9c0faccaf546efd3bee78fd5d9adb315e48d8e39cf15c3f12",
	"gesture_07.png": "7f3b91c43085decfeb27642e8c252df19db2b4ad3ced9b0e6a00267e4f00ccd5",
	"gesture_08.png": "9353358fef639969904e6e6c7b64c3866e597635844731887a718b4c9c3dea30",
	"gesture_09.png": "e86481336ccc1759944c6c2fa2e795e4179b52d4c69af0677820de38d57f0a85",
	"gesture_10.png": "2ef69e62bf5663bd52d4d74fca8e67d503942d43c50285d98e1111bf16e41829",
	"gesture_11.png": "95cd38d58929b156b1de5cec54d6d9198203c134201afce757a684b8b208d659",
	"gesture_12.png": "adf8f677d114866222fef95e9fd56196c2582ac49e17200e53ee6538b9e61696",
	"gesture_13.png": "a088db028f0a335c6cb0d82c37e000c889f95c36ab5b3cb14803c43d757a414f",
	"gesture_14.png": "9c88ceb9feb1706cf0aeb479d65715dd433f5815d87808e99563f0b13b7dc1cd",
	"gesture_15.png": "2e462ba43a27bacfeb3412aabe8cd9ca01c4eb1fbe54b1988d983156f5efde8e",
	"gesture_16.png": "7d26211a0057071385103b00040a43374a39d0f8e94c2eefc2eb8620f8b70810",
	"gesture_17.png": "9da5200229fb87a097551742c3932ada0c34467fac65261ddcf62d138a79c386",
	"gesture_18.png": "9d998d0ccb117c96eb12da02b907c3de93d64c9735da8c1df6db19b28805ac74",
	"gesture_19.png": "d3db21ef9eab96360d81aef737c40f15a9c53a3289bfcce8c1f6203619e24cbe",
	"gesture_20.png": "281a3bd2dcd8648ee02d20e6459e1a792391d2c21458805a430938e1d92b23c5",
	"gesture_21.png": "b80a22549fc544108c92ab93f2e6f5e30857d8041453ec7dcbb486b99b782eb8",
	"gesture_22.png": "5b55ac3d38fcb918a20a209b530d7ca03e9995175de747a196653acd38095988",
	"gesture_23.png": "9193bd1ddb0c18b33b970a2d2acc26a333143cfd5e7c8e3ddc9488dd76b58c76",
	"gesture_24.png": "4eafaec488e2340bbb9379becb0e2560e0652ae9d538479f93ff4e46e4ce50bd",
	"gesture_25.png": "d7198862beac6658641ac90d95ce19ab5e71d62fb3ee2fe602108e411e1d2c10",
	"gesture_26.png": "54eb07a2e5aed97fe5d4b296d8bd0812a5498f6698da54105a395afcfc29ab52",
	"idle_00.png": "0c05ba659191360d08397062b60823a494116336222dfc9e17be6e35fc9a57c9",
	"idle_01.png": "76b2148519a7f08ec170175bbd6bc93a8829a32d7dfcd55bf06fb4636e83847a",
	"idle_02.png": "307be0a0da64b8e6d441099a5a2c3f681e18ec65c756ecc03318aef418ba50d6",
	"idle_03.png": "770b44594e1333b27c1f3a85cfca9fe4d4c5da506ce605a47002c83f12dc96ea",
	"idle_04.png": "c9c6f4e572d7a58d3abfc0c4563b4359d09d605990658021d03468e481c08556",
	"idle_05.png": "a1a5d5f46fc4834baba3750214d920599141de0c4ade7e662d93ff379ccc6d4e",
	"idle_06.png": "d027764bc67a214da239a11c3ac1cdb89249c16d68d91b4e1d60143ade6d3ff1",
	"idle_07.png": "99ee1e66b63e3078a567ac3dd372c784e2c7e65ca40f63b20fda32105134df21",
	"idle_08.png": "275db3ceae382a202762939053664bbf0f58d14b8d6b1084f9c3ea2e2806675b",
	"idle_09.png": "943d6c9bcb7485eb1bed445f79c205150902f2fb0cef3088c062bf46703a98b6",
	"idle_10.png": "c9cf5d8e895489caba9d26f6f5dd959e3837ea24cdaf6253f56ecdc408697581",
	"idle_11.png": "e0a3ef08b5931d7c14113976f9f98c601eae47a6a79a4604e3f6144b5a9bd4f3",
	"idle_12.png": "267c0ead9bf20df19eed76394d8fef23ccb30b77220181b8b72b74022b456b10",
	"idle_13.png": "52ea7781b3c79d63a7eb765e6a12cc59f6f1ff766277af65cce45adf2089c35d",
	"idle_14.png": "c7841a35f8a5875e9b83ecceca083665ece34483efb4722b6b29764eed86e3cf",
	"idle_15.png": "23343686d3a7cbfe815f6cc36d533d140ec52d98cecc1d62a345eb1ea1f88a20",
	"idle_16.png": "e956353962c419cd6f070719db547f37d0faf775ef3fcc7915fa2dfd5e7cf55e",
	"idle_17.png": "1082d9a0f7eb5e57ad790f3abc5c8f86700b254382cf221e3181292c5724116d",
	"idle_18.png": "4857761a4dad9c19eb513c88da88ab14db740a641cbc6359e141fdfa25246434",
	"idle_19.png": "7be60a5c1c5013eb2bfd32e0ed54354f213900b6b336e9af501669ba0894bb44",
	"idle_20.png": "21a774a0904ba741e9d4376db8013473ff069c261f856f204626a5d9711f1b19",
	"idle_21.png": "f4e041adac319ae2c756933092b7d87c84a956b4a257603c3f5f7653b1967379",
	"idle_22.png": "4e6fba1df26662f55e180ddcebfee361e405fd08ef1586b04f455bf93b58c88f",
	"idle_23.png": "dcdb6f5ee7d71929ce61b63cd4c21de4d06383d720c1d68dd2e7651c18e7149d",
	"play.json": "99f28151c046a7c8df3f5660beded2627a25b2b9a9537f1d61dcafd9f4afef66",
}

## [the numbers, where they are, the re-measure tool, {file: sha256}]
const MEASURED := [
	["Room.MARKS (ui/room.gd)", "build/art_pass/master_check.py", {
		"res://assets/art/master/master_fiddle_bow_24f.png": "fe5a805a6d5e8e36d826a768bd057ebf6fbb326df45e52b4c512bf9c5811166d",
	}],
	["Room.LINK_GAIN, Room.TITLE_GAIN, Room.LINK_OFF_DIM (ui/room.gd) and TableScreen.VERSION_INK (ui/table_screen.gd)",
		"tools/room_shots.gd, then build/room_tools/menu_contrast.py", {
		"res://assets/art/room/ui_how_to_play_label.png": "e55f206824e2b4f6178fd661276903a3ab5f119c80fb65e2078ca86982110fdc",
		"res://assets/art/room/ui_how_to_play_label_mask.png": "bf747727ae19d1054e9e52afe802e73e40d54358e936d2ee81cf43ad93eb0949",
		"res://assets/art/room/ui_last_match_label.png": "89ea4a1e33382963c2a5a309ab02315a61502baf660ebf72caf3770867c205d2",
		"res://assets/art/room/ui_last_match_label_mask.png": "8c004027a831b18da04b5e78b5add2e5abf41a7e9b91f160ca9fcc7c7651e551",
		"res://assets/art/room/ui_settings_label.png": "bb561243252db08128247f1fbbf28514ce3b14afa40c481b9e4dd67500534ce9",
		"res://assets/art/room/ui_settings_label_mask.png": "434b49d4982e69d78888466c8869903d5cd12a4f530509c2adad12427c632706",
		"res://assets/art/room/ui_title.png": "05e6eaf2778bf65410ab864728fe6bde7a067532624c72ab592b559c292141c7",
		"res://assets/art/room/ui_title_mask.png": "4444a03ade542270464bc66769ce49123db3946508af7c627d703fe21999e774",
		"res://assets/art/room/table_top.png": "dbb2f0dfd2c534dd0e0b30ea59c80525d5eb965afa3c95cc21f56ecc2a9de42e",
		"res://assets/art/runtime/sins/wrath.png": "dc846610d353b04c773afb91573421093f8b1286e360d5ab71abc1819f80af5e",
		"res://assets/art/runtime/sins/pride.png": "7898b4fb79d0e4bd9576c5dcc91905c10f6f8ecc6642f02e0b227f78d2ffc164",
		"res://assets/art/runtime/sins/greed.png": "34a10ba270adf34c6902b9f87f9701abe56dd6096d819aa48fe8cbed2b735419",
		"res://assets/art/runtime/sins/lust.png": "f10cfe0c9a2b8e14bef1509427937e18e4923ee2c31f97440267ebb3fef4001c",
		"res://assets/art/runtime/sins/envy.png": "29e55148d845268f17a0ca6cd2588bba802ceea30789f3796fad4289912beafa",
		"res://assets/art/runtime/sins/gluttony.png": "3ba1a163b72ed5918c013f09f695f532e3831c7dfe054419139248cafea4ed51",
		"res://assets/art/runtime/sins/sloth.png": "b9073175e2508ffb10c36a8f7b2a0255ebf38641ec504ad20a1316eaa9860627",
		"res://assets/fonts/EBGaramond.ttf": "ef9512f92f6d579e5dc75af59a5a4b1b8b47d2eda89e00b954d44520e5369027",
	}],
	["TableScreen.SCORE_INK (ui/table_screen.gd)", "tools/header_shots.gd, then tools/header_boxes.py", {
		"res://assets/fonts/Cinzel-Flag1.ttf": "d40213362d39eaf0a62f15629528c072dfed22fd746eef84f16f83fd64174ab3",
		"res://assets/fonts/EBGaramond.ttf": "ef9512f92f6d579e5dc75af59a5a4b1b8b47d2eda89e00b954d44520e5369027",
	}],
]

var _fails := 0


func check(name: String, ok: bool) -> void:
	print(("PASS " if ok else "FAIL ") + name)
	if not ok:
		_fails += 1


func _initialize() -> void:
	test_lust_frames()
	test_measured_art()
	print("rules_test: %d failure(s)" % _fails)
	quit(1 if _fails > 0 else 0)


func _sha(path: String) -> String:
	if not FileAccess.file_exists(path):
		return "missing"
	if path.ends_with(".json"):
		return FileAccess.get_file_as_string(path).replace("\r\n", "\n").sha256_text()
	return FileAccess.get_sha256(path)


func test_lust_frames() -> void:
	var changed: Array = []
	for f in LUST:
		if _sha(LUST_DIR + f) != LUST[f]:
			changed.append(f)
	check("Lust's %d frames and play.json are the committed ones (changed or missing: %s; never run tools/live_frames_copy.py for Lust)"
		% [LUST.size() - 1, str(changed)], LUST.size() == 52 and changed.is_empty())
	var extra: Array = []
	for f in DirAccess.get_files_at(LUST_DIR):
		if not f.ends_with(".import") and not LUST.has(f):
			extra.append(f)
	check("Lust's frame folder holds no other file (extra: %s)" % str(extra), extra.is_empty())


func test_measured_art() -> void:
	for group in MEASURED:
		var changed: Array = []
		for f in group[2]:
			if _sha(f) != group[2][f]:
				changed.append(f)
		check("%s: their %d art and font files are the ones they were measured on (changed: %s; if one changed, measure again with %s, then update the numbers and the hashes in tests/rules_test.gd)"
			% [group[0], group[2].size(), str(changed), group[1]], not group[2].is_empty() and changed.is_empty())
