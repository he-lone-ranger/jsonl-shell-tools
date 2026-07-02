# shellcheck shell=bash

jsonl_die() {
  local status=$1
  shift
  printf '%s\n' "$*" >&2
  exit "$status"
}

jsonl_require_readable() {
  local file=$1
  [ -r "$file" ] || jsonl_die 1 "cannot read file: $file"
}

jsonl_is_positive_int() {
  case ${1:-} in
    ''|*[!0-9]*) return 1 ;;
  esac
  [ "$1" -gt 0 ]
}

jsonl_config_value() {
  local file=$1
  local key=$2
  [ -r "$file" ] || return 1
  awk -v key="$key" '
    /^[[:space:]]*#/ { next }
    {
      line = $0
      sub(/[[:space:]]*#.*/, "", line)
      split(line, parts, "=")
      name = parts[1]
      gsub(/^[[:space:]]+|[[:space:]]+$/, "", name)
      if (name != key) next
      value = substr(line, index(line, "=") + 1)
      gsub(/^[[:space:]]+|[[:space:]]+$/, "", value)
      gsub(/^"|"$/, "", value)
      print value
      exit
    }
  ' "$file"
}

jsonl_config_bool() {
  local file=$1
  local key=$2
  local fallback=$3
  local value
  value=$(jsonl_config_value "$file" "$key" || true)
  case $value in
    true|1|yes) printf '1\n' ;;
    false|0|no) printf '0\n' ;;
    '') printf '%s\n' "$fallback" ;;
    *) printf '%s\n' "$fallback" ;;
  esac
}
