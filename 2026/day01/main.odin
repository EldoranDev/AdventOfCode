package main

import "aoc:array"
import "core:fmt"
import aoc "aoc:app"

get_highest ::proc(m: map[int]int) -> int {
	idx := -1
	val := min(int)

	for k, v in m {
		if v >= val {
			val = v
			idx = k
		}
	}

	return idx
}

get_lowest :: proc(m: map[int]int) -> int {
	idx := -1
	val := max(int)

	for k, v in m {
		if v <= val {
			val = v
			idx = k
		}
	}

	return idx
}

part1 :: proc(input: []string) -> string {
	nums := array.map_to_int(input)

	counts := make(map[int]int)
	defer delete(counts)

	for line in nums {
		n, ok := counts[line]
		if !ok {
			n = 0
		}

		n += 1

		counts[line] = n
	}

	res := 1

	for i in 0..<3 {
		highest := get_highest(counts)
		delete_key(&counts, highest)

		res *= highest
	}

	return fmt.aprintf("%d", res)
}

part2 :: proc(input: []string) -> string {
	nums := array.map_to_int(input)

	counts := make(map[int]int)
	defer delete(counts)

	for line in nums {
		n, ok := counts[line]
		if !ok {
			n = 0
		}

		n += 1

		counts[line] = n
	}

	res := 1

	for i in 0..<3 {
		lowest := get_lowest(counts)
		delete_key(&counts, lowest)

		res *= lowest
	}

	return fmt.aprintf("%d", res)
}

main :: proc() {
	result := aoc.run_day(
		2026,
		1,
		part1,
		part2,
	)

	fmt.println(result)
}
