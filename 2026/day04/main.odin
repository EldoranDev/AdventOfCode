package main

import "core:slice"
import "core:strings"
import "core:fmt"
import aoc "aoc:app"

start_pattern :: proc(len: int) -> []u8 {
	p := make([dynamic]u8, len)

	for i in 0..<len do p[i] = '?'

	return p[:]
}

get_pattern :: proc(code: []u8) -> []u8 {
	for l in 1..<len(code) {
		works := true

		pattern := start_pattern(l)

		for i in 0..<len(code) {
			if code[i] == '?' do continue

			if pattern[i%l] == '?' {
				pattern[i%l] = code[i]
			} else if pattern[i%l] != code[i] {
				works = false
				break
			}
		}

		delete(pattern)
		if works {
			return code[0:l]
		}
	}

	return code
}

part1 :: proc(input: []string) -> string {
    ic := 0

    for code in input {
    	pattern := get_pattern(transmute([]u8)code)
    	ic += len(pattern)
    }

    return fmt.aprintf("%d", ic)
}

part2 :: proc(input: []string) -> string {
	b := strings.builder_make()
	for line in input {
		strings.write_string(&b, line)
	}

	pattern := get_pattern(transmute([]u8)strings.to_string(b))

    return fmt.aprintf("%d", len(pattern))
}

main :: proc() {
	result := aoc.run_day(
		2026,
		4,
		part1,
		part2,
	)

	fmt.println(result)
}
