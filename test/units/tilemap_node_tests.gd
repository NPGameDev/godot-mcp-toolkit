@tool
extends RefCounted
## Unit tests for painting a deprecated TileMap, which the tilemap code reaches by name
## because an editor built without deprecated APIs has no such class: the class check, and
## a batch painted and undone on one of its layers.

const Testing := preload("res://test/units/testing.gd")
const TilemapCommands := preload("res://addons/godot_mcp_toolkit/commands/tilemap_commands.gd")
const UndoRedoHelpers := preload("res://addons/godot_mcp_toolkit/scene/undo_redo_helpers.gd")

const _LAYER := 1
const _COORD := Vector2i(3, 4)


static func run(testing: Testing) -> void:
	_test_other_nodes_are_not_tile_maps(testing)
	_test_batch_on_a_tile_map(testing)


static func _test_other_nodes_are_not_tile_maps(testing: Testing) -> void:
	testing.begin("TileMap by name: other nodes are not one")
	var node := Node2D.new()
	testing.eq(TilemapCommands.is_tile_map(node), false, "a Node2D is not a TileMap")
	node.free()
	if ClassDB.class_exists("TileMapLayer"):
		var layer: Node = ClassDB.instantiate("TileMapLayer")
		testing.eq(TilemapCommands.is_tile_map(layer), false, "a TileMapLayer is not a TileMap")
		layer.free()
	print("")


static func _test_batch_on_a_tile_map(testing: Testing) -> void:
	testing.begin("TileMap by name: a batch lands on the layer asked for, and undoes")
	if not ClassDB.class_exists("TileMap"):
		print("  (this editor has no TileMap)\n")
		return
	var map: Node = ClassDB.instantiate("TileMap")
	map.add_layer(-1)
	testing.eq(TilemapCommands.is_tile_map(map), true, "a TileMap is one")
	# The editor's undo history calls these two by name, which no headless run drives.
	var helpers := UndoRedoHelpers.new()
	helpers._tilemap_apply_batch(map, _LAYER,
			[{"x": _COORD.x, "y": _COORD.y, "source_id": 2, "atlas_x": 5, "atlas_y": 6}])
	testing.eq(map.get_cell_source_id(_LAYER, _COORD), 2, "the cell has the source")
	testing.eq(map.get_cell_atlas_coords(_LAYER, _COORD), Vector2i(5, 6), "and the atlas tile")
	testing.eq(map.get_cell_source_id(0, _COORD), -1, "the other layer stays empty")
	helpers._tilemap_restore_batch(map, _LAYER,
			[{"coord": _COORD, "source_id": -1, "atlas": Vector2i(-1, -1), "alternative_tile": -1}])
	testing.eq(map.get_cell_source_id(_LAYER, _COORD), -1, "undo clears the cell")
	helpers.free()
	map.free()
	print("")
