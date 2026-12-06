package main

import "core:slice"
import "core:strconv"
import "core:strings"
import "core:fmt"
import aoc "aoc:app"

Led :: struct {
	id: string,
	connections: [dynamic]string
}

add_connection :: proc(grid: ^map[string]^Led, from, to: string) {
	if !(from in grid) {
		led := new(Led)
		led.id = from
		led.connections = make([dynamic]string)

		grid[from] = led
	}

	if !(to in grid) {
		led := new(Led)
		led.id = to
		led.connections = make([dynamic]string)

		grid[to] = led
	}

	append(&grid[from].connections, to)
	append(&grid[to].connections, from)
}

part1 :: proc(input: []string) -> string {
    grid := make(map[string]^Led)
    defer delete(grid)

    for line in input {
    	parts := strings.split(line, "-", allocator = context.temp_allocator)

       targets := strings.split(parts[1], ",", allocator = context.temp_allocator)
       for t in targets {
        add_connection(&grid, parts[0], t)
       }
    }

    // Can't come up with a "real" solution here for now
    // So I'll try to solve this visually same as other projects in the past
    fmt.println("graph {")
    for id, led in grid {
    	fmt.printfln("\t%s -- {{%s}};", led.id, strings.join(led.connections[:], " "))
    }
    fmt.println("}")

    return ""
}

part2 :: proc(input: []string) -> string {
    return "not implemented"
}

main :: proc() {
	result := aoc.run_day(
		2026,
		6,
		part1,
		part2,
	)

	fmt.println(result)
}
