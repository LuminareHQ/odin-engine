package engine

import rl "vendor:raylib"

collect_this_frame_input :: proc() -> [dynamic; MAX_INPUT_EVENTS_PER_FRAME]InputEvent {
	events: [dynamic; MAX_INPUT_EVENTS_PER_FRAME]InputEvent = {}

	for key in rl.KeyboardKey {
		if key == .KEY_NULL {
			continue
		}

		if rl.IsKeyPressed(key) {
			append(&events, KeyDownEvent{key})
		}
		if rl.IsKeyReleased(key) {
			append(&events, KeyUpEvent{key})
		}
	}

	for button in rl.MouseButton {
		if rl.IsMouseButtonPressed(button) {
			append(&events, MouseButtonDownEvent{button})
		}
		if rl.IsMouseButtonReleased(button){
			append(&events, MouseButtonUpEvent{button})
		}
	}

	delta := rl.GetMouseDelta()
	if delta.x != 0 || delta.y != 0 {
		append(&events, MouseMoveEvent {
			position = rl.GetMousePosition(),
			delta = delta,
		})
	}

	scroll := rl.GetMouseWheelMove()
	if scroll != 0 {
		append(&events, MouseScrolledEvent{scroll})
	}

	return events
}

InputEvent :: union {
	MouseMoveEvent,
	MouseScrolledEvent,
	MouseButtonDownEvent,
	MouseButtonUpEvent,
	KeyDownEvent,
	KeyUpEvent,
}

MouseMoveEvent :: struct {
	position: rl.Vector2,
	delta: rl.Vector2,
}

MouseScrolledEvent :: struct {
	delta: f32,
}

MouseButtonDownEvent :: struct {
	key: rl.MouseButton,
}

MouseButtonUpEvent :: struct {
	key: rl.MouseButton,
}

KeyDownEvent :: struct {
	key: rl.KeyboardKey,
}

KeyUpEvent :: struct {
	key: rl.KeyboardKey,
}
