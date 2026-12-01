package main

import "core:math/bits"
import "core:math"
import "core:strconv"
import "core:fmt"
import aoc "aoc:app"

get_highest ::proc(m: map[string]int) -> string {
	idx := ""
	val := 0

	for k, v in m {
		if v >= val {
			val = v
			idx = k
		}
	}

	return idx
}

get_lowest :: proc(m: map[string]int) -> string {
	idx := ""
	val := bits.I32_MAX

	for k, v in m {
		if v <= val {
			val = v
			idx = k
		}
	}

	return idx
}

part1 :: proc(input: []string) -> string {
	counts := make(map[string]int)
	defer delete(counts)

	for line in input {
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

		num, _ := strconv.parse_int(highest, 10)

		res *= num
	}

	return fmt.aprintf("%d", res)
}

part2 :: proc(input: []string) -> string {
	counts := make(map[string]int)
	defer delete(counts)

	for line in input {
		n, ok := counts[line]
		if !ok {
			n = 0
		}

		n += 1

		counts[line] = n
	}

	res := 1

	for i in 0..<3 {
		highest := get_lowest(counts)

		delete_key(&counts, highest)

		num, _ := strconv.parse_int(highest, 10)

		res *= num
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
