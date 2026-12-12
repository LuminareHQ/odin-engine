package engine

import hm "core:container/handle_map"

Group :: struct {
	handle: hm.Handle32,

	marked_for_deletion: bool,
}
