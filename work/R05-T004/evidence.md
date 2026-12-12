# R05-T004 Evidence: Bring `'rectangles'` `example.sh` Up to the Style Guide

## 1. Baseline `shellcheck -o all` Diagnostics (`exit 1`)
Command:
```bash
/opt/homebrew/bin/shellcheck -o all exercises/practice/rectangles/.meta/example.sh
```
Baseline output (`ShellCheck 0.12.0`, exit `1`): **31 `SC2250` diagnostics** across 19 lines (`Prefer putting braces around variable references even when not strictly required`):
- Line 28: `"$topL"` -> `"${topL}"`
- Line 29: `"$topL"` -> `"${topL}"`
- Line 30: `"$bottomL"` -> `"${bottomL}"`
- Line 31: `"$topR"` -> `"${topR}"`
- Line 32: `"$r1,$c2"` -> `"${r1},${c2}"` (2 occurrences)
- Line 33: `"$topL" "$bottomR"` -> `"${topL}" "${bottomR}"` (2 occurrences)
- Line 40: `"$count"` -> `"${count}"`
- Line 48: `"$r,$c"` -> `"${r},${c}"` (2 occurrences)
- Line 64: `"$vertex"` -> `"${vertex}"`
- Line 66: `"$v"` -> `"${v}"`
- Line 67: `"$v"` -> `"${v}"`
- Line 76: `"$v"` -> `"${v}"`
- Line 77: `"$v"` -> `"${v}"`
- Line 84: `"$topL"` -> `"${topL}"`
- Line 85: `"$bottomR"` -> `"${bottomR}"`
- Line 87: `"$r1" "$c1" "$c2"` -> `"${r1}" "${c1}" "${c2}"` (3 occurrences)
- Line 88: `"$r2" "$c1" "$c2"` -> `"${r2}" "${c1}" "${c2}"` (3 occurrences)
- Line 89: `"$c1" "$r1" "$r2"` -> `"${c1}" "${r1}" "${r2}"` (3 occurrences)
- Line 90: `"$c2" "$r1" "$r2"` -> `"${c2}" "${r1}" "${r2}"` (3 occurrences)

---

## 2. Commit Group 1 Fixes Applied & Reasons
| SC Code / Style Rule | Original Line(s) | Fix Applied | Reason |
| :--- | :--- | :--- | :--- |
| `SC2250` | 28–33, 40, 48, 64–90 | Added `${...}` braces to all 31 variable expansions | Satisfies `shellcheck -o all` parameter-expansion style rule. |
| Missing `local` declarations | 18, 65, 76 | Added `i` to `local -i count=0 i` in `main`; added `local v` in `verts_to_right` and `verts_below` | Prevents loop variables from leaking into global scope. |
| Unused `local vertex` | 72, 74 | Changed `parse_vertex "$1" r c` to `parse_vertex "${vertex}" r c` | Uses the declared `local vertex` consistently. |
| Unquoted command substitution (`SC2046` / `SC2312`) | 28–29 | Captured `right_out=$(verts_to_right "${topL}")` and `below_out=$(verts_below "${topL}")`, checked `[[ -n ... ]]`, and populated `right_verts` / `below_verts` via `readarray -t ... <<< ...` | Eliminates implicit word splitting, safely handles empty arrays, preserves `verts_to_right`/`verts_below` interfaces, and avoids `SC2312` process-substitution return-value masking without suppressions. |
| Global `width` initialization | 8 | `declare -i width=0` | Initializes global integer explicitly; `rows`, `vertices`, and `width` remain documented top-level globals shared across `main`, `find_vertices`, `verts_to_right`, `verts_below`, `horizontal_line`, and `vertical_line`. |

---

## 3. Commit Group 1 Validation Results

### `shellcheck -o all`
```bash
/opt/homebrew/bin/shellcheck -o all exercises/practice/rectangles/.meta/example.sh
```
- Output: *(none)*
- Exit status: `0` (**PASS**)

### Bats Tests (Scratch `/tmp` Copy of `.meta/example.sh`)
```bash
tmpdir=$(mktemp -d /tmp/rectangles-check.XXXXXX)
cp -R exercises/practice/rectangles/. "$tmpdir/"
cp "$tmpdir/.meta/example.sh" "$tmpdir/rectangles.sh"
(cd "$tmpdir" && PATH="/opt/homebrew/bin:$PATH" BATS_RUN_SKIPPED=true bats rectangles.bats)
rm -rf "$tmpdir"
```
Output (`exit 0`, **PASS** — `14/14` passed):
```text
1..14
ok 1 test_no_rows
ok 2 test_no_columns
ok 3 test_no_rectangles
ok 4 test_one_rectangle
ok 5 test_two_rectangles_without_shared_parts
ok 6 test_five_rectangles_with_shared_parts
ok 7 test_rectangle_of_height_1_is_counted
ok 8 test_rectangle_of_width_1_is_counted
ok 9 test_1x1_square_is_counted
ok 10 test_only_complete_rectangles_are_counted
ok 11 test_rectangles_can_be_of_different_sizes
ok 12 test_corner_is_required_for_a_rectangle_to_be_complete
ok 13 test_large_input_with_many_rectangles
ok 14 test_rectangles_must_have_four_sides
```
`git diff --exit-code exercises/practice/rectangles/rectangles.bats` -> exit `0` (tests unchanged).

---

## 4. Commit Group 1 Official Validator Run (`94ca510` on `R05-T004`)
- **Official exercise validator (`bin/validate_one_exercise`):**
  ```bash
  PATH="/opt/homebrew/opt/grep/libexec/gnubin:/opt/homebrew/bin:$PATH" /opt/homebrew/bin/bash ./bin/validate_one_exercise exercises/practice/rectangles
  ```
  ```text
  Processing rectangles
  1..14
  ok 1 test_no_rows
  ok 2 test_no_columns
  ok 3 test_no_rectangles
  ok 4 test_one_rectangle
  ok 5 test_two_rectangles_without_shared_parts
  ok 6 test_five_rectangles_with_shared_parts
  ok 7 test_rectangle_of_height_1_is_counted
  ok 8 test_rectangle_of_width_1_is_counted
  ok 9 test_1x1_square_is_counted
  ok 10 test_only_complete_rectangles_are_counted
  ok 11 test_rectangles_can_be_of_different_sizes
  ok 12 test_corner_is_required_for_a_rectangle_to_be_complete
  ok 13 test_large_input_with_many_rectangles
  ok 14 test_rectangles_must_have_four_sides
  ```
  - Exit status: `0` (**PASS** — `14/14` passed, `0` skipped).
- **`/opt/homebrew/bin/shellcheck -o all exercises/practice/rectangles/.meta/example.sh`:** No output, exit status `0` (**PASS**).

---

## 5. Commit Group 2: Formatting, Naming & Documentation
- **2-space indentation & spacing (lines 1–190):** Converted 4-space indentation to Google Shell Style Guide 2-space indentation; standardized arithmetic spacing (`((i = 1; ...))`, `((width < ${#rows[i]}))`, `col2 - col1 + 1`) and `&&` line continuations in `is_rectangle`.
- **Global documentation (lines 5–11):** Replaced `# gonna use globals` with explicit documentation of `rows`, `vertices`, and `width`.
- **Google-style function headers:** Added `#######################################` doc comments above all 8 functions (`main`, `find_vertices`, `parse_vertex`, `verts_to_right`, `verts_below`, `is_rectangle`, `horizontal_line`, `vertical_line`) documenting purpose, globals, arguments, and outputs.
- **`lowercase_snake_case` renames:** Renamed `topL` -> `top_left`, `topR` -> `top_right`, `bottomL` -> `bottom_left`, `bottomR` -> `bottom_right` in `main` and `is_rectangle` (leaving `parse_vertex` `_row`/`_col` namerefs collision-free).
- **Final invocation:** Updated `main` to `main "$@"`.

### Group 2 Validation Results
- `/opt/homebrew/bin/shellcheck -o all exercises/practice/rectangles/.meta/example.sh`: No output, exit `0` (**PASS**).
- Scratch `/tmp` Bats run (`BATS_RUN_SKIPPED=true bats rectangles.bats`): `14/14` passed, exit `0` (**PASS**).
- `git diff --exit-code exercises/practice/rectangles/rectangles.bats`: exit `0` (**PASS**).
- `git diff --check -- exercises/practice/rectangles/`: exit `0` (**PASS**).
- Official `bin/validate_one_exercise exercises/practice/rectangles`: Deferred until Group 2 is committed.

---

## 6. Final Post-Commit Validation Run (`33b7ef5` on `R05-T004`)
- **Official exercise validator (`bin/validate_one_exercise`):**
  ```bash
  PATH="/opt/homebrew/opt/grep/libexec/gnubin:/opt/homebrew/bin:$PATH" /opt/homebrew/bin/bash ./bin/validate_one_exercise exercises/practice/rectangles
  ```
  ```text
  Processing rectangles
  1..14
  ok 1 test_no_rows
  ok 2 test_no_columns
  ok 3 test_no_rectangles
  ok 4 test_one_rectangle
  ok 5 test_two_rectangles_without_shared_parts
  ok 6 test_five_rectangles_with_shared_parts
  ok 7 test_rectangle_of_height_1_is_counted
  ok 8 test_rectangle_of_width_1_is_counted
  ok 9 test_1x1_square_is_counted
  ok 10 test_only_complete_rectangles_are_counted
  ok 11 test_rectangles_can_be_of_different_sizes
  ok 12 test_corner_is_required_for_a_rectangle_to_be_complete
  ok 13 test_large_input_with_many_rectangles
  ok 14 test_rectangles_must_have_four_sides
  ```
  - Exit status: `0` (**PASS** — `14/14` passed, `0` skipped).
- **`/opt/homebrew/bin/shellcheck -o all exercises/practice/rectangles/.meta/example.sh`:** No output, exit `0` (**PASS**).
- **`./bin/configlet lint`:** `Basic linting finished successfully`, exit `0` (**PASS**).
- **`git diff --exit-code exercises/practice/rectangles/rectangles.bats`:** Exit `0` (**PASS** — `rectangles.bats` unchanged).
