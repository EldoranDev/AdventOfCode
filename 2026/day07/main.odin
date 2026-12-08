package main

import aoc "aoc:app"
import am "aoc:math"
import "core:fmt"
import "core:math"
import "core:strconv"
import "core:text/regex"

Row :: struct {
	coefficient: map[string]f64,
	rhs:         am.Vec2,
}

Solver :: struct {
	rows: map[string]Row,
}

eliminate :: proc(row, pivot: ^Row, var: string) {
	factor, ok := row.coefficient[var]
	// Already eliminated or not relevant
	if !ok || abs(factor) < math.F32_EPSILON {
		return
	}

	for var, coef in pivot.coefficient {
		curCoef, ok := row.coefficient[var]
		if !ok {
			curCoef = 0
		}

		row.coefficient[var] = curCoef - factor * coef
	}

	row.rhs -= factor * pivot.rhs
}

parse_line :: proc(line: string) -> (row: Row) {
	// TODO: these get compiled on every run, change that
	between, _ := regex.create("([A-Z]+) is between ([A-Z]+) and ([A-Z]+)")
	at, _ := regex.create("([A-Z]+) is at (\\d+),(\\d+)")
	from, _ := regex.create("([A-Z]+) is ([+-]\\d+),([+-]\\d+) from ([A-Z]+)")

	row.coefficient = make(map[string]f64)

	if match, found := regex.match(between, line); found {
		row.coefficient[match.groups[1]] = 2
		row.coefficient[match.groups[2]] = -1
		row.coefficient[match.groups[3]] = -1
	} else if match, found := regex.match(at, line); found {
		x, xok := strconv.parse_int(match.groups[2])
		y, yok := strconv.parse_int(match.groups[3])
		assert(xok && yok)

		row.coefficient[match.groups[1]] = 1
		row.rhs = am.Vec2{f64(x), f64(y)}
	} else if match, found := regex.match(from, line); found {
		x, xok := strconv.parse_int(match.groups[2])
		y, yok := strconv.parse_int(match.groups[3])
		assert(xok && yok)

		row.coefficient[match.groups[1]] = 1
		row.coefficient[match.groups[4]] = -1
		row.rhs = am.Vec2{f64(x), f64(y)}
	} else {
		unreachable()
	}

	return
}

normalise :: proc(row: ^Row, pivot: string) {
	scale := row.coefficient[pivot]

	for key, value in row.coefficient {
		row.coefficient[key] = value / scale
	}

	row.rhs.x /= scale
	row.rhs.y /= scale
}

add_row :: proc(solver: ^Solver, row: ^Row) {
	for var, &pivotRow in solver.rows {
		eliminate(row, &pivotRow, var)
	}

	pivot, hasPivot := get_unknown(row)
	if !hasPivot {
		return
	}

	normalise(row, pivot)

	for _, &other in solver.rows {
		eliminate(&other, row, pivot)
	}

	solver.rows[pivot] = row^
}

get_unknown :: proc(row: ^Row) -> (string, bool) {
	for key, val in row.coefficient {
		if abs(val) > 0 {
			return key, true
		}
	}

	return "", false
}

part1 :: proc(input: []string) -> string {
	solver := Solver {
		rows = make(map[string]Row),
	}

	for line in input {
		row := parse_line(line)
		add_row(&solver, &row)
	}

	return fmt.tprint(solver.rows["SHOVEL"].rhs)
}

part2 :: proc(input: []string) -> string {
	solver := Solver {
		rows = make(map[string]Row),
	}

	for line in input {
		row := parse_line(line)
		add_row(&solver, &row)
	}

	return fmt.tprint(solver.rows["X"].rhs)
}

main :: proc() {
	result := aoc.run_day(2026, 7, part1, part2)

	fmt.println(result)
}
