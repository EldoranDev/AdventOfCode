package main

import "core:math/linalg"
import aoc "aoc:app"
import am "aoc:math"
import "core:fmt"
import "core:slice"
import "core:strconv"
import "core:strings"

Led :: struct {
	id:          int,
	connections: [dynamic]int,
	pos:         am.Point2,
	done:        bool,
}

PlaceMode :: enum {
	Horizontal,
	Vertical,
}

ModActions :: enum {
	Rotate,
	FlipX,
	FlipY,
}

List :: map[int]^Led
Grid :: map[am.Point2]^Led

Transform :: struct {
    swap: bool,
    sign: am.Point2,
}

add_connection :: proc(grid: ^List, from, to: int) {
	if !(from in grid) {
		led := new(Led)
		led.id = from
		led.connections = make([dynamic]int)

		grid[from] = led
	}

	if !(to in grid) {
		led := new(Led)
		led.id = to
		led.connections = make([dynamic]int)

		grid[to] = led
	}

	append(&grid[from].connections, to)
	append(&grid[to].connections, from)
}

place_node :: proc(grid: ^Grid, led: ^Led, pos: am.Point2) {
	grid[pos] = led
	led.pos = pos
	led.done = true
}

get_next :: proc(list: ^List, a, b: ^Led) -> ^Led {
	for ac in a.connections {
		if !slice.contains(b.connections[:], ac) || list[ac].done {
			continue
		}

		return list[ac]
	}

	return nil
}

place_last :: proc(grid: ^Grid, list: ^List, node: ^Led, mode: PlaceMode) -> ^Led {
	for n in node.connections {
		if list[n].done do continue

		switch mode {
		case .Horizontal:
			place_node(grid, list[n], node.pos + am.Point2{1, 0})
		case .Vertical:
			place_node(grid, list[n], node.pos + am.Point2{0, 1})
		}

		return list[n]
	}

	return nil
}

build_grid :: proc(input: []string) -> (Grid, ^List, int) {
	nodes := new(List)
	grid := make(Grid)

	// Parse the Input
	for line in input {
		parts := strings.split(line, "-", allocator = context.temp_allocator)
		from, fok := strconv.parse_int(parts[0])
		assert(fok, "Invalid Parsing")

		targets := strings.split(parts[1], ",", allocator = context.temp_allocator)
		for t in targets {
			to, tok := strconv.parse_int(t)
			assert(tok, "Invalid Parsing")
			add_connection(nodes, from, to)
		}
	}

	// Find corner to start (one of the 4 nodes with only 2 connections)
	start: ^Led = nil
	for _, led in nodes {
		if len(led.connections) == 2 {
			start = led
			break
		}
	}
	assert(start != nil)

	place_node(&grid, start, start.pos)
	place_node(&grid, nodes[start.connections[0]], start.pos + am.Point2{1, 0})
	place_node(&grid, nodes[start.connections[1]], start.pos + am.Point2{0, 1})

	row := 0

	a := nodes[start.connections[0]]
	b := nodes[start.connections[1]]

	next: ^Led = get_next(nodes, a, b)

	for next != nil {
		place_node(&grid, next, am.Point2{a.pos.x, b.pos.y})

		a = place_last(&grid, nodes, a, .Horizontal)
		if a == nil {
			row += 1

			a = grid[am.Point2{1, row}]
			b = place_last(&grid, nodes, grid[am.Point2{0, row}], .Vertical)

			if b == nil {
				break
			}
		} else {
			b = next
		}

		next = get_next(nodes, a, b)
	}

	last := place_last(&grid, nodes, a, .Horizontal)

	return grid, nodes, row
}

apply :: proc(t: Transform, p: am.Point2) -> am.Point2 {
	q := p.yx if t.swap else p
	return q * t.sign
}

is_mirror :: proc(t: Transform) -> bool {
	det := t.sign.x * t.sign.y
	if t.swap do det = -det
	return det < 0
}

find_transform :: proc(current, target: []am.Point2) -> (Transform, bool) {
    for swap in ([]bool{true, false}) {
        for sx in ([]int{1, -1}) {
			for sy in ([]int{1, -1}) {
				t := Transform{swap, {sx, sy}}
				ok := true
				for p, i in current {
					if apply(t, p) != target[i] { ok = false; break }
				}
				if ok do return t, true
			}
		}
    }

    return Transform{}, false
}

transfor_grid :: proc(grid: ^Grid, transform: Transform) -> Grid {
    out := make(Grid)

    for p, led in grid {
        led.pos = apply(transform, led.pos)
        out[led.pos] = led
    }

    return out
}

move_grid :: proc(grid: ^Grid, offset: am.Point2) -> Grid {
    out := make(Grid)

    for p, led in grid {
        led.pos += offset
        out[led.pos] = led
    }

    return out
}

part1 :: proc(input: []string) -> string {
	grid, _, size := build_grid(input)

	return fmt.tprintf("%d", grid[am.Point2{size, size} / 2].id)
}

part2 :: proc(input: []string) -> string {
    grid, nodes, size := build_grid(input)

	p1 := am.Point2{47,30}
	p2 := am.Point2{29,59}
	p3 := am.Point2{56,35}

	target := 2026

    t, na := find_transform(
        []am.Point2{
            nodes[1].pos - nodes[2].pos,
            nodes[1].pos - nodes[3].pos,
            nodes[2].pos - nodes[3].pos,
        },
        []am.Point2{
            p1 - p2,
            p1 - p3,
            p2 - p3,
        },
    )

    if na {
        grid = transfor_grid(&grid, t)
    }

    offset := p1 - nodes[1].pos

	return fmt.tprintf("%d", nodes[target].pos + offset)
}

main :: proc() {
	result := aoc.run_day(2026, 6, part1, part2)

	fmt.println(result)
}
