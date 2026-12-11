package engine

import hm "core:container/handle_map"
import "core:fmt"
import "core:slice"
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

	fixed_update_accumulator: f64 = 0
	for !rl.WindowShouldClose() {
		dt := min(f64(rl.GetFrameTime()), MAX_FRAME_DT)
		fixed_update_accumulator := dt

		// GameInputc
		this_frame_input: [dynamic;
		MAX_INPUT_EVENTS_PER_FRAME]InputEvent = collect_this_frame_input()


		active_input_layers, _ := slice.filter(
			engine.world.layers[:],
			proc(layer: ^Layer) -> bool {return layer.input_enabled && layer.active},
		)
		for input in this_frame_input {
			#reverse for &layer in active_input_layers {
				if layer.input != nil {
					layer.input(layer, engine.world, input)
				} else {
					default_layer_input(layer, engine.world, input)
				}
			}
		}

		active_update_layers, _ := slice.filter(
			engine.world.layers[:],
			proc(layer: ^Layer) -> bool {return layer.active},
		)
		// Update
		for &layer in active_update_layers {
			if layer.update != nil {
				layer.update(layer, engine.world)
			} else {
				default_layer_update(layer, engine.world)
			}
		}
		// Fixed Update
		for fixed_update_accumulator >= FIXED_UPDATE_DT {
			for &layer in active_update_layers {
				if layer.fixed_update != nil {
					layer.fixed_update(layer, engine.world)
				} else {
					default_layer_fixed_update(layer, engine.world)
				}
			}
			fixed_update_accumulator -= FIXED_UPDATE_DT
		}
		// Render

		active_render_layers, _ := slice.filter(
			engine.world.layers[:],
			proc(layer: ^Layer) -> bool {return layer.visible && layer.active},
		)
		rl.BeginDrawing()
		rl.ClearBackground(rl.BLACK)
		for &layer in active_render_layers {
			if layer.render != nil {
				layer.render(layer, engine.world)
			} else {
				default_layer_render(layer, engine.world)
			}
		}
		rl.EndDrawing()

		layer_idx := 0
		for engine.world.layers[layer_idx] != nil {
			layer := engine.world.layers[layer_idx]
			it := hm.iterator_make(&layer.entities)

			for entity, handle in hm.iterate(&it) {
				if entity.marked_for_deletion {
					hm.remove(&layer.entities, handle)
				}
			}

			if layer.marked_for_deletion {
				ordered_remove(&engine.world.layers, layer_idx)
			} else {
				layer_idx += 1
			}
			if layer_idx >= len(engine.world.layers) {break}
		}
	}

	rl.CloseWindow()
}
