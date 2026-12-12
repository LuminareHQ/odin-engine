package engine

import hm "core:container/handle_map"

WorldId :: distinct u64
@(private)
last_used_world_id : WorldId = 0

next_world_id :: proc() -> WorldId {
	last_used_world_id += 1
	return last_used_world_id
}

World :: struct {
	id: WorldId,

	entities: hm.Dynamic_Handle_Map(Entity, hm.Handle32),

	data: map[typeid]rawptr,
}

new_world :: proc() -> ^World {
	return new_clone(World{
		id = next_world_id(),
	})
}

free_world :: proc(world: ^World) {
	hm.dynamic_destroy(&world.entities)
	delete(world.data)
	free(world)
}

set_world_data :: proc(world: ^World, value: ^$T) {
	world.data[typeid_of(T)] = rawptr(value)
}

get_world_data :: proc(world: ^World, $T: typeid) -> ^T {
	return cast(^T)world.data[typeid_of(T)]
}

insert_entity :: proc(world: ^World, entity: Entity) -> ^Entity {
	handle, err := hm.add(&world.entities, entity)

	if err != nil {
		return nil
	}

	entity, ok := hm.get(&world.entities, handle)
	if !ok {
		return nil
	}

	return entity
}
