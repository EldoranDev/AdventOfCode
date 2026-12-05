package main

import "core:text/regex"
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
	number: int
}

ButtonMult :: struct {
	number: int
}

ButtonDivide :: struct {
	number: int
}

ButtonReplace :: struct {
	from: string,
	to: string,
}

ButtonOct :: struct {}

ButtonBkscp :: struct {}

apply_button :: proc(current: int, btn: Button) -> int {
	switch b in btn {
	case ButtonNumber:
		if current == 0 do return b.number

		num, ok := strconv.parse_int(fmt.aprintf("%d%d", current, b.number, allocator = context.temp_allocator))
		assert(ok, "Invalid Number")

		return num
	case ButtonMult:
		return current*b.number
	case ButtonDivide:
		return current/b.number
	case ButtonReplace:
		str := fmt.aprintf("%d", current, allocator = context.temp_allocator)
		out, _ := strings.replace_all(str, b.from, b.to)

		num, ok := strconv.parse_int(out)
		assert(ok, "Invalid number")

		return num
	case ButtonOct:
		num, ok := strconv.parse_int(fmt.aprintf("%o", current, allocator = context.temp_allocator))
		assert(ok, "Invalid Number")

		return num
	case ButtonBkscp:
		str := fmt.aprintf("%d", current, allocator = context.temp_allocator)

		if len(str) == 1 {
			return 0
		}

		num, ok := strconv.parse_int(str[0:len(str)-1])

		return num
	}

	assert(false, "unknown button type")
	return -1
}


calc_numbers :: proc(buttons: []Button, cache: ^map[string]bool, current: int, depth: int) {
	hk := fmt.aprintf("%d-%d", current, depth)

	if hk in cache {
		return
	}

	cache[hk] = true

	if depth == 3 {
		return
	}

	for btn in buttons {
		calc_numbers(buttons, cache, apply_button(current, btn), depth + 1)
	}
}

calc_all_numbers :: proc(buttons: []Button, cache: ^map[int]bool, current: int) {
	if current > 9999 {
		return
	}

	if current in cache {
		return
	}

	cache[current] = true

	for btn in buttons {
		calc_all_numbers(buttons, cache, apply_button(current, btn))
	}
}

get_buttons :: proc(line: string) -> []Button {
	btns := make([dynamic]Button)
	r, _ := regex.create("\\[(\\d)\\].?|\\[\\*(\\d)\\].?|\\[\\/(\\d)\\].?|\\[(\\d)->(\\d)\\].?|\\[(oct)\\].?|\\[(bksp)\\].?")

	for inp in strings.split(line, " ") {
		append(&btns, parse_button(r, inp))
	}

	return btns[:]
}

parse_button :: proc(r: regex.Regular_Expression, inp: string) -> Button {
	match, _ := regex.match(r, inp)
	defer regex.destroy_capture(match)

	switch {
		case strings.contains(match.groups[0], "*"):
			num, ok := strconv.parse_int(match.groups[1])
			assert(ok, "Invalid button")

			return ButtonMult{num}
		case strings.contains(match.groups[0], "/"):
			num, ok := strconv.parse_int(match.groups[1])
			assert(ok, "Invalid button")

			return ButtonDivide{num}
		case strings.contains(match.groups[0], "->"):
			return ButtonReplace{match.groups[1], match.groups[2]}
		case match.groups[1] == "bksp":
			return ButtonBkscp{}
		case match.groups[1] == "oct":
			return ButtonOct{}
		case:
			num, ok := strconv.parse_int(match.groups[1])
			assert(ok, "Invalid button")

			return ButtonNumber{num}
	}

	assert(false)
	return nil
}

part1 :: proc(input: []string) -> string {
	cache := make(map[string]bool)
	buttons := get_buttons(input[0])

	calc_numbers(buttons[:], &cache, 0, 0)

	res := 0
	numbers := make(map[int]bool)

	for key, _ in cache {
		split := strings.split(key, "-")
		num, ok := strconv.parse_int(split[0])
		assert(ok, "Invlaid Number")

		if _, ok := numbers[num]; ok {
			continue
		}

		numbers[num] = true

		res += num
	}

	return fmt.aprintf("%d", res)
}

part2 :: proc(input: []string) -> string {
	cache := make(map[int]bool)
	buttons := get_buttons(input[0])

	calc_all_numbers(buttons[:], &cache, 0)

	res := 0
	for key, _ in cache {
		res += key
	}

	return fmt.aprintf("%d", res)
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
