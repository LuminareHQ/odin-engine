package engine

import hm "core:container/handle_map"

LayerId :: distinct u64

Layer :: struct {
	id: LayerId,
	name: string,

	entities: hm.Dynamic_Handle_Map(hm.Handle32, Entity),

	visible: bool,
	active: bool,
	input_enabled: bool,

	added: proc(layer: ^Layer, world: ^World),
	removed: proc(layer: ^Layer, world: ^World),

	input: proc(layer: ^Layer, world: ^World, input: InputEvent) -> bool,
	fixed_update: proc(layer: ^Layer, world: ^World),
	update: proc(layer: ^Layer, world: ^World),
	render: proc(layer: ^Layer, world: ^World),

	transition: proc(layer: ^Layer, world: ^World),
	suspend: proc(layer: ^Layer, world: ^World)
}

// When the Input function is not implemented on a layer, we default to this one
// It calls the input on that layers entities
@(private)
default_layer_input :: proc(layer: ^Layer, world: ^World, input: InputEvent) {
	iter := hm.iterator_make(&layer.entities)

	for _, entity in hm.iterate(&iter) {
		entity.input(layer, world, input)
	}
}

@(private)
default_layer_update :: proc(layer: ^Layer, world: ^World) {
	iter := hm.iterator_make(&layer.entities)

	for _, entity in hm.iterate(&iter) {
		entity.update(layer, world)
	}
}

@(private)
default_layer_fixed_update :: proc(layer: ^Layer, world: ^World) {
	iter := hm.iterator_make(&layer.entities)

	for _, entity in hm.iterate(&iter) {
		entity.fixed_update(layer, world)
	}
}

@(private)
default_layer_render :: proc(layer: ^Layer, world: ^World) {
	iter := hm.iterator_make(&layer.entities)

	for _, entity in hm.iterate(&iter) {
		entity.render(layer, world)
	}
}
