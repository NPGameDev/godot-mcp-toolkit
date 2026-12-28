@tool
extends RefCounted
## Unit tests for an animation's loop setting, which spriteframes_commands.gd writes and
## reads as a flag or, from Godot 4.7 on, as a loop mode.

const Testing := preload("res://test/units/testing.gd")
const SpriteframesCommands := preload("res://addons/godot_mcp_toolkit/commands/spriteframes_commands.gd")


static func run(testing: Testing) -> void:
	testing.begin("SpriteFrames loop: what is set is read back and saved")
	var frames := SpriteFrames.new()
	frames.add_animation("walk")
	for loop: bool in [false, true, false]:
		SpriteframesCommands.set_loop(frames, "walk", loop)
		testing.eq(SpriteframesCommands.is_looping(frames, "walk"), loop, "loop %s is read back" % loop)
		var saved: Array = frames.get("animations")
		var walk: Dictionary = saved.filter(
				func(entry: Dictionary) -> bool: return str(entry["name"]) == "walk")[0]
		testing.eq(int(walk["loop"]), int(loop), "loop %s is in the saved data" % loop)
	print("")
