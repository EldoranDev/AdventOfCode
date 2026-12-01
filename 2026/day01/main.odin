package main

import "core:slice"
import "aoc:array"
import "core:fmt"
import aoc "aoc:app"

entry :: struct {
	key: int,
	val: int,
}

part1 :: proc(input: []string) -> string {
	nums := array.map_to_int(input)

	count := make(map[int]int)
	highest := make([dynamic]entry)

	defer delete(count)
	defer delete(highest)

	for line in nums {
		if val, ok := &count[line]; ok {
			val^ += 1
		} else {
			count[line] = 1
		}
	}

	for k, v in count do append(&highest, entry{k, v})

	slice.sort_by(highest[:], proc(a, b: entry) -> bool { return a.val > b.val})

	res := 1

	for i in 0..<3 do res *= highest[i].key

	return fmt.aprintf("%d", res)
}

part2 :: proc(input: []string) -> string {
	nums := array.map_to_int(input)

	count := make(map[int]int)
	lowest := make([dynamic]entry)

	defer delete(count)
	defer delete(lowest)

	for line in nums {
		if val, ok := &count[line]; ok {
			val^ += 1
		} else {
			count[line] = 1
		}
	}

	for k, v in count do append(&lowest, entry{k, v})

	slice.sort_by(lowest[:], proc(a, b: entry) -> bool { return a.val < b.val})

	res := 1
	for i in 0..<3 do res *= lowest[i].key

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
