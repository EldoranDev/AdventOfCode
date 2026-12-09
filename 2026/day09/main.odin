package main

import aoc "aoc:app"
import am "aoc:math"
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
	obs_count: int,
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

			if t == .Obstruction {
				m.obs_count += 1
			}

			m.traces[am.Point2{x, y}] = t
		}
	}

	m.size += 1

	return m
}

clone_map :: proc(m: ^Map, allocator := context.allocator) -> Map {
	nm := Map {
		traces = make(map[am.Point2]Trace, len(m.traces), allocator),
		size = { m.size.x, m.size.y },
		obs_count = m.obs_count,
	}

	for k, v in m.traces {
		nm.traces[k] = v
	}

	return nm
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

get_next_dir :: proc (t: Trace, d: Direction) -> Direction {
	switch t {
	case .CornerBelowRight:
		if d == .Up do return .Right
		if d == .Left do return .Down

		assert(false, "Entered from invalid angle")
	case .CornerBelowLeft:
		if d == .Up do return .Left
		if d == .Right do return .Down

		assert(false, "Entered from invalid angle")
	case .CornerAboveRight:
		if d == .Down do return .Right
		if d == .Left do return .Up

		assert(false, "Entered from invalid angle")
	case .CornerAboveLeft:
		if d == .Down do return .Left
		if d == .Right do return .Up
	case .Horizontal, .Vertical:
		return d
	case .Obstruction, .Damaged:
		assert(false, "Entered ivalid trace")
	}

	unreachable()
}

// Returns if the map consists of a single loop and if its closed or not
check_loop :: proc (m: ^Map, p: am.Point2) -> (full: bool, closed: bool) {
	direction_map := [4]am.Point2{{0, -1}, {1, 0}, {0, 1}, {-1, 0}}

	size := 1
	curr := p
	dir : Direction

	#partial switch m.traces[p] {
	case .Vertical: dir = .Up
	case .Horizontal: dir = .Left
	case .CornerBelowRight: dir = .Right
	case .CornerBelowLeft: dir = .Left
	case .CornerAboveRight: dir = .Right
	case .CornerAboveLeft: dir = .Left
	}

	curr += direction_map[dir]

	for curr != p {
		if m.traces[curr] == .Damaged do return false, false

		dir = get_next_dir(m.traces[curr], dir)
		// Step
		size += 1
		curr += direction_map[dir]
	}

	return size == m.size.x * m.size.y - m.obs_count, true
}

get_options :: proc (m: ^Map, p: am.Point2) -> Trace_set {
	set := Trace_set{}

	dirs := get_directions(m, p)
	cons := get_connections(m, p)

	for c in cons {
		// skipping that it detects itself
		if c in dirs do continue

		// Get the trace that would work at that point
		t, found := get_trace_for_cons(dirs + { c })
		if !found do continue

		set += { t }
	}

	return set
}

find_unsolved :: proc (m: ^Map) -> (am.Point2, bool){
	for y in 0..<m.size.y {
		for x in 0..<m.size.x {
			p := am.Point2{x, y}
			if m.traces[p] != .Damaged do continue

			return p, true
		}
	}

	return {}, false
}

solve_complex :: proc(m: ^Map) -> (Map, bool) {
	left := map[am.Point2]Trace_set{}

	t, found := find_unsolved(m)
	if !found {
		done, _ := check_loop(m, {3, 0})
		return m^, done
	}

	options := get_options(m, t)

	for opt in options {
		tempMap := clone_map(m)
		tempMap.traces[t] = opt

		solve_simple(&tempMap)


		// TODO: this only finds loops in the trace placed this round
		// not the ones that might start to exist because of the solve_simple now
		// A check that discards those as well is required
		full, closed := check_loop(&tempMap, t)

		if closed && !full {
			continue
		}

		res, correct := solve_complex(&tempMap)

		if correct {
			return res, correct
		}
	}

	return {}, false
}

part1 :: proc(input: []string) -> string {
	m := parse_map(input)

	solve_simple(&m)

	print_map(m)

	return fmt.tprintf("%d", get_cost(m))
}

part2 :: proc(input: []string) -> string {
	m := parse_map(input)
	solve_simple(&m)
	res, _ := solve_complex(&m)

	return fmt.tprintf("%d", get_cost(res))
}

main :: proc() {
	result := aoc.run_day(2026, 9, part1, part2)

	fmt.println(result)
}
