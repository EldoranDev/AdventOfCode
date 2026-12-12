package main

import am "aoc:math"

// Consistency checks used to prune branches in `solve_complex` early.
//
// Both checks work on the "arms" of a trace: the directions a placed trace
// points to. A link between two cells is real when both cells point at each other.

// A global variable rather than a constant: constants can't be indexed with a runtime value.
@(rodata)
DIR_VEC := [Direction]am.Point2 {
	.Up    = {0, -1},
	.Right = {1, 0},
	.Down  = {0, 1},
	.Left  = {-1, 0},
}

opposite_dir :: proc(d: Direction) -> Direction {
	switch d {
	case .Up:    return .Down
	case .Right: return .Left
	case .Down:  return .Up
	case .Left:  return .Right
	}

	unreachable()
}

// The directions a placed trace connects to. Empty for obstructions and damaged tiles.
trace_arms :: proc(t: Trace) -> Connection_Set {
	switch t {
	case .Vertical:         return {.Up, .Down}
	case .Horizontal:       return {.Left, .Right}
	case .CornerBelowRight: return {.Down, .Right}
	case .CornerBelowLeft:  return {.Down, .Left}
	case .CornerAboveRight: return {.Up, .Right}
	case .CornerAboveLeft:  return {.Up, .Left}
	case .Obstruction, .Damaged:
		return {}
	}

	unreachable()
}

is_placed_trace :: proc(t: Trace) -> bool {
	return t != .Obstruction && t != .Damaged
}

// True if the map can no longer be completed into a loop that visits every
// non-obstruction tile:
//
// - a placed trace points at the border, an obstruction, or a placed trace
//   that does not point back
// - a damaged tile has fewer than two neighbours it could still connect to
// - a damaged tile has more than two placed neighbours pointing at it
has_dead_end :: proc(m: ^Map) -> bool {
	for y in 0 ..< m.size.y {
		for x in 0 ..< m.size.x {
			p := am.Point2{x, y}
			t := m.traces[p]

			switch {
			case t == .Obstruction:
				continue

			case t == .Damaged:
				possible := 0
				must := 0

				for d in Direction {
					nt, ok := m.traces[p + DIR_VEC[d]]
					if !ok || nt == .Obstruction do continue

					if nt == .Damaged {
						possible += 1
					} else if opposite_dir(d) in trace_arms(nt) {
						possible += 1
						must += 1
					}
				}

				if possible < 2 || must > 2 do return true

			case:
				for d in trace_arms(t) {
					nt, ok := m.traces[p + DIR_VEC[d]]
					if !ok || nt == .Obstruction do return true
					if nt == .Damaged do continue
					if opposite_dir(d) not_in trace_arms(nt) do return true
				}
			}
		}
	}

	return false
}

// True if the placed traces already contain a closed loop that does not
// cover every non-obstruction tile. Such a loop can never become part of
// the single big circuit.
//
// Every placed trace has exactly two arms, so a group of linked traces
// without any unmatched arm is a closed loop.
has_premature_loop :: proc(m: ^Map) -> bool {
	total := m.size.x * m.size.y - m.obs_count

	visited := make([]bool, m.size.x * m.size.y)
	defer delete(visited)

	stack := make([dynamic]am.Point2)
	defer delete(stack)

	for y in 0 ..< m.size.y {
		for x in 0 ..< m.size.x {
			start := am.Point2{x, y}
			if visited[y * m.size.x + x] || !is_placed_trace(m.traces[start]) do continue

			visited[y * m.size.x + x] = true
			append(&stack, start)

			size := 0
			open_ends := 0

			for len(stack) > 0 {
				c := pop(&stack)
				size += 1

				for d in trace_arms(m.traces[c]) {
					q := c + DIR_VEC[d]
					qt, ok := m.traces[q]

					if !ok || !is_placed_trace(qt) || opposite_dir(d) not_in trace_arms(qt) {
						open_ends += 1
						continue
					}

					qi := q.y * m.size.x + q.x
					if !visited[qi] {
						visited[qi] = true
						append(&stack, q)
					}
				}
			}

			if open_ends == 0 && size != total do return true
		}
	}

	return false
}

// Combined check: false means this branch can be discarded.
is_consistent :: proc(m: ^Map) -> bool {
	return !has_dead_end(m) && !has_premature_loop(m)
}
