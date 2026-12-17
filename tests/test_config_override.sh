#!/usr/bin/env bash
set -euo pipefail

repo_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
tmp_dir=$(mktemp -d)
trap 'rm -rf "$tmp_dir"' EXIT

printf '%s\n' '{"a":1}' '{"a":2}' > "$tmp_dir/in.jsonl"
printf 'default_head = 1\n' > "$tmp_dir/custom.toml"

output=$("$repo_dir/bin/jsonl-head" --config "$tmp_dir/custom.toml" "$tmp_dir/in.jsonl")
expected='{"a":1}'
if [ "$output" != "$expected" ]; then
  printf 'config override failed: %s\n' "$output" >&2
  exit 1
fi
printf 'config override ok\n'
