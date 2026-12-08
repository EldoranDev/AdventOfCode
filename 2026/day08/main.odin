package main

import "core:math"
import aoc "aoc:app"
import am "aoc:math"
import "core:fmt"
import "core:strconv"
import "core:strings"

Parameters :: struct {
	seed:   string,
	start:  int,
	length: int,
}

P2_OFFSET :: 100_000_000_000_000

get_parameters :: proc(input: []string) -> (params: Parameters) {
	params.seed = strings.split(input[0], ": ")[1]
	ok: bool

	params.start, ok = strconv.parse_int(strings.split(input[1], ": ")[1])
	assert(ok)

	// Elfs are 1 based...
	params.start -= 1

	params.length, ok = strconv.parse_int(strings.split(input[2], ": ")[1])
	assert(ok)

	return
}

get_password :: proc(params: Parameters) -> string {
	builder := strings.builder_make()

	for n in params.start..<params.start+params.length {
		strings.write_rune(&builder, get_letter(params.seed, n))
	}

	return strings.to_string(builder)
}

get_letter :: proc(seed: string, idx: int) -> rune {
	// We're inside of the seed, so we can simply pick from there
	if idx < len(seed) {
		return rune(seed[idx])
	}

	n := idx - len(seed)

	t := int(math.floor(am.get_triangular_root(n)))
	a := am.get_triangular_number(t+1) - n - 1

	return get_letter(seed, t + a)
}

part1 :: proc(input: []string) -> string {
	p := get_parameters(input)
	return get_password(p)
}

part2 :: proc(input: []string) -> string {
	p := get_parameters(input)

	p.start += P2_OFFSET

	return get_password(p)
}

main :: proc() {
	result := aoc.run_day(2026, 8, part1, part2)

	fmt.println(result)
}
