package main

import "core:container/queue"
import "core:fmt"
import aoc "aoc:app"
import m "aoc:math"


part1 :: proc(input: []string) -> string {
	trees := make(map[m.Point2]bool)
	defer delete(trees)

	sizeX := len(input[0])
	sizeY := len(input)

	q : queue.Queue(m.Point2)
	queue.init(&q)

	for y in 0..<sizeY {
		for x in 0..<sizeX {
			if input[y][x] != '#' {
				continue
			}

			queue.push_back(&q, m.Point2{x ,y})
			trees[m.Point2{x, y}] = false
		}
	}

	count := 0

	// go through all trees
	for queue.len(q) > 0 {
		k := queue.dequeue(&q)

		// check for squares
		for d := 1; k.x + d < sizeX && k.y + d < sizeY; d += 1 {
			points := []m.Point2{
				m.Point2{k.x, k.y + d},
				m.Point2{k.x + d, k.y},
				m.Point2{k.x + d, k.y + d}
			}

			y, oky := trees[points[0]]
			x, okx := trees[points[1]]
			o, okm := trees[points[2]]

			// if there is no tree on the other 3 edges continue search
			if !okx || !oky || !okm do continue
			// if one of the trees is already done this square already exists
			if x || y || o do continue

			// detected unfound square
			count += 1
		}

		// All squares for this tree found, mark as done
		trees[k] = true
	}

    return fmt.aprintf("%d", count)
}

part2 :: proc(input: []string) -> string {
    return "not implemented"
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
