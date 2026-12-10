package engine

LayerId :: distinct u64

Layer :: struct {
	id: LayerId,
	name: string,

	visible: bool,
	active: bool,
	input_enabled: bool,

	added: proc(layer: ^Layer, world: ^World),
	removed: proc(layer: ^Layer, world: ^World),

	//
	input: proc(layer: ^Layer, world: ^World, input: ^InputEvent) -> bool,
	fixed_update: proc(layer: ^Layer, world: ^World),
	update: proc(layer: ^Layer, world: ^World),
	render: proc(layer: ^Layer, world: ^World),

	transition: proc(layer: ^Layer, world: ^World),
	suspend: proc(layer: ^Layer, world: ^World)
}

// When the Input function is not implemented on a layer, we default to this one
// It calls the input on that layers entities
@(private)
default_layer_input :: proc(layer: ^Layer, world: ^World, input: ^InputEvent) {

}
