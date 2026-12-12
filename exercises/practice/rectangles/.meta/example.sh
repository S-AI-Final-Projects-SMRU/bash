#!/usr/bin/env bash

shopt -s extglob

# Shared diagram state populated in main/find_vertices and read across helpers:
#   rows: lines of the ASCII grid read from stdin
#   vertices: "row,col" coordinates of all '+' corner characters
#   width: maximum line width across rows
declare -a rows=()
declare -a vertices=()
declare -i width=0

#######################################
# Read an ASCII diagram from stdin and print the total rectangle count.
# Globals:
#   rows, vertices, width
# Arguments:
#   None
# Outputs:
#   Writes the rectangle count to stdout.
#######################################
main() {
  local -i count=0 i

  # Read the incoming layout from stdin.
  [[ -t 0 ]] || readarray -t rows

  # Find the maximum line width across all rows.
  width=${#rows[0]}
  for ((i = 1; i < ${#rows[@]}; i++)); do
    ((width < ${#rows[i]})) && width=${#rows[i]}
  done

  find_vertices

  local top_left top_right bottom_left bottom_right right_out below_out
  local -i r1 r2 c1 c2
  local -a right_verts=() below_verts=()

  for top_left in "${vertices[@]}"; do
    right_verts=()
    below_verts=()
    right_out=$(verts_to_right "${top_left}")
    [[ -n ${right_out} ]] && readarray -t right_verts <<< "${right_out}"
    below_out=$(verts_below "${top_left}")
    [[ -n ${below_out} ]] && readarray -t below_verts <<< "${below_out}"
    for top_right in "${right_verts[@]}"; do
      for bottom_left in "${below_verts[@]}"; do
        parse_vertex "${bottom_left}" r1 c1
        parse_vertex "${top_right}"   r2 c2
        bottom_right="${r1},${c2}"
        if is_rectangle "${top_left}" "${bottom_right}"; then
          ((count++))
        fi
      done
    done
  done

  echo "${count}"
}

#######################################
# Collect all '+' vertex coordinates into the vertices array.
# Globals:
#   rows, width, vertices
# Arguments:
#   None
#######################################
find_vertices() {
  local -i r c
  for ((r = 0; r < ${#rows[@]}; r++)); do
    for ((c = 0; c < width; c++)); do
      if [[ ${rows[r]:c:1} == "+" ]]; then
        vertices+=("${r},${c}")
      fi
    done
  done
}

#######################################
# Split a "row,col" coordinate string into caller-provided variables.
# Arguments:
#   $1 - vertex string in "row,col" format
#   $2 - nameref for row index
#   $3 - nameref for column index
#######################################
parse_vertex() {
  local vertex=$1
  local -n _row=$2 _col=$3
  _row=${vertex%,*}
  _col=${vertex#*,}
}

#######################################
# Print all vertices on the same row to the right of the given vertex.
# Globals:
#   vertices
# Arguments:
#   $1 - reference vertex ("row,col")
# Outputs:
#   Writes matching "row,col" coordinates to stdout, one per line.
#######################################
verts_to_right() {
  local vertex=$1
  local -i r c rr cc
  local v
  parse_vertex "${vertex}" r c
  for v in "${vertices[@]}"; do
    parse_vertex "${v}" rr cc
    ((r == rr && c < cc)) && echo "${v}"
  done
}

#######################################
# Print all vertices in the same column below the given vertex.
# Globals:
#   vertices
# Arguments:
#   $1 - reference vertex ("row,col")
# Outputs:
#   Writes matching "row,col" coordinates to stdout, one per line.
#######################################
verts_below() {
  local vertex=$1
  local -i r c rr cc
  local v
  parse_vertex "${vertex}" r c
  for v in "${vertices[@]}"; do
    parse_vertex "${v}" rr cc
    ((c == cc && r < rr)) && echo "${v}"
  done
}

#######################################
# Return 0 if top_left and bottom_right form a complete rectangle.
# Arguments:
#   $1 - top-left vertex ("row,col")
#   $2 - bottom-right vertex ("row,col")
# Returns:
#   0 if all four sides are complete, non-zero otherwise.
#######################################
is_rectangle() {
  local top_left=$1 bottom_right=$2
  local -i r1 r2 c1 c2
  parse_vertex "${top_left}"     r1 c1
  parse_vertex "${bottom_right}" r2 c2

  horizontal_line "${r1}" "${c1}" "${c2}" \
    && horizontal_line "${r2}" "${c1}" "${c2}" \
    && vertical_line   "${c1}" "${r1}" "${r2}" \
    && vertical_line   "${c2}" "${r1}" "${r2}"
}

#######################################
# Check whether a horizontal segment consists only of '-' or '+'.
# Globals:
#   rows
# Arguments:
#   $1 - row index
#   $2 - start column
#   $3 - end column
#######################################
horizontal_line() {
  local -i row=$1 col1=$2 col2=$3
  [[ ${rows[row]:col1:col2 - col1 + 1} == +([-+]) ]]
}

#######################################
# Check whether a vertical segment consists only of '|' or '+'.
# Globals:
#   rows
# Arguments:
#   $1 - column index
#   $2 - start row
#   $3 - end row
#######################################
vertical_line() {
  local -i col=$1 row1=$2 row2=$3 r
  for ((r = row1; r <= row2; r++)); do
    [[ ${rows[r]:col:1} == @([|+]) ]] || return 1
  done
}

main "$@"
