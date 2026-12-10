package main

import "core:slice"
import aoc "aoc:app"
import "aoc:io"
import am "aoc:math"
import "core:fmt"
import pq "core:container/priority_queue"

Node :: struct {}

Grid :: struct {
	nodes: map[am.Point2]Node,
	starts: []am.Point2,
	shelters: []am.Point2,
}

PathNode :: struct {
	parent: ^PathNode,
	pos: am.Point2,
	g: int,
	f: int,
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

		for y in 0..<len(region) {
			for x in 0..<len(region[y]) {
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

		grids[i] = Grid { nodes, starts[:], shelters[:] }
	}

	return grids[:]
}

compare :: proc(a, b: PathNode) -> bool {
	return a.f < b.f
}

solve :: proc(grid: Grid, from, to: am.Point2) -> (int, bool) {
	pathNodes := make(map[am.Point2]PathNode)
	closed := make(map[am.Point2]struct{})
	open : pq.Priority_Queue(PathNode)


	pq.init(
		pq = &open,
		less = compare,
		swap = pq.default_swap_proc(PathNode)
	)

	defer {
		delete(pathNodes)
		delete(closed)
		pq.destroy(&open)
	}

	pathNodes[from] = PathNode{ nil, from, 0, 0}
	pq.push(&open, PathNode{ nil, from, 0, 0})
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
				n = PathNode{
					pos = p
				}
			}

			n.parent = &pathNodes[curr.pos]
			n.g = g

			n.f = n.g + am.square_distance(p, to)

			pq.push(&open, n)
		}

	}

	// Could not find path -> from,to not in the same area of the region
	return 0, false
}

get_steps :: proc(grid: Grid) -> int {
	steps := 0

	for start in grid.starts {
		hasPath := false
		for shelter in grid.shelters {
			s, found := solve(grid, start, shelter)

			// Start & Shelter are not in the same area of the region
			if !found  {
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

part1 :: proc(input: []string) -> string {
	regions := get_regions(input, context.allocator)

	res := 1

	for region in regions {
		steps := get_steps(region)
		fmt.println(steps)
		res *= steps
	}


	return fmt.tprintf("%d", res)
}

part2 :: proc(input: []string) -> string {
	return "not implemented"
}

main :: proc() {
	result := aoc.run_day(2026, 10, part1, part2)

	fmt.println(result)
}
