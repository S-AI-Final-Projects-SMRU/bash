# Evidence — R05-T005 (`palindrome-products` Performance Optimization)

## 1. Environment & Tool Versions

- **Branch:** `R05-T005` (created from `main` at `c4941b3105923bfb5b7649a42ec38fd88daf5e89`)
- **Bash:** `/opt/homebrew/bin/bash` — `GNU bash, version 5.3.20(1)-release (aarch64-apple-darwin25.2.0)`
- **Bats:** `Bats 1.14.0`
- **ShellCheck:** `0.12.0`
- **Configlet:** `4.0.3`
- **Hyperfine:** `hyperfine 2.0.0`

---

## 2. Algorithm Reasoning (`work/R05-T005/fast.sh`)

1. **Factor-Pair Search with Mathematically Safe Pruning (`find_smallest`, `find_largest`):**
   - Instead of scanning every integer product $n \in [\text{min}^2, \text{max}^2]$ and spawning a `$(factors ...)` subshell to factorize each palindrome, `fast.sh` iterates factor pairs $(a, b)$ with $a \le b$ directly in $[ \text{min}, \text{max} ]$.
   - For non-negative ranges ($\text{min} \ge 0$), products $a \cdot b$ are monotonically non-decreasing in both $a$ and $b$:
     - **`find_largest`**: `a` iterates downward from `max` to `min`, `b` downward from `max` to `a`. Once a palindrome `best` is found (`found == 1`), `a * max < best` safely breaks the outer loop and `a * b < best` safely breaks the inner loop. When `prod == best`, the pair is prepended (`" [${a}, ${b}]${factors}"`) because `a` decreases each iteration, preserving ascending `a` order (`[1, 9] [3, 3]`).
     - **`find_smallest`**: `a` iterates upward from `min` to `max`, `b` upward from `a` to `max`. Once `found == 1`, `a * a > best` safely breaks the outer loop and `a * b > best` safely breaks the inner loop. When `prod == best`, `" [${a}, ${b}]"` is appended without re-running `is_palindrome`.
   - For negative ranges ($\text{min} < 0$), pruning is disabled (`min >= 0` guard) because $a \cdot b$ is not monotonic when factors can be negative.
2. **Separate `found` Indicator:**
   - Uses `found=0` / `found=1` rather than `best=0` as a sentinel so `0` is handled unambiguously as a valid palindrome product.
3. **Outside-In `is_palindrome`:**
   - Checks characters from `i = 0` inward to `len / 2` (`[[ ${word:i:1} != "${word:len - i - 1:1}" ]]`), rejecting most non-palindromes on the first comparison.
4. **No Dynamic Arithmetic Operators or ShellCheck Suppressions:**
   - Splitting `find_smallest` and `find_largest` eliminates the dynamic `$cond` operator in `(( ... ))` and removes `# shellcheck disable=SC1009,SC1072,SC1073`.

---

## 3. Bats Timing Comparison (`BATS_RUN_SKIPPED=true bats --timing palindrome_products.bats`)

Both runs were executed in an isolated `/tmp` scratch copy of `exercises/practice/palindrome-products/` with the tested script copied to `palindrome_products.sh`.

| # | Test Name | Original (ms) | `fast.sh` (ms) | Change |
| :---: | :--- | :---: | :---: | :---: |
| 1 | `test_find_the_smallest_palindrome_from_single_digit_factors` | 12 | 12 | 0 ms |
| 2 | `test_find_the_largest_palindrome_from_single_digit_factors` | 19 | 13 | -6 ms |
| 3 | `test_find_the_smallest_palindrome_from_double_digit_factors` | 14 | 12 | -2 ms |
| 4 | `test_find_the_largest_palindrome_from_double_digit_factors` | 25 | 12 | -13 ms |
| 5 | `test_find_the_smallest_palindrome_from_triple_digit_factors` | 16 | 22 | +6 ms |
| 6 | `test_find_the_largest_palindrome_from_triple_digit_factors` | 859 | 44 | **-815 ms (19.5x faster)** |
| 7 | `test_find_the_smallest_palindrome_from_four_digit_factors` | 36 | 102 | +66 ms (minor regression) |
| 8 | `test_find_the_largest_palindrome_from_four_digit_factors` | 8471 | 61 | **-8410 ms (138.9x faster)** |
| 9 | `test_empty_result_for_smallest_if_no_palindrome_in_the_range` | 34 | 9 | -25 ms |
| 10 | `test_empty_result_for_largest_if_no_palindrome_in_the_range` | 9 | 10 | +1 ms |
| 11 | `test_error_result_for_smallest_if_min_is_more_than_max` | 10 | 10 | 0 ms |
| 12 | `test_error_result_for_largest_if_min_is_more_than_max` | 9 | 11 | +2 ms |
| 13 | `test_smallest_product_does_not_use_the_smallest_factor` | 5399 | 582 | **-4817 ms (9.3x faster)** |
| 14 | `test_error_result_for_first_param` | 9 | 10 | +1 ms |
| **Total** | **Sum of 14 test timings (`exit 0`, `14/14` pass)** | **14922 ms** | **910 ms** | **16.4x faster** |

*Note on Test 7 (`smallest 1000 9999`):* `1000 * b` always ends in `0` and is never a palindrome, so `a = 1000` checks `b = 1000..9999` before `a = 1001, b = 1001` finds `1002001`, explaining the +66 ms difference (102 ms vs 36 ms).

---

## 4. Hyperfine Benchmarks (`--warmup 1 --runs 3`)

### Benchmark A: `largest 1000 9999`
```bash
/opt/homebrew/bin/hyperfine --warmup 1 --runs 3 \
  "/opt/homebrew/bin/bash exercises/practice/palindrome-products/.meta/example.sh largest 1000 9999" \
  "/opt/homebrew/bin/bash work/R05-T005/fast.sh largest 1000 9999"
```
- **Exit status:** `0`
- **Original `.meta/example.sh`:** `9.489 s ± 0.322 s` (`min 9.137 s … max 9.769 s`), Memory `6.8 MiB`
- **Optimized `work/R05-T005/fast.sh`:** `0.055 s ± 0.001 s` (`min 0.053 s … max 0.056 s`), Memory `6.7 MiB`
- **Measured speedup:** **`173.2x faster`** (`-99.4%`)

### Benchmark B: `smallest 3215 4000`
```bash
/opt/homebrew/bin/hyperfine --warmup 1 --runs 3 \
  "/opt/homebrew/bin/bash exercises/practice/palindrome-products/.meta/example.sh smallest 3215 4000" \
  "/opt/homebrew/bin/bash work/R05-T005/fast.sh smallest 3215 4000"
```
- **Exit status:** `0`
- **Original `.meta/example.sh`:** `6.142 s ± 0.083 s` (`min 6.051 s … max 6.213 s`), Memory `6.8 MiB`
- **Optimized `work/R05-T005/fast.sh`:** `0.664 s ± 0.010 s` (`min 0.657 s … max 0.676 s`), Memory `6.8 MiB`
- **Measured speedup:** **`9.2x faster`** (`-89.2%`)

---

## 5. Differential Testing & ShellCheck

- **ShellCheck:**
  - Command: `/opt/homebrew/bin/shellcheck -o all work/R05-T005/fast.sh`
  - Exit status: `0` (no warnings, zero `# shellcheck disable=` directives).
- **Differential Testing (stdout, stderr, exit status):**
  - All 14 existing test inputs: **14/14 exact matches**.
  - Additional positive ranges (`smallest 1 1`, `largest 1 1`, `smallest 1 100`, `largest 1 100`, `smallest 10 15`, `largest 10 15`, `smallest 14 15`, `largest 1002 1003`, `smallest 12 99` -> `252: [12, 21] [14, 18]`, `largest 12 30` -> `696: [24, 29]`, `largest 0 5` -> `9: [3, 3]`): **11/11 exact matches**.
  - Boundary cases involving `0` and negative factors (7 differences; outside canonical positive-integer domain):

| Input | Original stdout / stderr / exit | `fast.sh` stdout / stderr / exit | Reason |
| :--- | :--- | :--- | :--- |
| `smallest 0 0` | `''` / `line 50: n / i : division by 0` / `0` | `0: [0, 0]` / `''` / `0` | Original `factors()` divides by `i=0` |
| `largest 0 0` | `''` / `line 50: n / i : division by 0` / `0` | `0: [0, 0]` / `''` / `0` | Original `factors()` divides by `i=0` |
| `smallest 0 5` | `''` / `line 50: n / i : division by 0` (x12) / `0` | `0: [0, 0] [0, 1] [0, 2] [0, 3] [0, 4] [0, 5]` / `''` / `0` | Original `factors()` divides by `i=0` |
| `smallest -9 -1` | `''` / `''` / `0` | `1: [-1, -1]` / `''` / `0` | Original sets `start=81, end=1, step=1` (loop skipped) |
| `largest -9 -1` | `''` / `''` / `0` | `9: [-9, -1] [-3, -3]` / `''` / `0` | Original sets `start=1, end=81, step=-1` (loop skipped) |
| `smallest -5 5` | `''` / `''` / `0` | `0: [-5, 0] ... [0, 5]` / `''` / `0` | Original sets `start=25, end=25` (misses `0` and negatives) |
| `largest -5 5` | `''` / `''` / `0` | `9: [-3, -3] [3, 3]` / `''` / `0` | Original sets `start=25, end=25` (misses `9`) |

  - **Additional CLI Boundary Cases:**
    - `no args` (`rc=1`, stderr: `first arg should be 'smallest' or 'largest'`), `2 args: smallest 1` (`rc=1`, stderr: `min must be <= max`), `4 args: smallest 1 9 extra` (`rc=0`, stdout: `1: [1, 1]`), `invalid op: medium 1 9` (`rc=1`), and `smallest 1 b` (`rc=1`, stderr: `min must be <= max`) all **matched identically**.
    - `1 arg: smallest`, `smallest a b`, and `smallest a 9` coerce unset/non-numeric args to `0` via `local -i`, triggering the same `division by 0` crash in original `example.sh` vs `0: [0, 0]...` in `fast.sh`.
  - **`is_palindrome` Verification:** Confirmed `rc=0` for `0, 1, 5, 9, 11, 121, 9009, 99000099` and `rc=1` for `10, 12, 123`.

### Raw `bats --timing` Outputs

**Baseline (`.meta/example.sh`, `exit 0`):**
```text
1..14
ok 1 test_find_the_smallest_palindrome_from_single_digit_factors in 12ms
ok 2 test_find_the_largest_palindrome_from_single_digit_factors in 19ms
ok 3 test_find_the_smallest_palindrome_from_double_digit_factors in 14ms
ok 4 test_find_the_largest_palindrome_from_double_digit_factors in 25ms
ok 5 test_find_the_smallest_palindrome_from_triple_digit_factors in 16ms
ok 6 test_find_the_largest_palindrome_from_triple_digit_factors in 859ms
ok 7 test_find_the_smallest_palindrome_from_four_digit_factors in 36ms
ok 8 test_find_the_largest_palindrome_from_four_digit_factors in 8471ms
ok 9 test_empty_result_for_smallest_if_no_palindrome_in_the_range in 34ms
ok 10 test_empty_result_for_largest_if_no_palindrome_in_the_range in 9ms
ok 11 test_error_result_for_smallest_if_min_is_more_than_max in 10ms
ok 12 test_error_result_for_largest_if_min_is_more_than_max in 9ms
ok 13 test_smallest_product_does_not_use_the_smallest_factor in 5399ms
ok 14 test_error_result_for_first_param in 9ms
```

**Optimized (`work/R05-T005/fast.sh`, `exit 0`):**
```text
1..14
ok 1 test_find_the_smallest_palindrome_from_single_digit_factors in 12ms
ok 2 test_find_the_largest_palindrome_from_single_digit_factors in 13ms
ok 3 test_find_the_smallest_palindrome_from_double_digit_factors in 12ms
ok 4 test_find_the_largest_palindrome_from_double_digit_factors in 12ms
ok 5 test_find_the_smallest_palindrome_from_triple_digit_factors in 22ms
ok 6 test_find_the_largest_palindrome_from_triple_digit_factors in 44ms
ok 7 test_find_the_smallest_palindrome_from_four_digit_factors in 102ms
ok 8 test_find_the_largest_palindrome_from_four_digit_factors in 61ms
ok 9 test_empty_result_for_smallest_if_no_palindrome_in_the_range in 9ms
ok 10 test_empty_result_for_largest_if_no_palindrome_in_the_range in 10ms
ok 11 test_error_result_for_smallest_if_min_is_more_than_max in 10ms
ok 12 test_error_result_for_largest_if_min_is_more_than_max in 11ms
ok 13 test_smallest_product_does_not_use_the_smallest_factor in 582ms
ok 14 test_error_result_for_first_param in 10ms
```

---

## 6. Final Verification After Replacing `.meta/example.sh` (with explicit `return 0` in `is_palindrome`)

- **File Identity:** `diff -u work/R05-T005/fast.sh exercises/practice/palindrome-products/.meta/example.sh` → **exit `0`** (identical).
- **ShellCheck (`-o all`):**
  - `/opt/homebrew/bin/shellcheck -o all work/R05-T005/fast.sh` → **exit `0`**
  - `/opt/homebrew/bin/shellcheck -o all exercises/practice/palindrome-products/.meta/example.sh` → **exit `0`** (zero `# shellcheck disable=` directives).
- **Configlet Lint:** `./bin/configlet lint` → **exit `0`**.
- **Git Whitespace Check:** `git diff --check` → **exit `0`**.
- **Post-Edit Hyperfine (`--warmup 1 --runs 3`, `work/R05-T005/fast.sh` vs original `.meta/example.sh`):**
  - `largest 1000 9999`: Original `9.053 s ± 0.116 s` (`8.930 … 9.160 s`) vs `fast.sh` **`0.056 s ± 0.002 s`** (`0.053 … 0.058 s`, `6.7 MiB`) → **`161.7x faster` (`-99.4%`)**, exit `0`.
  - `smallest 3215 4000`: Original `5.767 s ± 0.172 s` (`5.582 … 5.921 s`) vs `fast.sh` **`0.628 s ± 0.006 s`** (`0.621 … 0.633 s`, `6.8 MiB`) → **`9.2x faster` (`-89.1%`)**, exit `0`.
- **Post-Edit Bats (`BATS_RUN_SKIPPED=true bats --timing palindrome_products.bats` on new `.meta/example.sh` scratch copy, `14/14` pass, `exit 0`):**
```text
1..14
ok 1 test_find_the_smallest_palindrome_from_single_digit_factors in 11ms
ok 2 test_find_the_largest_palindrome_from_single_digit_factors in 14ms
ok 3 test_find_the_smallest_palindrome_from_double_digit_factors in 12ms
ok 4 test_find_the_largest_palindrome_from_double_digit_factors in 11ms
ok 5 test_find_the_smallest_palindrome_from_triple_digit_factors in 22ms
ok 6 test_find_the_largest_palindrome_from_triple_digit_factors in 45ms
ok 7 test_find_the_smallest_palindrome_from_four_digit_factors in 104ms
ok 8 test_find_the_largest_palindrome_from_four_digit_factors in 63ms
ok 9 test_empty_result_for_smallest_if_no_palindrome_in_the_range in 9ms
ok 10 test_empty_result_for_largest_if_no_palindrome_in_the_range in 9ms
ok 11 test_error_result_for_smallest_if_min_is_more_than_max in 9ms
ok 12 test_error_result_for_largest_if_min_is_more_than_max in 10ms
ok 13 test_smallest_product_does_not_use_the_smallest_factor in 607ms
ok 14 test_error_result_for_first_param in 10ms
```
  Summed test time: `936 ms` (vs `14922 ms` original — **`15.9x faster`** overall).

### Behavioural Scope & Instructor Review Flag

- Behavioural equivalence with the original `.meta/example.sh` is **verified across all 14 canonical/track tests and tested positive-integer ranges (`min >= 1`)**, as well as `no args`, `2 args`, `4 args`, invalid operation names, and `smallest 1 b`.
- **Do not claim complete behavioural equivalence outside the tested positive-integer domain.** Three categories outside the canonical specification differ and are flagged for instructor review:
  1. **Zero bounds (`smallest 0 0`, `largest 0 0`, `smallest 0 5`):** Original `.meta/example.sh` crashes in `factors()` with `n / i : division by 0` on stderr and empty stdout; the new solution returns `0: [0, 0]` / `0: [0, 0] ... [0, 5]` cleanly.
  2. **Negative factor ranges (`smallest -9 -1`, `largest -9 -1`, `smallest -5 5`, `largest -5 5`):** Original `.meta/example.sh` sets `start = min ** 2` and `end = max ** 2` and misses negative-product / zero-product results; the new solution disables pruning when `min < 0` and returns the valid palindrome products.
  3. **Malformed / missing single-bound inputs (`smallest`, `smallest a b`, `smallest a 9`):** Bash `local -i` coerces unset/non-numeric strings to `0`, reducing to the same `0`-bound difference above.
- **Unchanged Files:** `palindrome_products.bats`, `palindrome_products.sh`, `.meta/config.json`, `.meta/tests.toml`, and unrelated working-tree changes remain untouched.
- **Pending:** Commit on `R05-T005`, then run the official exercise validator (`bin/validate_one_exercise exercises/practice/palindrome-products`) as instructed in Issue #5.
