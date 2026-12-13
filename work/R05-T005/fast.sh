#!/usr/bin/env bash

# Print an error message to stderr and exit with status 1.
die() {
  echo "$*" >&2
  exit 1
}

# Return 0 if the given string reads the same forwards and backwards.
is_palindrome() {
  local word=$1
  local -i i len=${#word}
  local -i half=$((len / 2))

  for ((i = 0; i < half; i++)); do
    if [[ ${word:i:1} != "${word:len - i - 1:1}" ]]; then
      return 1
    fi
  done
  return 0
}

# Find the smallest palindrome product and all its factor pairs in [min, max].
find_smallest() {
  local -i min=$1 max=$2
  local -i a b prod best=0 found=0
  local factors=""

  for ((a = min; a <= max; a++)); do
    if ((min >= 0 && found && a * a > best)); then
      break
    fi
    for ((b = a; b <= max; b++)); do
      prod=$((a * b))
      if ((min >= 0 && found && prod > best)); then
        break
      fi
      if ((!found || prod < best)); then
        if is_palindrome "${prod}"; then
          best=${prod}
          found=1
          factors=" [${a}, ${b}]"
        fi
      elif ((prod == best)); then
        factors+=" [${a}, ${b}]"
      fi
    done
  done

  if ((found)); then
    printf "%d:%s\n" "${best}" "${factors}"
  fi
}

# Find the largest palindrome product and all its factor pairs in [min, max].
find_largest() {
  local -i min=$1 max=$2
  local -i a b prod best=0 found=0
  local factors=""

  for ((a = max; a >= min; a--)); do
    if ((min >= 0 && found && a * max < best)); then
      break
    fi
    for ((b = max; b >= a; b--)); do
      prod=$((a * b))
      if ((min >= 0 && found && prod < best)); then
        break
      fi
      if ((!found || prod > best)); then
        if is_palindrome "${prod}"; then
          best=${prod}
          found=1
          factors=" [${a}, ${b}]"
        fi
      elif ((prod == best)); then
        # Prepend because 'a' decreases each iteration, preserving ascending 'a' order.
        factors=" [${a}, ${b}]${factors}"
      fi
    done
  done

  if ((found)); then
    printf "%d:%s\n" "${best}" "${factors}"
  fi
}

# Validate arguments and dispatch smallest or largest palindrome search.
main() {
  local which=$1
  local -i min=$2 max=$3

  ((min > max)) && die "min must be <= max"

  case ${which} in
    smallest) find_smallest "${min}" "${max}" ;;
    largest) find_largest "${min}" "${max}" ;;
    *) die "first arg should be 'smallest' or 'largest'" ;;
  esac
}

main "$@"
