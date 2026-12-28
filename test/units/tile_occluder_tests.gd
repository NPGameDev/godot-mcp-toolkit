@tool
extends RefCounted
## Unit tests for a tile's occluder, which tileset_tile_data.gd sets through a single-occluder
## method or, from Godot 4.4 on, through a list of occluders.

const Testing := preload("res://test/units/testing.gd")
const TextureCommands := preload("res://addons/godot_mcp_toolkit/commands/texture_commands.gd")
const TilesetTileData := preload("res://addons/godot_mcp_toolkit/commands/tileset/tileset_tile_data.gd")

const _TILE := Vector2i(16, 16)


static func run(testing: Testing) -> void:
	testing.begin("Tile occluder: set, replaced and cleared as the layer's only one")
	var tile_set := TileSet.new()
	tile_set.tile_size = _TILE
	tile_set.add_occlusion_layer()
	var atlas := TileSetAtlasSource.new()
	atlas.texture = ImageTexture.create_from_image(TextureCommands.blank_image(_TILE.x, _TILE.y))
	atlas.texture_region_size = _TILE
	tile_set.add_source(atlas)
	atlas.create_tile(Vector2i.ZERO)
	var tile_data := atlas.get_tile_data(Vector2i.ZERO, 0)

	var first := OccluderPolygon2D.new()
	TilesetTileData.set_tile_occluder(tile_data, 0, first)
	testing.ok(_occluder(tile_data) == first, "the occluder is set")
	var second := OccluderPolygon2D.new()
	TilesetTileData.set_tile_occluder(tile_data, 0, second)
	testing.ok(_occluder(tile_data) == second, "a second call replaces it")
	if tile_data.has_method("get_occluder_polygons_count"):
		testing.eq(tile_data.call("get_occluder_polygons_count", 0), 1, "and adds no other")
	TilesetTileData.set_tile_occluder(tile_data, 0, null)
	testing.ok(_occluder(tile_data) == null, "null clears it")
	print("")


static func _occluder(tile_data: TileData) -> OccluderPolygon2D:
	if tile_data.has_method("get_occluder_polygon"):
		return tile_data.call("get_occluder_polygon", 0, 0)
	return tile_data.call("get_occluder", 0)
