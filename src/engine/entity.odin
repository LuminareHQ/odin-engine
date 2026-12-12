package engine

import hm "core:container/handle_map"

Entity :: struct {
	handle: hm.Handle32,
	tags: []string,

	marked_for_deletion: bool,

	_initialized: bool,
	added: proc(world: ^World),

	removed: proc(world: ^World),

	input: proc(world: ^World, input: InputEvent) -> bool,
	fixed_update: proc(world: ^World),
	update: proc(world: ^World),
	render: proc(world: ^World),
}

queue_free :: proc(thing: ^$T)
where
type_of(T) == Entity ||
type_of(T) == Group
{
	thing.marked_for_deletion = true
}
