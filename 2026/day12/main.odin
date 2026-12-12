package main

import aoc "aoc:app"
import "aoc:io"
import am "aoc:math"
import "base:runtime"
import pq "core:container/priority_queue"
import "core:fmt"
import "core:text/regex"
import "vendor:sdl3/ttf"

Plan :: map[rune]Room

Flat_Grid :: struct($T: typeid) {
	data:   []T,
	width:  int,
	height: int,
}

Room :: struct {
	name:      rune,
	recursive: Flat_Grid(rune),
	mundane:   Flat_Grid(rune),
	height:    int,
	width:     int,
}

Node :: struct {
	g:     int,
	f:     int,

	// required to keep track of the position in the priority queues
	// underlying slice and being able to fix its ordering
	index: int,
	key:   Node_Key,
}

Node_Key :: struct {
	pos:       am.Point2,
	direction: Direction,
}

Cache_Key :: struct {
	room:  rune,
	level: int,
	entry: Direction,
	exit:  Direction,
}

Cache_Value :: struct {
	length: int,
	valid:  bool,
}

Cache :: map[Cache_Key]Cache_Value

Direction :: enum {
	None,
	Up,
	Right,
	Down,
	Left,
}

make_flat_grid :: proc(
	$T: typeid,
	width: int,
	height: int,
	allocator := context.allocator,
) -> Flat_Grid(T) {
	return Flat_Grid(T) {
		data = make([]T, width * height, allocator),
		width = width,
		height = height,
	}
}

delete_flat_grid :: proc(grid: Flat_Grid($T)) {
	delete(grid.data)
}

idx :: #force_inline proc(grid: Flat_Grid($T), p: am.Point2, loc := #caller_location) -> int {
	return p.y * grid.width + p.x
}

get :: #force_inline proc(grid: Flat_Grid($T), p: am.Point2, loc := #caller_location) -> ^T {
	i := idx(grid, p)
	runtime.bounds_check_error_loc(loc, i, len(grid.data))
	return &grid.data[i]
}

get_safe :: #force_inline proc(
	grid: Flat_Grid($T),
	p: am.Point2,
	loc := #caller_location,
) -> (
	^T,
	bool,
) {
	i := idx(grid, p)
	if i < 0 || i >= len(grid.data) do return nil, false

	runtime.bounds_check_error_loc(loc, i, len(grid.data))
	return &grid.data[i], true
}

set :: #force_inline proc(grid: ^Flat_Grid($T), p: am.Point2, val: T, loc := #caller_location) {
	i := idx(grid^, p)
	runtime.bounds_check_error_loc(loc, i, len(grid.data))
	grid.data[i] = val
}

node_less :: proc(a, b: ^Node) -> bool {
	return a.f < b.f
}

node_swap :: proc(q: []^Node, i, j: int) {
	q[i], q[j] = q[j], q[i]
	q[i].index = i
	q[j].index = j
}

push_node :: proc(q: ^pq.Priority_Queue(^Node), n: ^Node) {
	n.index = pq.len(q^)
	pq.push(q, n)
}

get_next :: #force_inline proc(room: Room, pos: am.Point2, level: int) -> (rune, bool) {
	if pos.x < 0 || pos.y < 0 || pos.x >= room.width || pos.y >= room.height do return ' ', false
	if level == 0 {
		r := get(room.mundane, pos)

		if r^ == '.' do return '.', true
		return ' ', false
	}

	return get(room.recursive, pos)^, true
}

get_start :: proc(room: Room, dir: Direction) -> am.Point2 {
	switch dir {
	case .Up:
		return {room.width / 2, room.height - 1}
	case .Right:
		return {0, room.height / 2}
	case .Left:
		return {room.width - 1, room.height / 2}
	case .Down:
		return {room.width / 2, 0}
	case .None:
		assert(false, "This should never happen")
	}

	unreachable()
}

get_end :: proc(room: Room, dir: Direction) -> am.Point2 {
	switch dir {
	case .Up:
		return {room.width / 2, 0}
	case .Right:
		return {room.width - 1, room.height / 2}
	case .Left:
		return {0, room.height / 2}
	case .Down:
		return {room.width / 2, room.height - 1}
	case .None:
		assert(false, "This should never happen")
	}

	unreachable()
}

dir_to_vec :: #force_inline proc(dir: Direction) -> am.Point2 {
	switch dir {
	case .Up:
		return {0, -1}
	case .Right:
		return {1, 0}
	case .Down:
		return {0, 1}
	case .Left:
		return {-1, 0}
	case .None:
		assert(false, "Should not try to convert a non direction to a vec")
	}

	unreachable()
}

get_sub_cost :: proc(
	rooms: Plan,
	cache: ^Cache,
	room: Room,
	cell: am.Point2,
	entry, exit: Direction,
	level: int,
) -> (
	int,
	bool,
) {
	sub := rooms[get(room.recursive, cell)^]

	if level == 1 {
		return get_cost_mondane(rooms, cache, entry, exit, sub)
	}

	return get_cost_recursive(rooms, cache, entry, exit, sub, level - 1)
}

get_cost_mondane :: proc(
	rooms: Plan,
	cache: ^Cache,
	entry, exit: Direction,
	room: Room,
) -> (
	int,
	bool,
) {
	key := Cache_Key{room.name, 0, entry, exit}
	if val, ok := cache[key]; ok {
		return val.length, val.valid
	}

	world := make_flat_grid(Node, room.width, room.height)
	closed := make(map[am.Point2]struct {})
	open: pq.Priority_Queue(^Node)

	defer {
		delete_flat_grid(world)
		delete(closed)
		pq.destroy(&open)
	}

	pq.init(pq = &open, less = node_less, swap = node_swap)

	for y in 0 ..< room.height {
		for x in 0 ..< room.width {
			if get(room.mundane, {x, y})^ != '.' do continue

			pos := am.Point2{x, y}
			nk := Node_Key {
				pos       = pos,
				direction = .None,
			}

			set(&world, pos, (Node{g = max(int), index = -1, key = nk}))
		}
	}

	start := get_start(room, entry)
	goal := get_end(room, exit)

	start_node := get(world, start)
	start_node.g = 0

	push_node(&open, get(world, start))

	for pq.len(open) > 0 {
		curr := pq.pop(&open)

		if curr.key.pos == goal {
			cache[key] = Cache_Value {
				length = curr.g,
				valid  = true,
			}

			return cache[key].length, true
		}

		closed[curr.key.pos] = {}

		for dir in Direction {
			if dir == .None do continue

			np := curr.key.pos + dir_to_vec(dir)
			nn, ok := get_safe(world, np)

			if !ok do continue
			if nn.g < curr.g + 1 do continue

			nn.g = curr.g + 1
			nn.f = nn.g + am.manhattan_distance(nn.key.pos, goal)

			if nn.index == -1 {
				push_node(&open, nn)
			} else {
				pq.fix(&open, nn.index)
			}
		}
	}

	cache[key] = Cache_Value{0, false}
	return 0, false
}

get_cost_recursive :: proc(
	rooms: Plan,
	cache: ^Cache,
	entry, exit: Direction,
	room: Room,
	level: int,
) -> (
	int,
	bool,
) {
	key := Cache_Key{room.name, level, entry, exit}

	// Distanc already computed in a different arm of the tree
	if val, ok := cache[key]; ok {
		return val.length, val.valid
	}

	world := make(map[Node_Key]Node)
	closed := make(map[Node_Key]struct {})
	open: pq.Priority_Queue(^Node)

	// all of the maps/caches generated inside of the procedure are not required
	// to be kept around and can be destroyed to not leak them
	defer {
		delete(world)
		delete(closed)
		pq.destroy(&open)
	}

	pq.init(pq = &open, less = node_less, swap = node_swap)

	// pre-fill the nodes for the world
	// so that we can pass around references etc
	for y in 0 ..< room.height {
		for x in 0 ..< room.width {
			pos := am.Point2{x, y}
			for dir in Direction {
				nk := Node_Key {
					pos       = pos,
					direction = dir,
				}

				world[nk] = Node {
					g     = max(int),
					index = -1,
					key   = nk,
				}
			}
		}
	}

	sk := Node_Key {
		direction = entry,
		pos       = get_start(room, entry),
	}

	ek := Node_Key {
		direction = .Up,
		pos       = {-1, -1},
	}

	world[ek] = Node {
		g     = max(int),
		index = -1,
		key   = ek,
	}

	goal := get_end(room, exit)
	start := &world[sk]

	start.g = 0
	start.f = 0

	push_node(&open, start)

	for pq.len(open) > 0 {
		curr := pq.pop(&open)
		curr.index = -1

		if curr.key == ek {
			cache[key] = Cache_Value{curr.g, true}
			return curr.g, true
		}

		closed[curr.key] = {}

		if curr.key.pos == goal {
			cost, valid := get_sub_cost(
				rooms,
				cache,
				room,
				curr.key.pos,
				curr.key.direction,
				exit,
				level,
			)
			if valid {
				t := &world[ek]
				tg := curr.g + cost

				if tg < t.g {
					t.g = tg
					t.f = tg

					if t.index == -1 {
						push_node(&open, t)
					} else {
						pq.fix(&open, t.index)
					}
				}
			}
		}

		for dir in Direction {
			if dir == .None do continue
			p := curr.key.pos + dir_to_vec(dir)

			nk := Node_Key {
				pos       = p,
				direction = dir,
			}

			if nk in closed do continue

			next, found := get_next(room, p, level)
			// There is no next node at the point we're looking at
			// can only happen and level 0, but still checking everywhere do not make the logic
			// to complex
			if !found do continue

			cost, valid := get_sub_cost(
				rooms,
				cache,
				room,
				curr.key.pos,
				curr.key.direction,
				dir,
				level,
			)

			// Tried to go from a side to another side of the sub room
			// without their being a path
			if !valid do continue

			// The cost it takes to traverse the current node to the other one
			// +1 to step over into the other node
			g := curr.g + cost + 1

			n := &world[nk]

			// Node can already be reached over a quicker way
			if n.g <= g do continue

			// Update nodes values
			n.g = g
			n.f = g + am.manhattan_distance(p, goal)

			// Either sort or insert the current node
			if n.index == -1 {
				push_node(&open, n)
			} else {
				pq.fix(&open, n.index)
			}
		}
	}

	cache[key] = Cache_Value{0, false}
	return 0, false
}

get_rooms :: proc(input: []string) -> Plan {
	rooms := make(Plan)

	groups := io.get_input_groups(input)
	defer io.delete_input_groups(groups)

	room_re, err := regex.create("Room \"(.)\":")
	defer regex.destroy(room_re)
	assert(err == regex.Compiler_Error.None)

	for i := 0; i < len(groups); i += 4 {
		match, ok := regex.match(room_re, groups[i][0])
		assert(ok)
		room := rune(match.groups[1][0])

		recursive := make_flat_grid(rune, len(groups[i + 1][0]), len(groups[i + 1]))
		mundane := make_flat_grid(rune, len(groups[i + 2][0]), len(groups[i + 2]))

		for y in 0 ..< len(groups[i + 1]) {
			for x in 0 ..< len(groups[i + 1][y]) {
				set(&recursive, {x, y}, rune(groups[i + 1][y][x]))
				set(&mundane, {x, y}, rune(groups[i + 2][y][x]))
			}

			rooms[room] =
				(Room {
						name = room,
						recursive = recursive,
						mundane = mundane,
						width = len(groups[i + 1][0]),
						height = len(groups[i + 1]),
					})
		}
	}

	return rooms
}

part1 :: proc(input: []string) -> string {
	plan := get_rooms(input)
	cache := make(map[Cache_Key]Cache_Value)

	// Only one check required, as we start with room T and that only has 1 door
	// on each of the sides, so the recursive nature never causes more slots to be needed
	// to be searched.
	cost, found := get_cost_recursive(plan, &cache, .Right, .Right, plan['T'], 1 + 8)
	assert(found, "Did not find a path")

	return fmt.tprintf("%d", cost)
}

part2 :: proc(input: []string) -> string {
	return "not implemented"
}

main :: proc() {
	result := aoc.run_day(2026, 12, part1, part2)

	fmt.println(result)
}
