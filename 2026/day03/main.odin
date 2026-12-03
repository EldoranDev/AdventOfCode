package main

import "core:container/queue"
import "core:fmt"
import aoc "aoc:app"
import m "aoc:math"

// This should get moved into the library
K_Comb_Iterator :: struct {
	items: []m.Point2,
	k: int,
	indices: []int,
	current: []m.Point2,
	done: bool,
}

make_k_comb_iterator :: proc(items: []m.Point2, k: int, allocator := context.allocator) -> K_Comb_Iterator {
	n := len(items)

	if k <= 0 || k > n {
		return K_Comb_Iterator{done = true}
	}

	indices := make([]int, k)
	for i in 0..<k {
		indices[i]= i
	}

	return K_Comb_Iterator {
		items = items,
		k = k,
		indices = indices,
		current = make([]m.Point2, k, allocator),
		done = false,
	}
}

destroy_k_comb_it :: proc(it: ^K_Comb_Iterator, allocator := context.allocator) {
	delete(it.indices, allocator)
	delete(it.current, allocator)
}

next_k_comb :: proc(it: ^K_Comb_Iterator) -> ([]m.Point2, bool) {
	if it.done {
		return nil, false
	}

	for idx, pos in it.indices {
		it.current[pos] = it.items[idx]
	}

	n := len(it.items)
	i := it.k - 1

	for i >= 0 && it.indices[i] == i + n - it.k {
		i -= 1
	}

	if i < 0 {
		it.done = true
	} else {
		it.indices[i] += 1
		for j in i+1..<it.k {
			it.indices[j] = it.indices[j-1] + 1
		}
	}

	return it.current, true
}

get_tree_map :: proc(input: []string) -> (map[m.Point2]bool, queue.Queue(m.Point2), int, int) {
	trees := make(map[m.Point2]bool)
	q : queue.Queue(m.Point2)
	queue.init(&q)

	sizeX := len(input[0])
	sizeY := len(input)

	for y in 0..<sizeY {
		for x in 0..<sizeX {
			if input[y][x] != '#' {
				continue
			}

			queue.enqueue(&q, m.Point2{x ,y})
			trees[m.Point2{x, y}] = false
		}
	}

	return trees, q, sizeX, sizeY
}

get_tree_slice :: proc(input: []string) -> []m.Point2 {
	trees := make([dynamic]m.Point2)

	sizeX := len(input[0])
	sizeY := len(input)

	for y in 0..<sizeY {
		for x in 0..<sizeX {
			if input[y][x] != '#' {
				continue
			}
			append(&trees, m.Point2{x, y})
		}
	}

	return trees[:]
}

is_square :: proc(points: []m.Point2) -> bool {
	if len(points) != 4 {
		return false
	}

	sides := [3]int{
		m.square_distance(points[0], points[1]),
		m.square_distance(points[0], points[2]),
		m.square_distance(points[0], points[3]),
	}

	equalSide1 := -1
	equalSide2 := -1
	unequalSide := -1

	if sides[0] == sides[1] {
		if sides[0] != sides[2] {
			equalSide1 = 0
			equalSide2 = 1
			unequalSide = 2
		}
	} else if sides[0] == sides[2] {
		if sides[0] != sides[1] {
			equalSide1 = 0
			equalSide2 = 2
			unequalSide = 1
		}
	}

	if equalSide1 == -1 {
		return false
	}

	opposing := 0
	switch (unequalSide) {
		case 0:
			opposing = m.square_distance(points[2], points[3])
		case 1:
			opposing = m.square_distance(points[1], points[3])
		case 2:
			opposing = m.square_distance(points[1], points[2])
	}

	if opposing != sides [unequalSide] {
		return false
	}

	diag := opposing
	adjacent := sides[equalSide1]

	for a in 0..<4 {
		digCount := 0
		adjCount := 0

		for b in 0..<4 {
			if a == b do continue
			dist := m.square_distance(points[a], points[b])

			if dist == diag {
				digCount += 1
			} else if dist == adjacent {
				adjCount += 1
			}
		}

		if digCount != 1 || adjCount != 2 {
			return false
		}
	}

	return  true
}

part1 :: proc(input: []string) -> string {
	trees, q, sizeX, sizeY := get_tree_map(input)

	count := 0

	// go through all trees
	for queue.len(q) > 0 {
		k := queue.dequeue(&q)

		// check for squares
		for d := 1; k.x + d < sizeX && k.y + d < sizeY; d += 1 {
			points := []m.Point2{
				m.Point2{k.x, k.y + d},
				m.Point2{k.x + d, k.y},
				m.Point2{k.x + d, k.y + d}
			}

			y, oky := trees[points[0]]
			x, okx := trees[points[1]]
			o, okm := trees[points[2]]

			// if there is no tree on the other 3 edges continue search
			if !okx || !oky || !okm do continue
			// if one of the trees is already done this square already exists
			if x || y || o do continue

			// detected unfound square
			count += 1
		}

		// All squares for this tree found, mark as done
		trees[k] = true
	}

    return fmt.aprintf("%d", count)
}

part2 :: proc(input: []string) -> string {
	trees:= get_tree_slice(input)

	it := make_k_comb_iterator(trees, 4)
	defer destroy_k_comb_it(&it)

	count := 0

	for perm in next_k_comb(&it) {
		if is_square(perm) {
			count += 1
		}
	}

	// fmt.println(is_square([4]m.Point2{trees[0], trees[2], trees[1], trees[3]}))

	return fmt.aprintf("%d", count)
}

main :: proc() {
	result := aoc.run_day(
		2026,
		3,
		part1,
		part2,
	)

	fmt.println(result)
}
