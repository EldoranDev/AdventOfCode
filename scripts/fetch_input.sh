#!/usr/bin/env bash

set -euo pipefail

trap 'echo "Error on line $LINENO"' ERR

if [[ -z "${AOC_SESSION:-}" ]]; then
    echo "AOC_SESSION is not set (add it to .env)" >&2
    exit 1
fi

folder="./inputs/$1"

INPUT="$folder/$2.in"

mkdir -p "$folder"

if ! curl --silent --show-error --fail \
    -o "$INPUT" \
    --cookie "session=$AOC_SESSION" \
    "https://adventofcode.com/$1/day/$((10#$2))/input"; then
    rm -f "$INPUT"
    echo "Failed to fetch input (is AOC_SESSION set and the day unlocked?)" >&2
    exit 1
fi

echo "Created input at: $INPUT"
