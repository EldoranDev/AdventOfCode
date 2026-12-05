package main

import "core:strconv"
import "core:strings"
import "core:fmt"
import aoc "aoc:app"

Button :: union {
	ButtonNumber,
	ButtonMult,
	ButtonDivide,
	ButtonReplace,
	ButtonOct,
	ButtonBkscp,
}


ButtonNumber :: struct {
	number: string
}

ButtonMult :: struct {
	number: int
}

ButtonDivide :: struct {
	number: string
}

ButtonReplace :: struct {
	from: string,
	to: string,
}

ButtonOct :: struct {}

ButtonBkscp :: struct {}

calc_numbers :: proc(buttons: []Button, cache: ^map[string]bool, current: strings.Builder, depth: int) {
	fmt.println(current)
	hk := fmt.aprintf("%s-%d", strings.to_string(current), depth)

	if val, has := cache[hk]; has {
		return
	}

	cache[hk] = true

	if depth == 3 {
		return
	}

	for btn in buttons {
		copy := strings.builder_make()
		strings.write_string(&copy, strings.to_string(current))

		#partial switch b in btn {
		case ButtonNumber:
			if strings.to_string(copy) == "0" {
				strings.builder_replace(&copy, "0", b.number, 1)
			} else {
				strings.write_string(&copy, b.number)
			}
		case ButtonMult:
			cur, ok := strconv.parse_int(strings.to_string(current))
			assert(ok, "Invalid Multiplication button")

			strings.builder_reset(&copy)
			strings.write_int(&copy, cur * b.number)
		}

		calc_numbers(buttons, cache, copy, depth + 1)
	}

	return
}

part1 :: proc(input: []string) -> string {
	curr := strings.builder_make()

	cache := make(map[string]bool)
	buttons := [dynamic]Button{}

	append(&buttons, ButtonNumber{"9"}, ButtonMult{9})

	strings.write_string(&curr, "0")

	calc_numbers(buttons[:], &cache, curr, 0)



	res := 0

	for key, _ in cache {
		fmt.println(key);
	}

	return fmt.aprintf("%d", res)
}

part2 :: proc(input: []string) -> string {
    return "not implemented"
}

main :: proc() {
	result := aoc.run_day(
		2026,
		5,
		part1,
		part2,
	)

	fmt.println(result)
}
