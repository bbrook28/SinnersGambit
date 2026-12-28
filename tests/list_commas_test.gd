## US English list commas in the game's words (Ben, 2026-12-27: "Item A, Item B, and Item C"; his cards "Everywhere
## (Recommended)" and "Fix all now (Recommended)"): a list of three or more has a comma before its "and" or "or".
##   1. Every quoted text in game/ and ui/ is searched for "A, B and C" and "A, B or C" with a middle item of one to
##      three words. A sentence that only looks like a list goes in NOT_LISTS; an entry there that no longer matches
##      anything fails too, so the list stays short. The Test notes (docs/what-to-test.md, on a card in the game and
##      TestFlight's What to Test) are searched too, every line whole.
##   2. The functions that join names or words into a sentence are called with one, two, three and four.
## ui/dice_screen.gd (the old dice poker, unused) is left out. A middle item longer than three words is not found.
## godot --headless --path . --script res://tests/list_commas_test.gd
extends SceneTree

const NOTES := "res://docs/what-to-test.md"
const UNUSED := ["res://ui/dice_screen.gd"]
const NOT_LISTS := [
	"Use one ability a turn, before or after you roll.",
	"points taken and lost, and falls into Purgatory.",
	"about %d%%, +%d or 0",
	"When an ability hits you, your window and score flash red.",
	"1, 2, or 3, it scores 0 and they lose 10 points.",
]
## The same for the Test notes. They are written anew for each build, so an entry that no longer matches does not fail.
const NOTES_NOT_LISTS := [
	"iPhone and iPad, upright or sideways",
	"upright and sideways, and the page between turns",
	"rises and laughs, and then FINAL ROUND",
]

var fails := 0


func check(what: String, ok: bool) -> void:
	print(("PASS " if ok else "FAIL ") + what)
	if not ok:
		fails += 1


func _files(dir: String, out: Array) -> Array:
	for f in DirAccess.get_files_at(dir):
		if f.ends_with(".gd") and not UNUSED.has(dir + f):
			out.append(dir + f)
	for d in DirAccess.get_directories_at(dir):
		_files(dir + d + "/", out)
	return out


## The quoted texts of one line of code, without its comment.
func _texts(line: String, quoted: RegEx) -> Array:
	var out := []
	for m in quoted.search_all(line):
		if m.get_string().begins_with("#"):
			break
		out.append(m.get_string(1).replace("\\u00a0", " ").replace("\u00a0", " "))
	return out


func _init() -> void:
	var quoted := RegEx.create_from_string("\"((?:[^\"\\\\]|\\\\.)*)\"|#.*")
	var list := RegEx.create_from_string("[\\w%’]+, (?:[\\w%+’]+ ){1,3}(?:and|or) ")
	for bad in ["1, 2 or 3 to", "Spark, Whisper of Desire or Feast", "%d, %d and %d"]:
		check("the search finds \"%s\"" % bad, list.search(bad) != null)
	for good in ["1, 2, or 3 to", "Spark, Whisper of Desire, or Feast", "a 6 or a 5"]:
		check("the search leaves \"%s\" alone" % good, list.search(good) == null)
	var files := _files("res://game/", [])
	_files("res://ui/", files)
	check("game/ and ui/ were read (%d files)" % files.size(), files.size() > 20)
	check("the Test notes were read", FileAccess.get_file_as_string(NOTES).strip_edges() != "")
	files.append(NOTES)
	var met := {}
	var bad := 0
	for f in files:
		var n := 0
		for line in FileAccess.get_file_as_string(f).split("\n"):
			n += 1
			for t in ([line] if f == NOTES else _texts(line, quoted)):
				if list.search(t) == null:
					continue
				var known := (NOTES_NOT_LISTS if f == NOTES else NOT_LISTS).filter(func(k): return t.contains(k))
				for k in known:
					met[k] = true
					t = t.replace(k, "")   # only these words are let through: the rest of the text is still searched
				if list.search(t) != null:
					bad += 1
					check("%s:%d has its last comma: %s" % [f, n, t], false)
	check("no list in the game's texts misses its last comma (%d do)" % bad, bad == 0)
	for k in NOT_LISTS:
		check("still in the game, still not a list: %s" % k, met.has(k))
	_joins()
	print("%d failure(s)" % fails)
	quit(1 if fails > 0 else 0)


func _joins() -> void:
	var statics = load("res://ui/table/statics.gd")
	var practice = load("res://ui/practice.gd")
	for j in [["the cards' names", statics._and_list], ["the practice's words", practice._and]]:
		var said: Array = [["A"], ["A", "B"], ["A", "B", "C"], ["A", "B", "C", "D"]].map(func(w): return j[1].call(w))
		check("%s joined (%s)" % [j[0], " | ".join(said)], said == ["A", "A and B", "A, B, and C", "A, B, C, and D"])
