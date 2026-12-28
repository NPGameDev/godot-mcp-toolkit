@tool
extends RefCounted
## Pins that no script names an API that an editor built without deprecated APIs leaves out.
## Godot offers that build option and some Linux distributions use it. Such a name in code is
## a parse error there, which stops the toolkit from loading, or an error when the line runs,
## so those APIs are reached by name where the editor has them, or not at all.

const Testing := preload("res://test/units/testing.gd")

const _MIN_SCRIPTS := 200
# The missing names the toolkit once used, each with what to write instead.
const _MISSING_NAMES := {
	"\\bTileMap\\b": "node.is_class(\"TileMap\") and untyped calls",
	"\\bImage\\.create\\(": "TextureCommands.blank_image",
	"\\bEditorInterface\\.set_main_screen_editor\\b": "EditorAccess.request_main_screen",
	"\\.[gs]et_animation_loop\\(": "SpriteframesCommands.set_loop or is_looping",
	"\\.set_occluder\\(": "TilesetTileData.set_tile_occluder",
	"\\.suffix\\s*=": "set(\"format\") where the spin box has it, else set(\"suffix\")",
}


static func run(testing: Testing) -> void:
	_test_code_is_told_from_text(testing)
	_test_every_script(testing)


static func _test_code_is_told_from_text(testing: Testing) -> void:
	testing.begin("Deprecated API names: code is flagged, strings and comments are not")
	for source: String in [
		"var is_map := node is TileMap",
		"(node as TileMap).set_cell(0, coord)",
		"var image := Image.create(1, 1, false, Image.FORMAT_RGBA8)",
		"EditorInterface.set_main_screen_editor(\"2D\")",
		"spinbox.suffix = \"KB\"",
		"frames.set_animation_loop(\"walk\", true)",
		"tile_data.set_occluder(0, null)",
		"var note := \"#\" if node is TileMap else \"\"",
	]:
		testing.eq(_missing_names(source).size(), 1, "flagged: %s" % source)
	for source: String in [
		"node.is_class(\"TileMap\")",
		"var layer: TileMapLayer = null",
		"# a TileMap has layers",
		"## See [method EditorInterface.set_main_screen_editor].",
		"var image := Image.create_from_data(1, 1, false, Image.FORMAT_RGBA8, bytes)",
		"interface.call(\"set_main_screen_editor\", title)",
		"spinbox.set(\"suffix\", unit)",
		"frames.set_animation_loop_mode(\"walk\", 1)",
		"tile_data.set_occluder_polygon(0, 0, null)",
	]:
		testing.eq(_missing_names(source), [], "clean: %s" % source)
	print("")


static func _test_every_script(testing: Testing) -> void:
	testing.begin("Deprecated API names: every script of the toolkit and its tests")
	var paths: Array[String] = []
	_collect_scripts("res://addons/godot_mcp_toolkit", paths)
	_collect_scripts("res://test", paths)
	testing.ok(paths.size() >= _MIN_SCRIPTS, "the walk reaches at least %d scripts" % _MIN_SCRIPTS)
	var offenders: Array[String] = []
	for path: String in paths:
		for found: String in _missing_names(FileAccess.get_file_as_string(path)):
			offenders.append("%s:%s" % [path, found])
	testing.eq(offenders, [], "%d scripts scanned, none names one" % paths.size())
	print("")


# Each line of source that names a missing API in code, as "<line>: use <replacement>".
static func _missing_names(source: String) -> Array[String]:
	var found: Array[String] = []
	var text_or_comment := RegEx.create_from_string("\"(?:\\\\.|[^\"\\\\])*\"|'(?:\\\\.|[^'\\\\])*'|#.*")
	var lines := source.split("\n")
	for index: int in range(lines.size()):
		var code := text_or_comment.sub(lines[index], "", true)
		for pattern: String in _MISSING_NAMES:
			if RegEx.create_from_string(pattern).search(code) != null:
				found.append("%d: use %s" % [index + 1, _MISSING_NAMES[pattern]])
	return found


static func _collect_scripts(folder: String, paths: Array[String]) -> void:
	for file_name: String in DirAccess.get_files_at(folder):
		if file_name.ends_with(".gd"):
			paths.append(folder.path_join(file_name))
	for child: String in DirAccess.get_directories_at(folder):
		_collect_scripts(folder.path_join(child), paths)
