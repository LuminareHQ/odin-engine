package engine

import "core:fmt"
import rl "vendor:raylib"
import "vendor:windows/GameInput"

Engine :: struct {
	world: ^World,
}

MenuLayer :: struct {
	using layer: Layer,
}{}

new_engine :: proc() -> ^Engine {
	return new_clone(Engine{new(World)})
}

engine_run :: proc(engine: ^Engine) {
	rl.InitWindow(1280, 720, "Test")

	for !rl.WindowShouldClose() {
		// GameInput
		this_frame_input: [dynamic;
		MAX_INPUT_EVENTS_PER_FRAME]InputEvent = collect_this_frame_input()

		for &input in this_frame_input {
			#reverse for &layer in engine.world.layers {
				if layer.input != nil {
					layer.input(layer, engine.world, &input)
				} else {

				}
			}
		}
		// Update
		for &layer in engine.world.layers {
			if layer.update != nil {
				layer.update(layer, engine.world)
			}
		}
		// Render
		rl.BeginDrawing()
		rl.ClearBackground(rl.BLACK)
		for &layer in engine.world.layers {
			if layer.render != nil {
				layer.render(layer, engine.world)
			}
		}
		rl.EndDrawing()
	}

	rl.CloseWindow()
}
