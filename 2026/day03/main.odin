package main

import "core:fmt"
import aoc "aoc:app"
import m "aoc:math"

get_tree_map :: proc(input: []string) -> map[m.Point2]bool {
	trees := make(map[m.Point2]bool)

	for y in 0..<len(input) {
		for x in 0..<len(input[0]) {
			if input[y][x] != '#' {
				continue
			}

			trees[m.Point2{x, y}] = false
		}
	}

	return trees
}

get_squares :: proc (trees: ^map[m.Point2]bool, rotated: bool) -> int {
	count := 0

	for tree, &done in trees {
		for p2, d in trees {
			if d || tree == p2 do continue

			if !rotated && tree.y != p2.y do continue

			d1 := p2 - tree
			d2 := m.Point2{
				-d1.y,
				d1.x
			}

			if p3, ok := trees[tree+d2]; !ok || p3{
				continue
			}

			if p4, ok := trees[tree + d1 + d2]; !ok || p4 {
				continue
			}

			count +=1
		}

		done = true
	}

	return count
}

part1 :: proc(input: []string) -> string {
	trees := get_tree_map(input)

	return fmt.aprintf("%d", get_squares(&trees, false))
}

part2 :: proc(input: []string) -> string {
	trees := get_tree_map(input)

	return fmt.aprintf("%d", get_squares(&trees, true))
}

main :: proc() {
	result := aoc.run_day(
		2026,
		3,
		part1,
		part2,
	)

	fmt.println(result)
}
