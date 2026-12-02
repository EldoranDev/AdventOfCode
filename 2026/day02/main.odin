package main

import "core:slice"
import "aoc:array"
import "core:strings"
import "core:fmt"
import aoc "aoc:app"

Waypoints :: enum u8 {
	R = 'r',
	O = 'o',
	Y = 'y',
	G = 'g',
	B = 'b',
	V = 'v',
}

get_pos :: #force_inline proc (a: Waypoints) -> int {
	switch a {
	case .R:
		return 0
	case .O:
		return 1
	case .Y:
		return 2
	case .G:
		return 3
	case .B:
		return 4
	case .V:
		return 5
	}

	return -1
}

get_key :: #force_inline proc (a: Waypoints) -> int {
	switch a {
	case .R:
		return 0
	case .O:
		return 5
	case .Y:
		return 4
	case .G:
		return 3
	case .B:
		return 2
	case .V:
		return 1
	}

	return -1
}

get_distance :: proc (a, b: Waypoints) -> int {
	d := get_pos(b) - get_pos(a)

	if d == 0 {
		d = 6
	} else if d < 0 {
		d = 6 + d
	}

	return d
}

part1 :: proc(input: []string) -> string {
	dist := 0
	pos : Waypoints = .R

	for c in input[0] {
		n := Waypoints(c)

		dist += get_distance(pos, n)
		pos = n
	}

    return fmt.aprintf("%d", dist)
}

part2 :: proc(input: []string) -> string {
	inp := array.map_to(strings.split(input[0], ""), proc(c: string) -> Waypoints {
		return Waypoints(c[0])
	})

	C := [6]int {}

	for j in inp do C[get_key(j)] += 1

	for m in 1..<6 {
		C[m] += C[m-1]
	}

	B := make([]Waypoints, len(inp))

	for j := len(inp)-1; j >= 0; j -= 1 {
		B[C[get_key(inp[j])]-1] = inp[j]
		C[get_key(inp[j])] -= 1
	}

	dist := 0
	pos : Waypoints = .R

	for c in B {
		n := Waypoints(c)

		dist += get_distance(pos, n)
		pos = n
	}

    return fmt.aprintf("%d", dist)
}

main :: proc() {
	result := aoc.run_day(
		2026,
		2,
		part1,
		part2,
	)

	fmt.println(result)
}
