# Advent of Code Solutions

Solutions for Advent of Code written in [Odin](https://odin-lang.org/). For TypeScript solutions for the years 2015-2025, check the [typescript branch](https://github.com/EldoranDev/AdventOfCode/tree/typescript).

## Setup

Requirements:

- [Odin](https://odin-lang.org/)
- [go-task](https://taskfile.dev/) (installed as `task` or `go-task`, depending on the system)
- `curl` to fetch inputs
- [hyperfine](https://github.com/sharkdp/hyperfine) for benchmarking (optional)

To fetch inputs, copy `.env.dist` to `.env` and set `AOC_SESSION` to the value of the `session` cookie from adventofcode.com.

## Commands

> [!TIP]
> `YEAR` and `DAY` default to today's date and can be overwritten for all commands.

```bash
# Scaffold a day from templates/day_template.odin and fetch its input
task new
task new YEAR=[year] DAY=[day]
```

```bash
# Fetch the input of a day to inputs/[year]/[day].in
task get
task get YEAR=[year] DAY=[day]
```

```bash
# Run a part of a day (part defaults to 1)
# Add --test after the part to use inputs/[year]/[day].in-test instead
task run -- [part]
task run -- [part] --test
task run YEAR=[year] DAY=[day] -- [part]
```

```bash
# Benchmark a part of a day (requires hyperfine)
task bench:day -- [part]
task bench:day YEAR=[year] DAY=[day] -- [part]
```

```bash
# Run the tests for the shared library in lib/
task test
```

## Inputs

My personal inputs are not shared in this repository.

Although it is not strictly forbidden, the creator [asks](https://www.reddit.com/r/adventofcode/comments/e7khy8/are_everyones_input_data_and_by_extension/fa13hb9/) that personal inputs are not shared or collected.

To refetch the input of an already created day, run `task get YEAR=[year] DAY=[day]`.
