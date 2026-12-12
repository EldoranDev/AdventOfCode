package main

import aoc "aoc:app"
import "core:fmt"
import "core:strconv"
import "core:text/regex"

Operation :: enum {
	None,
	Add,
	Subtract,
}

Condition :: enum {
	None,
	GreaterThan,
	LessThan,
}

Instr :: struct {
	op:        Operation,
	x:         int,
	condition: Condition,
	y:         int,
}


get_instructions :: proc(input: []string) -> []Instr {
	instr := make([]Instr, len(input))

	re, _ := regex.create("acc = (-?\\d+|acc) ([+-]) (-?\\d+|acc)(?: if acc ([><]) (-?\\d+|acc))?")

	for line, i in input {
		op := Instr{}

		match, ok := regex.match(re, line)
		assert(ok)

		// Parse Instruction
		if match.groups[2] == "+" {
			x, ok := strconv.parse_int(match.groups[3])
			assert(ok)
			op.op = .Add
			op.x = x
		} else {
			x, ok := strconv.parse_int(match.groups[1])
			assert(ok)
			op.op = .Subtract
			op.x = x
		}

		// Parse Conditon
		if len(match.groups) > 4 {
			y, ok := strconv.parse_int(match.groups[5])
			assert(ok)
			op.y = y

			if match.groups[4] == ">" {
				op.condition = .GreaterThan
			} else {
				op.condition = .LessThan
			}
		}

		instr[i] = op
	}

	return instr
}

apply :: proc(i: Instr, acc: int) -> int {
	#partial switch i.condition {
	case .GreaterThan:
		if acc <= i.y do return acc
	case .LessThan:
		if acc >= i.y do return acc
	}

	switch i.op {
	case .Add:
		return acc + i.x
	case .Subtract:
		return i.x - acc
	case .None:
		assert(false, "Invalid instruction made it to execution")
	}

	unreachable()
}

part1 :: proc(input: []string) -> string {
	instr := get_instructions(input)

	acc := 2026
	for op in instr {
		acc = apply(op, acc)
	}

	return fmt.tprintf("%d", acc)
}

part2 :: proc(input: []string) -> string {
	return "not implemented"
}

main :: proc() {
	result := aoc.run_day(2026, 11, part1, part2)

	fmt.println(result)
}
