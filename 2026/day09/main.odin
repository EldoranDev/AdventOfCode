package main

import aoc "aoc:app"
import am "aoc:math"
import "core:container/queue"
import "core:fmt"

Trace :: enum {
	Obstruction,
	Damaged,
	Vertical = 2,
	Horizontal = 3,
	CornerBelowRight = 5,
	CornerBelowLeft = 7,
	CornerAboveRight = 11,
	CornerAboveLeft = 13,
}

Direction :: enum {
	Up,
	Right,
	Down,
	Left,
}

Trace_set :: bit_set[Trace]
Connection_Set :: bit_set[Direction]

get_trace_from_symbol :: proc(r: rune) -> Trace {
	switch r {
	case '#':
		return .Obstruction
	case '.':
		return .Damaged
	case '|':
		return .Vertical
	case '-':
		return .Horizontal
	case '7':
		return .CornerBelowLeft
	case 'F':
		return .CornerBelowRight
	case 'L':
		return .CornerAboveRight
	case 'J':
		return .CornerAboveLeft
	}

	unreachable()
}

get_symbol_from_trace :: proc(t: Trace) -> rune {
	switch t {
	case .Obstruction:
		return '#'
	case .Damaged:
		return '.'
	case .Vertical:
		return '|'
	case .Horizontal:
		return '-'
	case .CornerBelowLeft:
		return '7'
	case .CornerBelowRight:
		return 'F'
	case .CornerAboveRight:
		return 'L'
	case .CornerAboveLeft:
		return 'J'
	}

	unreachable()
}

Map :: struct {
	traces: map[am.Point2]Trace,
	size:   am.Point2,
}

// Input Parsing
parse_map :: proc(input: []string) -> Map {
	m := Map {
		traces = make(map[am.Point2]Trace),
	}

	for y in 0 ..< len(input) {
		if y > m.size.y do m.size.y = y
		for x in 0 ..< len(input[y]) {
			if x > m.size.x do m.size.x = x

			t := get_trace_from_symbol(rune(input[y][x]))

			m.traces[am.Point2{x, y}] = t
		}
	}

	m.size += 1

	return m
}

// Calculating the cost for p1/p2
get_cost :: proc(m: Map) -> int {
	cost := 0

	for y in 0 ..< m.size.y {
		for x in 0 ..< m.size.x {
			t := m.traces[am.Point2{x, y}]
			if t == .Obstruction || t == .Damaged do continue

			factor := 1 + y + x * 1_000
			cost += factor * int(t)
		}
	}

	return cost
}

// Debuging
print_map :: proc(m: Map) {
	for y in 0 ..< m.size.y {
		for x in 0 ..< m.size.x {
			t, ok := m.traces[am.Point2{x, y}]
			assert(ok, "Invalid shape of map")

			fmt.print(get_symbol_from_trace(t))
		}

		fmt.println()
	}
}

can_connect :: proc(dir: Direction, t: Trace) -> bool {
	switch dir {
	case .Up:
		return t == .Vertical || t == .CornerBelowRight || t == .CornerBelowLeft || t == .Damaged
	case .Right:
		return t == .Horizontal || t == .CornerAboveLeft || t == .CornerBelowLeft || t == .Damaged
	case .Down:
		return t == .Vertical || t == .CornerAboveRight || t == .CornerAboveLeft || t == .Damaged
	case .Left:
		return(
			t == .Horizontal ||
			t == .CornerAboveRight ||
			t == .CornerBelowRight ||
			t == .Damaged \
		)
	}

	unreachable()
}

get_connections :: proc(m: ^Map, p: am.Point2) -> Connection_Set {
	con := Connection_Set{}

	direction_map := [4]am.Point2{{0, -1}, {1, 0}, {0, 1}, {-1, 0}}

	for dir in Direction {
		t, ok := m.traces[p + direction_map[dir]]
		if !ok do continue

		if can_connect(dir, t) {
			con += {dir}
		}
	}

	return con
}

get_directions :: proc(m: ^Map, p: am.Point2) -> Connection_Set {
	c := Connection_Set{}

	direction_map := [4]am.Point2{{0, -1}, {1, 0}, {0, 1}, {-1, 0}}

	for dir in Direction {
		t, ok := m.traces[p + direction_map[dir]]
		if !ok || t == .Obstruction || t == .Damaged do continue

		if can_connect(dir, t) {
			c |= { dir }
		}
	}

	return c
}

solve_trace :: proc(m: ^Map, p: am.Point2,  c: Connection_Set) -> bool {
	// Technically redudant
	if m.traces[p] != .Damaged do return false

	t, found := get_trace_for_cons(c)

	if !found {
		return false
	}

	m.traces[p] = t
	return true
}

solve :: proc(m: ^Map) -> bool {
	edited := false

	for y in 0 ..< m.size.y {
		for x in 0 ..< m.size.x {
			t := am.Point2{x, y}

			edited |= solve_trace(m, t, get_connections(m, t))
			edited |= solve_trace(m, t, get_directions(m, t))
		}
	}

	return edited
}

solve_simple :: proc(m: ^Map) {
	edited := true

	for edited {
		edited = solve(m)
	}
}

get_trace_for_cons :: proc (c: Connection_Set) -> (Trace, bool) {
	switch c {
	case {.Left, .Right}:
		return .Horizontal, true
	case {.Up, .Down}:
		return .Vertical, true
	case {.Up, .Right}:
		return .CornerAboveRight, true
	case {.Up, .Left}:
		return .CornerAboveLeft, true
	case {.Down, .Right}:
		return .CornerBelowRight, true
	case {.Down, .Left}:
		return .CornerBelowLeft, true
	}

	return .Obstruction, false
}

get_options :: proc (m: ^Map, p: am.Point2) -> Trace_set {
	set := Trace_set{}

	dirs := get_directions(m, p)
	cons := get_connections(m, p)

	fmt.println(dirs)
	fmt.println(cons)

	for c in cons {
		if c in dirs do continue

		switch dirs + { c } {
			case {.Up, .Down}:
				set += { .Vertical}
		}
	}

	fmt.println(set)

	return set
}

solve_complex :: proc(m: ^Map) -> bool {
	left := map[am.Point2]Trace_set{}

	get_options(m, am.Point2{0, 2})
	for y in 0..<m.size.y {
		for x in 0..<m.size.x {
			// p := am.Point2{x, y}
			// left[p] = get_options(m, p)
		}
	}

	return true
}

part1 :: proc(input: []string) -> string {
	m := parse_map(input)

	solve_simple(&m)

	return fmt.tprintf("%d", get_cost(m))
}

part2 :: proc(input: []string) -> string {
	m := parse_map(input)
	solve_simple(&m)
	solve_complex(&m)

	print_map(m)

	return "not implemented"
}

main :: proc() {
	result := aoc.run_day(2026, 9, part1, part2)

	fmt.println(result)
}
