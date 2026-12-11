package engine

import hm "core:container/handle_map"

Entity :: struct {
	id: ^hm.Handle32,

	added: proc(layer: ^Layer, world: ^World),
	removed: proc(layer: ^Layer, world: ^World),

	input: proc(layer: ^Layer, world: ^World, input: InputEvent) -> bool,
	fixed_update: proc(layer: ^Layer, world: ^World),
	update: proc(layer: ^Layer, world: ^World),
	render: proc(layer: ^Layer, world: ^World),
}
