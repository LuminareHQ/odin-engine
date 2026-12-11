package engine

import hm "core:container/handle_map"

Entity :: struct {
	handle: hm.Handle32,
	tags: []string,

	active: bool,
	input_enabled: bool,
	visible: bool,

	marked_for_deletion: bool,

	added: proc(layer: ^Layer, world: ^World),
	removed: proc(layer: ^Layer, world: ^World),

	input: proc(layer: ^Layer, world: ^World, input: InputEvent) -> bool,
	fixed_update: proc(layer: ^Layer, world: ^World),
	update: proc(layer: ^Layer, world: ^World),
	render: proc(layer: ^Layer, world: ^World),
}

EntityRef :: struct {
	layer_id: LayerId,
	handle: hm.Handle32,
}

get_entity :: proc{
	layer_get_entity,
	world_get_entity,
}

layer_get_entity :: proc(layer: ^Layer, handle: hm.Handle32) -> ^Entity {
	return hm.get(&layer.entities, handle)
}

world_get_entity :: proc(world: ^World, ref: EntityRef) -> ^Entity {
	for layer in world.layers {
		if layer.id == ref.layer_id {
			return layer_get_entity(layer, ref.handle)
		}
	}
	return nil
}

layer_get_entities_by_tags :: proc(layer: ^Layer, tags: []string) -> [dynamic]^Entity {
	entities : [dynamic]^Entity = {}
	it := hm.iterator_make(&layer.entities)

	for entity, _ in hm.iterate(&it) {
		if contains_all(&entity.tags, tags) {
			append(&entities, entity)
		}
	}

	return entities
}

world_get_entities_by_tags :: proc(world: ^World, tags: []string) -> [dynamic]^Entity {
	entities : [dynamic]^Entity = {}
	defer delete(entities)

	for layer in world.layers {
		for entity in layer_get_entities_by_tags(layer, tags) {
			append(&entities, entity)
		}
	}

	return entities
}
