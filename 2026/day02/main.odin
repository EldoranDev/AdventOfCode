package main

import "core:slice"
import "aoc:array"
import "core:strings"
import "core:fmt"
import aoc "aoc:app"

Waypoints :: []u8{ 'r', 'o', 'y', 'g', 'b', 'v'}

get_distance :: proc (a, b: int) -> int {
	d := b - a

	if d == 0 {
		d = 6
	} else if d < 0 {
		d = 6 + d
	}

	return d
}

part1 :: proc(input: []string) -> string {
	inp := array.map_to(strings.split(input[0], ""), proc(c: string) -> int {
		i, _ := slice.linear_search(Waypoints, c[0])
		return i
	})

	dist := 0
	pos := 0

	for n in inp {
		dist += get_distance(pos, n)
		pos = n
	}

    return fmt.aprintf("%d", dist)
}

part2 :: proc(input: []string) -> string {
	inp := array.map_to(strings.split(input[0], ""), proc(c: string) -> int {
		i, _ := slice.linear_search(Waypoints, c[0])
		return i
	})

	dist := 0
	pos := 0

	for len(inp) > 0 {
		slice.sort_by_cmp_with_data(inp, proc(a, b: int, data: rawptr) -> slice.Ordering {
			pos := (^int)(data)

			ad := get_distance(pos^, a)
			bd := get_distance(pos^, b)

			switch true {
				case ad == bd:
					return .Equal
				case ad < bd:
					return .Greater
				case ad > bd:
					return .Less
			}
			return .Equal
		}, rawptr(&pos))

		dist += get_distance(pos, inp[0])
		pos = inp[0]

		inp = inp[1:]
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
