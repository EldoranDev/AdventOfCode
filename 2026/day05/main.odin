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
	number: string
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

apply_button :: proc(current: strings.Builder, btn: Button) -> strings.Builder {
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
	case ButtonDivide:
		cur, ok := strconv.parse_int(strings.to_string(current))
		assert(ok, "Invalid Divider Button")

		strings.builder_reset(&copy)
		strings.write_int(&copy, cur / b.number)
	case ButtonReplace:
		strings.builder_replace_all(&copy, b.from, b.to)
	case ButtonOct:
		cur, ok := strconv.parse_int(strings.to_string(current))
		assert(ok, "invalid Value in current")

		strings.builder_reset(&copy)
		strings.write_string(&copy, fmt.aprintf("%o", cur))
	case ButtonBkscp:
		strings.builder_reset(&copy)
		strings.write_string(&copy, strings.to_string(current)[0:len(current.buf)-1])

		if len(copy.buf) == 0 {
			strings.write_byte(&copy, '0')
		}
	}

	return copy
}

calc_numbers :: proc(buttons: []Button, cache: ^map[string]bool, current: strings.Builder, depth: int) {
	hk := fmt.aprintf("%s-%d", strings.to_string(current), depth)

	if val, has := cache[hk]; has {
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

calc_all_numbers :: proc(buttons: []Button, cache: ^map[string]bool, current: strings.Builder) {
	if len(current.buf) > 4 {
		return
	}

	if val, has := cache[strings.to_string(current)]; has {
		return
	}

	cache[strings.to_string(current)] = true

	for btn in buttons {
		calc_all_numbers(buttons, cache, apply_button(current, btn))
	}
}

get_buttons :: proc(line: string) -> []Button {
	btns := make([dynamic]Button)

	for inp in strings.split(line, " ") {
		append(&btns, parse_button(inp))
	}

	return btns[:]
}

parse_button :: proc(inp: string) -> Button {
	r, _ := regex.create("\\[(\\d)\\].?|\\[\\*(\\d)\\].?|\\[\\/(\\d)\\].?|\\[(\\d)->(\\d)\\].?|\\[(oct)\\].?|\\[(bksp)\\].?")

	match, _ := regex.match(r, inp)
	defer regex.destroy_capture(match)

	switch true {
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
			return ButtonNumber{match.groups[1]}
	}

	assert(false)
	return nil
}

part1 :: proc(input: []string) -> string {
	curr := strings.builder_make()

	cache := make(map[string]bool)
	buttons := get_buttons(input[0])

	strings.write_string(&curr, "0")

	calc_numbers(buttons[:], &cache, curr, 0)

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
	curr := strings.builder_make()

	cache := make(map[string]bool)
	buttons := get_buttons(input[0])

	strings.write_string(&curr, "0")

	calc_all_numbers(buttons[:], &cache, curr)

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

main :: proc() {
	result := aoc.run_day(
		2026,
		5,
		part1,
		part2,
	)

	fmt.println(result)
}
