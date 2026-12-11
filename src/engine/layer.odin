package engine

import hm "core:container/handle_map"

LayerId :: distinct u64

Layer :: struct {
	id: LayerId,
	name: string,

	entities: hm.Dynamic_Handle_Map(Entity, hm.Handle32),

	// Whether this Layer is executed in the layer stack/ also disables input and rendering
	active: bool,
	// Whether this layer is notified of input events
	input_enabled: bool,
	// whether this layer is rendered
	visible: bool,

	marked_for_deletion: bool,

	added: proc(layer: ^Layer, world: ^World),
	removed: proc(layer: ^Layer, world: ^World),

	input: proc(layer: ^Layer, world: ^World, input: InputEvent) -> bool,
	fixed_update: proc(layer: ^Layer, world: ^World),
	update: proc(layer: ^Layer, world: ^World),
	render: proc(layer: ^Layer, world: ^World),

	transition: proc(layer: ^Layer, world: ^World),
	suspend: proc(layer: ^Layer, world: ^World)
}

get_layer :: proc{
	get_layer_id,
	get_layer_name,
}

get_layer_id :: proc(world: ^World, id: LayerId) -> ^Layer {
	for layer in world.layers {
		if layer.id == id {
			return layer
		}
	}
	return nil
}

get_layer_name :: proc(world: ^World, name: string) -> ^Layer {
	for layer in world.layers {
		if layer.name == name {
			return layer
		}
	}
	return nil
}


// When the Input function is not implemented on a layer, we default to this one
// It calls the input on that layers entities
@(private)
default_layer_input :: proc(layer: ^Layer, world: ^World, input: InputEvent) {
	iter := hm.iterator_make(&layer.entities)

	for entity, _ in hm.iterate(&iter) {
		entity.input(layer, world, input)
	}
}

@(private)
default_layer_update :: proc(layer: ^Layer, world: ^World) {
	iter := hm.iterator_make(&layer.entities)

	for entity, _ in hm.iterate(&iter) {
		entity.update(layer, world)
	}
}

@(private)
default_layer_fixed_update :: proc(layer: ^Layer, world: ^World) {
	iter := hm.iterator_make(&layer.entities)

	for entity, _ in hm.iterate(&iter) {
		entity.fixed_update(layer, world)
	}
}

@(private)
default_layer_render :: proc(layer: ^Layer, world: ^World) {
	iter := hm.iterator_make(&layer.entities)

	for entity, _ in hm.iterate(&iter) {
		entity.render(layer, world)
	}
}
