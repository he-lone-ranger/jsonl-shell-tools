#!/usr/bin/env bash
set -euo pipefail

repo_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
count_cmd="$repo_dir/bin/jsonl-count"
head_cmd="$repo_dir/bin/jsonl-head"
tmp_dir=$(mktemp -d)
trap 'rm -rf "$tmp_dir"' EXIT

sample="$tmp_dir/sample.jsonl"
printf '%s\n' '{"id":1}' '' '{"id":2}' '{"id":3}' > "$sample"

assert_eq() {
  local expected=$1
  local actual=$2
  local label=$3
  if [ "$expected" != "$actual" ]; then
    printf 'not ok - %s (expected %s, got %s)\n' "$label" "$expected" "$actual" >&2
    exit 1
  fi
  printf 'ok - %s\n' "$label"
}

assert_eq "3" "$("$count_cmd" "$sample")" "counts non-blank records"
assert_eq "4" "$("$count_cmd" --blank "$sample")" "counts blank records on request"

prefix=$("$head_cmd" -n 2 "$sample")
expected_prefix=$(printf '%s\n' '{"id":1}' '{"id":2}')
assert_eq "$expected_prefix" "$prefix" "prints requested prefix"

config="$tmp_dir/custom.toml"
printf 'default_head = 1\nskip_blank = false\n' > "$config"
assert_eq '{"id":1}' "$("$head_cmd" --config "$config" "$sample")" "reads default head from config"
assert_eq "4" "$("$count_cmd" --config "$config" "$sample")" "reads skip_blank from config"
assert_eq "3" "$(cat "$sample" | "$count_cmd" -)" "reads stdin"

if "$head_cmd" -n 0 "$sample" >/dev/null 2>&1; then
  printf 'not ok - rejects zero limit\n' >&2
  exit 1
fi
printf 'ok - rejects zero limit\n'
