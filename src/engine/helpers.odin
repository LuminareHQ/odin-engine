package engine

import "core:slice"

contains_all :: proc(haystack: ^[]$T, needles: []T) -> bool {
	for item in needles {
		if !slice.contains(haystack^, item) {
			return false
		}
	}
	return true
}
