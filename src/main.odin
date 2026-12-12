package main

import "core:fmt"
import e "engine"
import rl "vendor:raylib"

Thing :: struct {
	using entity: e.Entity
} {
	input = proc(world: ^e.World, event: e.InputEvent) -> bool {
		fmt.println(event)
		return false
	},

	update = proc(world: ^e.World) {
		frame_count := e.get_world_data(world, FrameCount)
		frame_count.count += 1
	},

	fixed_update = proc(world: ^e.World) {
		fixed_count := e.get_world_data(world, FixedCount)
		fixed_count.count += 1

		// if fixed_count.count > 10 do e.request_close()
	},

	render = proc(world: ^e.World) {
		frame_count := e.get_world_data(world, FrameCount)
		fixed_count := e.get_world_data(world, FixedCount)

		rl.DrawText(fmt.ctprint(frame_count), 10, 10, 32, rl.RAYWHITE)
		rl.DrawText(fmt.ctprint(fixed_count), 10, 80, 32, rl.RAYWHITE)
	}
}

FrameCount :: struct {
	count: i64
}

FixedCount :: struct {
	count: i64
}

import "core:mem"

main :: proc() {
	track: mem.Tracking_Allocator
	mem.tracking_allocator_init(&track, context.allocator)
	context.allocator = mem.tracking_allocator(&track)

	defer {
		for _, leak in track.allocation_map {
			fmt.printf("%v: leaked %v bytes\n", leak.location, leak.size)
		}
		for bad_free in track.bad_free_array {
			fmt.printf("%v: bad free at %p\n", bad_free.location, bad_free.memory)
		}
		mem.tracking_allocator_destroy(&track)
	}

	engine := e.new_engine()
	world := e.new_world()

	e.set_engine_world(engine, world)

	e.set_world_data(world, &FrameCount{0})
	e.set_world_data(world, &FixedCount{0})

	e.insert_entity(world, Thing)

	e.run(engine)

	e.free_engine(engine)
}
