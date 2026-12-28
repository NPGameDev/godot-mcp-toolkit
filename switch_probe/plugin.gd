@tool
extends EditorPlugin
# Switches the editor's main screen through the toolkit's access layer, prints each answer
# and quits with 1 if a switch was not confirmed.

const EditorAccess := preload("res://addons/godot_mcp_toolkit/core/editor_access.gd")


func _enter_tree() -> void:
	_probe.call_deferred()


func _probe() -> void:
	for _frame in range(60):
		await get_tree().process_frame
	EditorAccess.set_plugin(self)
	var has_switch := EditorInterface.has_method("set_main_screen_editor")
	print("PROBE set_main_screen_editor=%s TileMap=%s" % [has_switch, ClassDB.class_exists("TileMap")])
	var failed := false
	for screen: String in ["Script", "2D", "3D", "Script"]:
		var confirmed := EditorAccess.select_main_screen(screen)
		var state := EditorAccess.main_screen_state(EditorInterface, screen)
		print("PROBE %s confirmed=%s state=%d" % [screen, confirmed, state])
		failed = failed or not confirmed or state != EditorAccess.MainScreenState.SHOWN
	if has_switch:
		# The path a build without the method takes, leaving Script, Game and 2D in turn.
		for screen: String in ["Game", "2D", "3D"]:
			EditorAccess.request_main_screen(_WithoutSwitch.new(), screen)
			var state := EditorAccess.main_screen_state(EditorInterface, screen)
			print("PROBE fallback %s state=%d" % [screen, state])
			failed = failed or state != EditorAccess.MainScreenState.SHOWN
	print("PROBE %s" % ("FAILED" if failed else "OK"))
	get_tree().quit(1 if failed else 0)


# The real editor's docks, behind an interface that lacks the deprecated switch.
class _WithoutSwitch extends RefCounted:
	func get_dock_by_name(title: String) -> Control:
		return EditorInterface.call("get_dock_by_name", title)
