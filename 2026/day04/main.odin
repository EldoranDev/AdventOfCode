package main

import "core:slice"
import "core:strings"
import "core:fmt"
import aoc "aoc:app"

matches :: proc(code, pattern: []u8) -> bool {
	p := len(pattern)

	for i in 0..<len(code) {
		if code[i] != pattern[i%p] && code[i] != '?' {
			return false
		}
	}

	return true
}

// This can't be the correct way
get_letters :: proc(code: []u8) -> []u8 {
	letters := [dynamic]u8{}
	m := map[u8]bool {}

	for l in code {
		if l == '?' do continue
		m[l] = true
	}

	for k, _ in m {
		append(&letters, k)
	}

	return letters[:]
}

check_pattern :: proc(code, pattern, letters: []u8) -> bool {
	if idx, found := slice.linear_search(pattern, '?'); found {
		for l in letters {
			np := slice.clone(pattern)
			np[idx] = l

			if check_pattern(code, np, letters) {
				return true
			}
		}
	}

	return matches(code, pattern)
}

get_pattern :: proc (code: []u8) -> []u8 {
	letters := get_letters(code)

	if len(letters) == 0 do return code[0:1]

	for i in 1..<len(code) {
		matches := check_pattern(code, code[0:i], letters)

		if matches {
			return code[0:i]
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
