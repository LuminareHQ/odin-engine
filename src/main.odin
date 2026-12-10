package main

import "engine"
import "core:fmt"
import rl "vendor:raylib"

MenuLayer :: struct {
	using layer: engine.Layer,
	block_color: rl.Color,
	rect: rl.Rectangle,
} {
	name = "Menu Layer",

	block_color = rl.RED,
	rect = rl.Rectangle{20,20,100,100},


	input = proc(layer: ^engine.Layer, world: ^engine.World, event: ^engine.InputEvent) -> bool {
		return false
	},

	update = proc(layer: ^engine.Layer, world: ^engine.World) {
		self := container_of(layer, type_of(MenuLayer), "layer")
		if rl.CheckCollisionPointRec(rl.GetMousePosition(), self.rect) {
			self.block_color = rl.BLUE
		} else {
			self.block_color = rl.RED
		}
	},

	render = proc(layer: ^engine.Layer, world: ^engine.World) {
		self := container_of(layer, type_of(MenuLayer), "layer")
		rl.DrawRectangleRec(self.rect, self.block_color)
	},
}

main :: proc () {
	game := engine.new_engine()

	engine.world_append_layer(game.world, new_clone(MenuLayer))

	engine.engine_run(game)
}
