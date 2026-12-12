# R05-T003 Evidence: Mutation Testing on `'clock'`

## 1. Environment & Baseline
- **Branch:** `R05-T003` (created from `main` at `c4941b3`)
- **Tools:** `/opt/homebrew/bin/bash` (`5.3.20`), `/opt/homebrew/bin/bats`, `/opt/homebrew/bin/gtimeout`
- **Baseline command:** `/opt/homebrew/bin/bash work/R05-T003/run_mutants.sh`
- **Baseline result:** `baseline | status=PASS | exit=0 | total=58 | passed=58 | failed=0 | skipped=0 | failing_tests=none`

---

## 2. Phase 1 Mutation Results (8 Mutants vs. 58-Test Suite)

| Mutant | Line | Mutation | Status | Exit | Passed / Total | Failed | Failing Test(s) |
| :--- | :---: | :--- | :--- | :---: | :---: | :---: | :--- |
| `m1` | 18 | `while ((m < 0))` -> `if ((m < 0))` | **KILLED** | `1` | `55 / 58` | `3` | `test_compare_two_clocks_for_equality_clocks_with_negative_minute_that_wraps`, `..._wraps_multiple_times`, `..._negative_hours_and_minutes_that_wrap` |
| `m2` | 23 | `minutes=$(( minutes % (24 * 60)))` -> `minutes=$(( minutes ))` | **KILLED** | `1` | `53 / 58` | `5` | `test_compare_two_clocks_for_equality_clocks_with_hour_overflow`, `..._by_several_days`, `..._minute_overflow`, `..._by_several_days`, `..._full_clock_and_zeroed_clock` |
| `m3` | 50 | `while ((minutes < 0))` -> `if ((minutes < 0))` | **KILLED** | `1` | `57 / 58` | `1` | `test_subtract_minutes_subtract_more_than_two_days` |
| `m4` | 50 | Removed `while ((minutes < 0))` wrap loop | **KILLED** | `1` | `54 / 58` | `4` | `test_subtract_minutes_subtract_across_midnight`, `..._more_than_two_hours`, `..._more_than_one_day_1500_min_25_hrs`, `..._more_than_two_days` |
| `m5` | 12 | Removed `isnumeric "$1"` check | **SURVIVED** | `0` | `58 / 58` | `0` | `none` |
| `m6` | 35 | Removed `(( $# == 5 ))` check for `=` | **SURVIVED** | `0` | `58 / 58` | `0` | `none` |
| `m7` | 42 | Removed `isnumeric "$4"` delta check | **SURVIVED** | `0` | `58 / 58` | `0` | `none` |
| `m8` | 19 | `while ((h < 0))` -> `if ((h < 0))` | **KILLED** | `1` | `54 / 58` | `4` | `test_compare_two_clocks_for_equality_clocks_with_negative_hour_that_wraps`, `..._wraps_multiple_times`, `..._negative_minute_that_wraps_multiple_times`, `..._negative_hours_and_minutes_that_wrap` |

Summary: `5` killed, `3` survived (`m5`, `m6`, `m7`).

---

## 3. Surviving Mutant Investigation
- **`m5` (missing `isnumeric "$1"` check):**
  - `clock.sh foo 10`:
    - Reference `example.sh`: `non-numeric argument` (`exit=1`)
    - `m5.sh`: `00:10` (`exit=0`) — silently treats `foo` as `0` because `test_non_numeric_args_are_errors` passes `foo bar` (so `$2`=`bar` still fails line 13).
- **`m6` (missing `(( $# == 5 ))` check for `=`):**
  - `clock.sh 0 0 = 0`:
    - Reference `example.sh`: `invalid arguments` (`exit=1`)
    - `m6.sh`: `non-numeric argument` (`exit=1`) — still rejected by `isnumeric "$5"` on empty `$5`; only error text differs.
- **`m7` (missing `isnumeric "$4"` delta check):**
  - `clock.sh 1 2 - bar`:
    - Reference `example.sh`: `non-numeric argument` (`exit=1`)
    - `m7.sh`: `01:02` (`exit=0`) — `test_non_numeric_delta_errors` passes `3delta`, which fails Bash's arithmetic parser even without `isnumeric "$4"`, whereas an alphabetic identifier `bar` evaluates to `0` in `$(( minutes - bar ))`.

---

## 4. Phase 2: Closing the `M7` Gap (`test_alphabetic_delta_errors`)
- **Why `M7` survived the original 58-test suite:**
  - `test_non_numeric_delta_errors` passes `3delta`. In Bash arithmetic (`$(( minutes - 3delta ))`), a token starting with a digit followed by letters (`3delta`) is a **syntax error** (`value too great for base`), so Bash aborts with exit `1` and stderr output even if `isnumeric "$4"` is removed.
  - In contrast, an unset alphabetic identifier such as `bar` is valid variable syntax inside `$(( ... ))` and evaluates to **`0`**, so without `isnumeric "$4"`, `clock.sh 1 2 - bar` silently succeeds with `01:02` (`exit=0`).
- **New test added to `exercises/practice/clock/.meta/template.j2` (and regenerated into `clock.bats`, now `59` tests):**
  - `test_alphabetic_delta_errors`: unsets `bar`, runs `bash clock.sh 1 2 - bar`, asserts failure and non-empty output (matching `test_non_numeric_args_are_errors` and `test_non_numeric_delta_errors`).

### Before (58-Test Suite) vs. After (59-Test Suite)
- **Baseline (`.meta/example.sh`):**
  - Before: `58/58 PASS` (`exit=0`, `0` skipped)
  - After: `59/59 PASS` (`exit=0`, `0` skipped)
- **Mutant `m7` (removed `isnumeric "$4"`):**
  - Before (58 tests): `SURVIVED` (`exit=0`, `58/58` passed)
  - After (59 tests): **`KILLED`** (`exit=1`, `58/59` passed, `1` failed: `test_alphabetic_delta_errors`)
- **Mutants `m1`, `m2`, `m3`, `m4`, `m8`:** All remain `KILLED` (`exit=1`).
- **Remaining surviving mutants (`m5`, `m6`):** Still `SURVIVED` (`59/59` passed) because only 1 new test is added per Issue #3.
- **`./bin/configlet lint`:** `Basic linting finished successfully` (`exit=0`).
- **`git diff --check -- exercises/practice/clock/`:** `exit=0`.
- **Unchanged files verified:** `exercises/practice/clock/.meta/example.sh`, `exercises/practice/clock/clock.sh`, `exercises/practice/clock/.meta/tests.toml`.

---

## 5. Final Runner & Reproducibility Verification
- **`bin/generate_tests` exit `127` & resolution:** Initial call `/tmp/r05-t001-venv/bin/python3 bin/generate_tests clock` exited `127` (`no such file or directory`) because `/tmp/r05-t001-venv` had been cleared from `/tmp`. Resolved by recreating `python3 -m venv /tmp/r05-t001-venv` and installing `jinja2`, after which `bin/generate_tests clock` exited `0`.
- **Hardened `work/R05-T003/run_mutants.sh`:**
  - Added `--original` flag using pinned baseline commit `c4941b3105923bfb5b7649a42ec38fd88daf5e89` (`58` expected tests); default tests current `clock.bats` (`59` expected tests).
  - Verifies `>= 6` mutants, `passed + failed + skipped == total == expected_tests`, separates `TIMEOUT` and `INFRASTRUCTURE_ERROR` counts, and exits `0` when no timeouts or infrastructure errors occur.
- **Original 58-test run (`/opt/homebrew/bin/bash work/R05-T003/run_mutants.sh --original`):**
  - Baseline: `58/58 PASS` (`0` skipped, `exit=0`)
  - Summary: `total_mutants=8, killed=5, survived=3, timeouts=0, infrastructure_errors=0` (`m5`, `m6`, `m7` survived) — **exit `0`**
- **Updated 59-test run (`/opt/homebrew/bin/bash work/R05-T003/run_mutants.sh`):**
  - Baseline: `59/59 PASS` (`0` skipped, `exit=0`)
  - `m7`: `KILLED` (`58/59` passed, `1` failed: `test_alphabetic_delta_errors`, `exit=1`)
  - Summary: `total_mutants=8, killed=6, survived=2, timeouts=0, infrastructure_errors=0` (`m5`, `m6` survived) — **exit `0`**

---

## 6. Post-Commit Final Validation (`fa958e5` on `R05-T003`)
- **Trailing whitespace cleanup:** Trailing whitespace inherited from `.meta/example.sh` was removed from all 8 mutant scripts (`m1.sh`–`m8.sh`); `git diff --check main..HEAD` exits `0`.
- **Combined official validator + 59-test mutation runner:**
  ```bash
  PATH="/opt/homebrew/opt/grep/libexec/gnubin:/opt/homebrew/bin:$PATH" /opt/homebrew/bin/bash ./bin/validate_one_exercise exercises/practice/clock && /opt/homebrew/bin/bash work/R05-T003/run_mutants.sh
  ```
  - `bin/validate_one_exercise exercises/practice/clock`: `59/59` passed, `0` skipped (`exit=0`)
  - `run_mutants.sh` (59-test): `baseline=PASS (59/59)`, `total_mutants=8, killed=6, survived=2 (m5, m6), timeouts=0, infrastructure_errors=0` (`m7` killed by `test_alphabetic_delta_errors`), `exit=0`
- **Original 58-test experiment (`/opt/homebrew/bin/bash work/R05-T003/run_mutants.sh --original`):**
  - `baseline=PASS (58/58, 0 skipped)`, `total_mutants=8, killed=5, survived=3 (m5, m6, m7), timeouts=0, infrastructure_errors=0`, `exit=0`
  - Confirms trailing-whitespace cleanup did not alter any mutant's behaviour.
- **`./bin/configlet lint`:** `Basic linting finished successfully` (`exit=0`).
- **Committed files (`git diff --stat main..HEAD`):** Only the 12 intended files (`template.j2`, `clock.bats`, `work/R05-T003/evidence.md`, `work/R05-T003/run_mutants.sh`, and `work/R05-T003/mutants/m1.sh`–`m8.sh`); `.meta/example.sh`, `clock.sh`, and `.meta/tests.toml` are unchanged.
