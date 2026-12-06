package app

import "core:fmt"
import "core:os"
import "core:strconv"
import "core:strings"
import "core:time"

import "aoc:io"

run_day :: proc(
	year: int,
	day: int,
	part1: proc(_: []string) -> string,
	part2: proc(_: []string) -> string,
) -> string {
	defer free_all(context.temp_allocator)

	part := len(os.args) > 1 ? (strconv.parse_int(os.args[1]) or_else 1) : 1
	test := len(os.args) > 2 && os.args[2] == "--test"

	read_start := time.tick_now()
	input, buffer, ok := io.read_input(year, day, test)
	read_time := time.tick_since(read_start)

	if !ok {
		fmt.eprintln("could not read input")
		os.exit(1)
	}

	defer {
		delete(input)
		delete(buffer)
	}

	solve_start := time.tick_now()
	result := part == 1 ? part1(input) : part2(input)
	solve_time := time.tick_since(solve_start)

	// Timings go to stderr so stdout only contains the answer.
	fmt.eprintfln("input: %v | part %d: %v", read_time, part, solve_time)

	return strings.clone(result)
}
