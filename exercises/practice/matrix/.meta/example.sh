#!/usr/bin/env bash

# Print an error message to stderr and exit with status 1.
die() {
  echo "$*" >&2
  exit 1
}

# Extract a 1-based row or column from a newline-delimited matrix string.
main() {
  (($# == 3)) || die "usage: matrix.sh <row|column> <matrix_string> <index>"

  local op=$1
  local matrix=$2
  local index_arg=$3

  [[ -n ${matrix} ]] || die "matrix must not be empty"
  [[ ${index_arg} =~ ^[1-9][0-9]*$ ]] || die "index must be a positive integer"
  ((${#index_arg} <= 18)) || die "index out of range"

  local -i index=${index_arg}
  local -a rows cols result
  local line

  readarray -t rows <<< "${matrix}"

  case ${op} in
    row)
      ((index <= ${#rows[@]})) || die "row index out of range"
      read -r -a cols <<< "${rows[index - 1]}"
      echo "${cols[*]}"
      ;;
    column)
      result=()
      for line in "${rows[@]}"; do
        read -r -a cols <<< "${line}"
        ((index <= ${#cols[@]})) || die "column index out of range"
        result+=("${cols[index - 1]}")
      done
      echo "${result[*]}"
      ;;
    *)
      die "first arg should be 'row' or 'column'"
      ;;
  esac
}

main "$@"
