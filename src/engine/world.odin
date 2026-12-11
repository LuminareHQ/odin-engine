package engine

import hm "core:container/handle_map"

WorldId :: distinct u64

NEW_WORLD_INDEX : WorldId = 0

World :: struct {
	id: WorldId,

	layers: [dynamic]^Layer,
	next_layer_id: LayerId,
}

new_world :: proc () -> ^World {
	return new(World)
}

world_append_layer :: proc(world: ^World, layer: ^Layer) {
	append(&world.layers, layer)
}

world_insert_layer :: proc(world: ^World, layer: ^Layer, index: int) {
	inject_at(&world.layers, index, layer)
}

world_insert_layer_above :: proc(world: ^World, layer, new_layer: ^Layer) {
	layer_idx := 0

	for idx in world.layers
}

world_insert_layer_below :: proc(world: ^World, layer, new_layer: ^Layer) {
	layer_idx := 0
}
