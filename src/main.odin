package main

import "core:math"
import "core:time"
import "engine"
import "core:fmt"
import rl "vendor:raylib"


ResetButtonLayer :: struct {
	using layer: engine.Layer,
	reset_time: f32,
	timer_length: f32,
} {
	name = "Reset Countdown",

	timer_length = 5,

	active = true,
	visible = true,

	update = proc(layer: ^engine.Layer, world: ^engine.World) {
		self := container_of(layer, type_of(ResetButtonLayer), "layer")
		self.reset_time += rl.GetFrameTime()

		if self.reset_time > self.timer_length {
			layer := engine.get_layer_name(world, "Button Flash Layer")

			if layer != nil {
				layer.input_enabled = true
			}

			self.marked_for_deletion = true
		}
	},

	render = proc(layer: ^engine.Layer, world: ^engine.World) {
		self := container_of(layer, type_of(ResetButtonLayer), "layer")
		time_left : cstring = fmt.caprintf("Resetting: %.1f", self.timer_length - self.reset_time)
		text_size := rl.MeasureTextEx(rl.GetFontDefault(), time_left, 32, 0)
		loc := rl.Vector2{
			32,
			f32(rl.GetRenderHeight()) - text_size.y - 32
		}
		rl.DrawText(time_left, i32(loc.x), i32(loc.y), 32, rl.RAYWHITE)
	}
}

ButtonFlash :: struct {
	using layer: engine.Layer,
	block_color: rl.Color,
	rect: rl.Rectangle,
	num_activated: int,
} {
	name = "Button Flash Layer",

	block_color = rl.RED,
	rect = rl.Rectangle{20,20,100,100},

	num_activated = 0,

	visible = true,
	active = true,
	input_enabled = true,

	input = proc(layer: ^engine.Layer, world: ^engine.World, event: engine.InputEvent) -> bool {
		self := container_of(layer, type_of(ButtonFlash), "layer")

		#partial switch v in event {
		case engine.MouseButtonDownEvent:
			event := event.(engine.MouseButtonDownEvent)
			if rl.CheckCollisionPointRec(rl.GetMousePosition(), self.rect) && event.key == .LEFT {
				fmt.println("WE CLICKED THE BUTTON! and we disabled the layer :P")
				self.input_enabled = false
				self.num_activated += 1
				engine.world_append_layer(world, new_clone(ResetButtonLayer))
			}
			return true
		}
		return false
	},

	update = proc(layer: ^engine.Layer, world: ^engine.World) {
		self := container_of(layer, type_of(ButtonFlash), "layer")

		if rl.CheckCollisionPointRec(rl.GetMousePosition(), self.rect) {
			self.block_color = rl.BLUE
		} else {
			self.block_color = rl.RED
		}

		loc := rl.Vector2{
			f32(rl.GetRenderWidth()) / 2. - self.rect.width / 2,
			f32(rl.GetRenderHeight()) / 2 - self.rect.height / 2,
		}

		self.rect = rl.Rectangle{loc.x, loc.y, self.rect.width, self.rect.height}
	},

	render = proc(layer: ^engine.Layer, world: ^engine.World) {
		self := container_of(layer, type_of(ButtonFlash), "layer")
		opacity : f32 = 1.0 if self.input_enabled else 0.5
		rl.DrawRectangleRec(self.rect, rl.ColorAlpha(self.block_color, opacity))

		button_text : cstring = fmt.caprintf("%i", self.num_activated)
		text_size := rl.MeasureTextEx(rl.GetFontDefault(), button_text, 32, 0)


		loc := rl.Vector2{
			f32(rl.GetRenderWidth() / 2 - i32(text_size.x / 2)),
			f32(rl.GetRenderHeight() / 2 - i32(text_size.y / 2))
		}

		rl.DrawText(button_text, i32(loc.x), i32(loc.y), 32, rl.ColorAlpha(rl.RAYWHITE, opacity))
	},
}



main :: proc () {
	game := engine.new_engine()

	rl.SetConfigFlags(rl.ConfigFlags{
		.WINDOW_RESIZABLE,
		.WINDOW_MAXIMIZED
	})

	engine.world_append_layer(game.world, new_clone(ButtonFlash))

	engine.engine_run(game)
}
