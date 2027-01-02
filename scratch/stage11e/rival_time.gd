## Stage 11e: how long each rival turn of the practice takes with motion on (game seconds, --fixed-fps 30).
##   godot --path . --resolution 590x1278 --fixed-fps 30 --audio-driver Dummy --script res://scratch/stage11e/rival_time.gd -- device=iphone clip=1
extends "res://tools/practice_shots.gd"

var frames := 0
var last_id := ""
var since := 0
var times: Array = []


func _initialize() -> void:
	process_frame.connect(_tick)
	await super._initialize()


func _tick() -> void:
	frames += 1
	if h == null or h.practice == null:
		return
	var id: String = h.practice.step_id()
	if id != last_id:
		if last_id.begins_with("r") or last_id == "s23":
			var line := "%s %.2f s" % [last_id, (frames - since) / 30.0]
			times.append(line)
			print("RIVAL ", line)
		last_id = id
		since = frames
