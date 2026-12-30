@tool
extends TileMapLayer

## Resize the whole altar around its tile center, including the item and collision.
@export_range(0.25, 3.0, 0.05, "or_greater") var altar_scale: float = 1.0:
	get:
		return scale.x
	set(value):
		var cells := get_used_cells()
		var pivot := map_to_local(cells[0]) if not cells.is_empty() else Vector2.ZERO
		var center := transform * pivot
		scale = Vector2.ONE * maxf(0.25, value)
		position += center - transform * pivot

## Each layer holds one altar. Assign a texture to display an item or clear it with null.
@export var item_texture: Texture2D:
	set(value):
		item_texture = value
		_refresh_item()

@export_range(8, 48) var item_size := 22:
	set(value):
		item_size = value
		_refresh_item()


func _ready() -> void:
	changed.connect(_refresh_item)
	_refresh_item()


func _refresh_item() -> void:
	if not is_node_ready():
		return
	var item: Sprite2D = $Item
	var cells := get_used_cells()
	item.texture = item_texture
	item.visible = item_texture != null and not cells.is_empty()
	if not item.visible:
		return
	item.position = map_to_local(cells[0]) + Vector2(0, -18)
	var dimensions := item_texture.get_size()
	item.scale = Vector2.ONE * item_size / maxf(1.0, maxf(dimensions.x, dimensions.y))
