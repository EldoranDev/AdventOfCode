package aoc_math

import "core:math"

get_triangular_root :: proc(x: int) -> f64 {
	return (math.sqrt(1 + 8 * f64(x)) - 1) / 2
}

get_triangular_number :: proc(n: int) -> int {
	return int(f64(n) * (f64(n) + 1) / 2.)
}
