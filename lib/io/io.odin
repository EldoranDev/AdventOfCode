package aoc_io

import "core:fmt"
import "core:os"
import "core:strings"

// Reads the input file and splits it into lines.
// The returned lines are slices into `buffer` (no per-line copies), so they
// stay valid only as long as `buffer` is alive. Free both with `delete`.
read_input :: proc(
	year: int,
	day: int,
	test: bool,
	allocator := context.allocator,
) -> (
	lines: []string,
	buffer: []byte,
	ok: bool,
) {
	postfix := test ? "in-test" : "in"
	path := fmt.tprintf("inputs/%d/%02d.%s", year, day, postfix)

	data, err := os.read_entire_file(path, allocator)
	if err != nil {
		fmt.eprintf("%v", err)
		return nil, nil, false
	}

	list := make([dynamic]string, 0, strings.count(string(data), "\n") + 1, allocator)

	it := string(data)
	for line in strings.split_lines_iterator(&it) {
		append(&list, line)
	}

	if len(list) > 0 && list[len(list) - 1] == "" {
		pop(&list)
	}

	return list[:], data, true
}

get_input_groups :: proc(input: []string, allocator := context.allocator) -> [][]string {
	groups := make([dynamic][]string, allocator = allocator)
	group := make([dynamic]string, allocator = allocator)

	for line in input {
		if len(line) == 0 {
			append(&groups, group[:])

			group = make([dynamic]string, allocator = allocator)
			continue
		}

		append(&group, line)
	}

	append(&groups, group[:])

	return groups[:]
}

delete_input_groups :: proc (groups: [][]string) {
	for group in groups {
		delete(group)
	}
	delete(groups)
}
