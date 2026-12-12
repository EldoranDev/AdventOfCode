package main

import aoc "aoc:app"
import "aoc:io"
import am "aoc:math"
import pq "core:container/priority_queue"
import "core:fmt"
import "core:slice"

Node :: struct {}

Grid :: struct {
	nodes:    map[am.Point2]Node,
	starts:   []am.Point2,
	shelters: []am.Point2,
}

Robot :: struct {
	start:   am.Point2,
	shelter: am.Point2,
}

PathNode :: struct($T: typeid) {
	pos: T,
	g:   int,
	f:   int,
}

PathNode_P1 :: PathNode(am.Point2)
PathNode_P2 :: PathNode([]am.Point2)

InstructionNode :: struct {
	state: []am.Point2,
	g:     int,
	f:     int,
}

Directions :: [4]am.Point2{{0, -1}, {1, 0}, {0, 1}, {-1, 0}}

// Inpt Parsing
get_regions :: proc(input: []string, allocator := context.allocator) -> []Grid {
	regions := io.get_input_groups(input, allocator = allocator)
	defer io.delete_input_groups(regions)

	grids := make([dynamic]Grid, len(regions))

	for region, i in regions {
		nodes := make(map[am.Point2]Node)
		starts := make([dynamic]am.Point2)
		shelters := make([dynamic]am.Point2)

		for y in 0 ..< len(region) {
			for x in 0 ..< len(region[y]) {
				switch region[y][x] {
				case '@':
					append(&starts, {x, y})
					nodes[{x, y}] = Node{}
				case '.':
					nodes[{x, y}] = Node{}
				case 'S':
					append(&shelters, {x, y})
					nodes[{x, y}] = Node{}
				}
			}
		}

		grids[i] = Grid{nodes, starts[:], shelters[:]}
	}

	return grids[:]
}

compare :: proc(a, b: PathNode($T)) -> bool {
	return a.f < b.f
}

key_of :: proc(v: []am.Point2) -> string {
	return string(slice.to_bytes(v))
}

h :: proc(from: []am.Point2, to: []am.Point2) -> int {
	worst := 0

	for i in 0 ..< len(from) {
		dist := am.manhattan_distance(from[i], to[i])
		if dist > worst {
			worst = dist
		}
	}

	return worst
}

find_path_simple :: proc(grid: Grid, from, to: am.Point2) -> (int, bool) {
	pathNodes := make(map[am.Point2]PathNode_P1)
	closed := make(map[am.Point2]struct {})
	open: pq.Priority_Queue(PathNode_P1)

	pq.init(pq = &open, less = compare, swap = pq.default_swap_proc(PathNode_P1))

	defer {
		delete(pathNodes)
		delete(closed)
		pq.destroy(&open)
	}

	pathNodes[from] = PathNode_P1{from, 0, 0}
	pq.push(&open, PathNode_P1{from, 0, 0})
	closed[from] = {}

	for pq.len(open) > 0 {
		curr := pq.pop(&open)

		if curr.pos == to {
			return curr.g, true
		}

		closed[curr.pos] = {}

		// Expand current node
		for dir in Directions {
			p := curr.pos + dir
			_, ok := grid.nodes[curr.pos + dir]
			if !ok do continue // Outside of the grid or not accessible
			if _, ok := closed[p]; ok do continue // already closed skip it

			g := curr.g + 1

			n, nok := pathNodes[p]
			if nok && n.g <= g {
				// No need to continue work here, point can already be reached quicker
				continue
			}

			if !nok {
				n = PathNode_P1 {
					pos = p,
				}
			}

			n.g = g
			n.f = n.g + am.square_distance(p, to)

			pathNodes[p] = n

			// technically no need to push here if we did update but we'd have to re-sort instead
			// could be a future optimization and elimation of bugs
			pq.push(&open, n)
		}

	}

	// Could not find path -> from,to not in the same area of the region
	return 0, false
}

find_path_multi :: proc(grid: Grid, robots: []Robot) -> int {
	pathNodes := make(map[string]PathNode_P2)
	closedList := make(map[string]struct {})
	open: pq.Priority_Queue(PathNode_P2)

	pq.init(pq = &open, less = compare, swap = pq.default_swap_proc(PathNode_P2))

	target := make([dynamic]am.Point2, len(robots))
	start := make([dynamic]am.Point2, len(robots))

	for robot, i in robots {
		target[i] = robot.shelter
		start[i] = robot.start
	}

	defer {
		delete(pathNodes)
		delete(closedList)
		pq.destroy(&open)

	}
	pq.push(&open, PathNode_P2{start[:], 0, 0})
	closedList[key_of(start[:])] = {}

	for pq.len(open) > 0 {
		curr := pq.pop(&open)

		if slice.equal(curr.pos, target[:]) {
			return curr.g
		}

		closedList[key_of(curr.pos)] = {}

		for dir in Directions {
			state := get_new_state(grid, curr.pos, dir)
			if _, closed := closedList[key_of(state)]; closed do continue

			g := curr.g + 1

			n, nok := pathNodes[key_of(state)]
			if nok && n.g <= g {
				// No need to continue work here, point can already be reached quicker
				continue
			}

			if !nok {
				n = PathNode_P2 {
					pos = state,
				}
			}

			n.g = g
			n.f = n.g + h(state, target[:])

			pathNodes[key_of(state)] = n

			// technically no need to push here if we did update but we'd have to re-sort instead
			// could be a future optimization and elimation of bugs
			pq.push(&open, n)
		}
	}

	// its AOC so there should be a path
	// if there is not we need to panic
	assert(false, "Couldn't find a solution, that shouldn't happen during AoC")
	// unreachable() will give an error here so assert/return is used
	return 0
}

get_robots :: proc(grid: Grid) -> []Robot {
	robots := make([dynamic]Robot)
	for start in grid.starts {
		hasPath := false
		for shelter in grid.shelters {
			_, found := find_path_simple(grid, start, shelter)

			// Start & Shelter are not in the same area of the region
			if !found {
				continue
			}

			append(&robots, Robot{start = start, shelter = shelter})
			break
		}
	}

	return robots[:]
}

get_steps :: proc(grid: Grid) -> int {
	steps := 0

	for start in grid.starts {
		hasPath := false
		for shelter in grid.shelters {
			s, found := find_path_simple(grid, start, shelter)

			// Start & Shelter are not in the same area of the region
			if !found {
				continue
			}

			hasPath = true
			steps += s
			break
		}
		assert(hasPath, "Could not find path for robot")
	}

	return steps
}

get_new_state :: proc(grid: Grid, curr: []am.Point2, dir: am.Point2) -> []am.Point2 {
	state := make([]am.Point2, len(curr))
	for p, i in curr {
		_, ok := grid.nodes[p + dir]

		if ok {
			state[i] = p + dir
		} else {
			state[i] = {p.x, p.y}
		}
	}

	return state[:]
}

part1 :: proc(input: []string) -> string {
	regions := get_regions(input, context.allocator)

	res := 1
	for region in regions {
		steps := get_steps(region)
		res *= steps
	}

	return fmt.tprintf("%d", res)
}

part2 :: proc(input: []string) -> string {
	regions := get_regions(input, context.allocator)

	res := 1

	for region in regions {
		robots := get_robots(region)
		res *= find_path_multi(region, robots)

		fmt.println("Found result", res)
	}

	return fmt.tprintf("%d", res)
}

main :: proc() {
	result := aoc.run_day(2026, 10, part1, part2)

	fmt.println(result)
}
