# jsonl-shell-tools

Small shell wrappers for inspecting JSONL exports from RPC endpoint batches.
The tools stay close to coreutils and awk so they work on minimal hosts.

## Behavior

- `jsonl-count` counts non-blank JSONL records across one or more files.
- Blank lines are ignored by default; pass `--blank` to include them.
- `jsonl-head` prints the first N records and stops reading early.
- Both commands accept `-` for stdin and load defaults from `config/jsonl-tools.toml`.
- Invalid numeric flags exit with status 2; unreadable inputs exit with status 1.

## Usage

```sh
./bin/jsonl-count fixtures/rpc-batch.jsonl
./bin/jsonl-head -n 3 fixtures/rpc-batch.jsonl
cat fixtures/rpc-batch.jsonl | ./bin/jsonl-count -
```

Sample config:

```toml
default_head = 5
skip_blank = true
```

## Edge cases

- A final line without a trailing newline is still counted.
- `--blank` counts empty and whitespace-only lines as records.
- `jsonl-head` returns success even when fewer records exist than requested.

## Tests

```sh
./tests/run-tests.sh
```

The suite creates temporary JSONL files and checks counting, slicing, config loading, and failure exit codes.
