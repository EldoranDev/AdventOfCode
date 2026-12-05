package main

import ba "core:container/bit_array"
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
	from: int,
	to: int,
}

ButtonOct :: struct {}

ButtonBkscp :: struct {}

apply_button :: proc(current: int, btn: Button) -> int {
	switch b in btn {
	case ButtonNumber:
		if current == 0 do return b.number

		return current * 10 + b.number
	case ButtonMult:
		return current*b.number
	case ButtonDivide:
		return current/b.number
	case ButtonReplace:

		if current == b.from {
			return b.to
		}

		curr := current
		mult := 1
		n := 0

		for curr > 0 {
			v := curr % 10
			curr = curr / 10

			if v == b.from {
				v = b.to
			}

			n += v*mult
			mult *= 10
		}

		return n
	case ButtonOct:
		if current == 0 do return 0

		curr := current
		mult := 1
		n := 0

		for curr > 0 {
			v := curr % 8
			curr /= 8

			n += v * mult
			mult *= 10
		}

		return n
	case ButtonBkscp:
		return current/10
	}

	unreachable()
}


calc_numbers :: proc(buttons: []Button, cache: ^map[string]struct{}, current: int, depth: int) {
	hk := fmt.aprintf("%d-%d", current, depth)

	if hk in cache {
		return
	}

	cache[hk] = {}

	if depth == 3 {
		return
	}

	for btn in buttons {
		calc_numbers(buttons, cache, apply_button(current, btn), depth + 1)
	}
}

calc_all_numbers :: proc(buttons: []Button, cache: ^ba.Bit_Array, current: int) {
	if current > 9999 {
		return
	}

	if ba.unsafe_get(cache, current) {
		return
	}

	ba.unsafe_set(cache, current)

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
			from, fok := strconv.parse_int(match.groups[1])
			to, tok := strconv.parse_int(match.groups[2])
			assert(fok && tok, "Invalid button")

			return ButtonReplace{from, to}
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
	cache := make(map[string]struct{})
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
	cache : ba.Bit_Array
	ba.init(&cache, 9999)

	buttons := get_buttons(input[0])

	calc_all_numbers(buttons[:], &cache, 0)

	itter := ba.make_iterator(&cache)

	res := 0
	for idx in ba.iterate_by_set(&itter) {
		res += idx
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
