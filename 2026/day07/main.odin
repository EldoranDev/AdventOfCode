package main

import "core:strconv"
import "core:text/regex"
import aoc "aoc:app"
import am "aoc:math"
import "core:fmt"

Instructions :: map[string]Instruction

Instruction :: union {
    InstructionAt,
    InstructionBetween,
    InstructionFrom,
}

InstructionAt :: struct {
    At: am.Point2
}

InstructionBetween :: struct {
    A: string,
    B: string,
}

InstructionFrom :: struct {
    From: string,
    Offset: am.Point2,
}

get_instructions :: proc(input: []string) -> Instructions {
    instr := make(map[string]Instruction)
    between, _ := regex.create("([A-Z]+) is between ([A-Z]+) and ([A-Z]+)")
    at, _ := regex.create("([A-Z]+) is at (\\d+),(\\d+)")
    from, _ := regex.create("([A-Z]+) is ([+-]\\d+),([+-]\\d+) from ([A-Z]+)")

    for line in input {
        if match, found := regex.match(between, line); found {
            instr[match.groups[1]] = InstructionBetween{
                A = match.groups[2],
                B = match.groups[3],
            }
        } else if match, found := regex.match(at, line); found {
            x, xok := strconv.parse_int(match.groups[2])
            y, yok := strconv.parse_int(match.groups[3])
            assert(xok && yok)

            instr[match.groups[1]] = InstructionAt {
                At = am.Point2{x, y},
            }
        } else if match, found := regex.match(from, line); found {
            x, xok := strconv.parse_int(match.groups[2])
            y, yok := strconv.parse_int(match.groups[3])
            assert(xok && yok)

            instr[match.groups[1]] = InstructionFrom {
                From = match.groups[4],
                Offset = am.Point2{x, y}
            }
        } else {
            assert(false, "line")
        }
    }

    return instr
}

get_coordinate :: proc(instructions: Instructions, location: string) -> am.Point2 {
    switch instr in instructions[location] {
    case InstructionAt:
        return instr.At
    case InstructionBetween:
        a := get_coordinate(instructions, instr.A)
        b := get_coordinate(instructions, instr.B)

        off := b - a

        return a + (off/2)
    case InstructionFrom:
        return get_coordinate(instructions, instr.From) + instr.Offset
    }

    fmt.println(location)
    assert(false, "Should not be reached")
    unreachable()
}

part1 :: proc(input: []string) -> string {
    instr := get_instructions(input)
    point := get_coordinate(instr, "SHOVEL")

    return fmt.tprint(point)
}

part2 :: proc(input: []string) -> string {
    instr := get_instructions(input)
    point := get_coordinate(instr, "NGSRPC")

    return fmt.tprint(point)
}

main :: proc() {
	result := aoc.run_day(2026, 7, part1, part2)

	fmt.println(result)
}
