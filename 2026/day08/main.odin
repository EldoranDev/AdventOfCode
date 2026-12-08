package main

import aoc "aoc:app"
import "core:fmt"
import "core:strconv"
import "core:strings"

Parameters :: struct {
	seed:   string,
	start:  int,
	length: int,
}

get_parameters :: proc(input: []string) -> (params: Parameters) {
	params.seed = strings.split(input[0], ": ")[1]
	ok: bool

	params.start, ok = strconv.parse_int(strings.split(input[1], ": ")[1])
	assert(ok)

	params.length, ok = strconv.parse_int(strings.split(input[2], ": ")[1])
	assert(ok)

	return
}

get_password :: proc(params: Parameters) -> string {
	builder := strings.builder_make()
	strings.write_string(&builder, params.seed)

	for i := 0; strings.builder_len(builder) < params.start + params.length; i += 1{
		cur := strings.to_string(builder)[i:i+(i+1)]
		strings.write_string(&builder, strings.reverse(cur))
	}

	return strings.to_string(builder)[params.start-1:params.start- 1 + params.length]
}

part1 :: proc(input: []string) -> string {
	p := get_parameters(input)

	return get_password(p)
}

part2 :: proc(input: []string) -> string {
	p := get_parameters(input)

	p.start += 100_000_000_000_000

	return get_password(p)
}

main :: proc() {
	result := aoc.run_day(2026, 8, part1, part2)

	fmt.println(result)
}
