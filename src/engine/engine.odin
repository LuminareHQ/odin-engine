package engine

import hm "core:container/handle_map"
import rl "vendor:raylib"

@(private)
user_requested_close := false

request_close :: proc() {
	user_requested_close = true
}

Engine :: struct {
	world:   ^World,
	globals: map[typeid]rawptr,
}

run :: proc(engine: ^Engine) {
	rl.InitWindow(1280, 720, "Test")

	fixed_update_accumulator: f64 = 0
	for !rl.WindowShouldClose() && !user_requested_close {
		dt := min(f64(rl.GetFrameTime()), MAX_FRAME_DT)
		fixed_update_accumulator += dt

		entity_iterator := hm.iterator_make(&engine.world.entities)

		// Input
		frame_input: [dynamic; MAX_INPUT_EVENTS]InputEvent = collect_this_frame_input()
		for input in frame_input {
			for entity, handle in hm.iterate(&entity_iterator) {
				if entity.input != nil {
					entity.input(engine.world, input)
				}
			}
		}

		// Fixed Update
		for fixed_update_accumulator >= FIXED_UPDATE_DT {
			for entity, handle in hm.iterate(&entity_iterator) {
				if entity.fixed_update != nil {
					entity.fixed_update(engine.world)
				}
			}
			fixed_update_accumulator -= FIXED_UPDATE_DT
		}

		// Update
		for entity, handle in hm.iterate(&entity_iterator) {
			if entity.update != nil {
				entity.update(engine.world)
			}
		}

		// Render
		rl.BeginDrawing()
		rl.ClearBackground(rl.DARKGRAY)

		for entity, handle in hm.iterate(&entity_iterator) {
			if entity.render != nil {
				entity.render(engine.world)
			}
		}

		rl.EndDrawing()

		for entity, handle in hm.iterate(&entity_iterator) {
			if entity.marked_for_deletion {
				entity.removed(engine.world)
				free(entity)
				hm.remove(&engine.world.entities, handle)
			}
		}
	}

	rl.CloseWindow()
}


new_engine :: proc(world: ^World = nil) -> ^Engine {
	world := world

	if world == nil {
		world = new_world()
	}

	return new_clone(Engine{world = world, globals = make(map[typeid]rawptr)})
}

free_engine :: proc(engine: ^Engine) {
	free_world(engine.world)
	free(engine)
}

set_global :: proc(engine: ^Engine, value: ^$T) {
	engine.globals[typeid_of(T)] = rawptr(value)
}

get_global :: proc(engine: ^Engine, $T: typeid) -> ^T {
	return cast(^T)engine.globals[typeid_of(T)]
}

set_engine_world :: proc(engine: ^Engine, world: ^World) {
	old_world := engine.world

	engine.world = world

	free(old_world)
}
