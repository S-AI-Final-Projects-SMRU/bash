# Implementation Plan — Issue #1 (`R05-T001`): Resolve Unexplained Exclusions in `'hamming'`

## Goal Description
In `exercises/practice/hamming/.meta/tests.toml`, 6 canonical test cases are excluded (`include = false`) with no `comment` explaining why. Using `canonical-data.json` from `~/practice-solution/problem-specifications/exercises/hamming/canonical-data.json`, trace every `reimplements` chain and add a clear `comment = "..."` key for each exclusion (or re-include if any coverage is missing).

## Investigation Findings
All 6 excluded entries are superseded older versions of already-included unequal-length tests in `tests.toml` / `hamming.bats`:
1. `919f8ef0-b767-4d1b-8516-6379d07fcb28` -> reimplemented by `b9228bb1-465f-4141-b40f-1f99812de5a8` (`disallow first strand longer`, `("AATG", "AAA")`, included).
2. `8a2d4ed0-ead5-4fdd-924d-27c4cf56e60e` -> reimplemented by `dab38838-26bb-4fff-acbe-3b0a9bfeba2d` (`disallow second strand longer`, `("ATA", "AGTG")`, included).
3. `5dce058b-28d4-4ca7-aa64-adfe4e17784c` -> reimplemented by `db92e77e-7c72-499d-8fe6-9354d2bfd504` -> reimplemented by `b764d47c-83ff-4de2-ab10-6cfe4b15c0f3` (`disallow empty first strand`, `("", "G")`, included).
4. `db92e77e-7c72-499d-8fe6-9354d2bfd504` -> reimplements `5dce058b-...`, reimplemented by `b764d47c-83ff-4de2-ab10-6cfe4b15c0f3` (included).
5. `38826d4b-16fb-4639-ac3e-ba027dec8b5f` -> reimplemented by `920cd6e3-18f4-4143-b6b8-74270bb8f8a3` -> reimplemented by `9ab9262f-3521-4191-81f5-0ed184a5aa89` (`disallow empty second strand`, `("G", "")`, included).
6. `920cd6e3-18f4-4143-b6b8-74270bb8f8a3` -> reimplements `38826d4b-...`, reimplemented by `9ab9262f-3521-4191-81f5-0ed184a5aa89` (included).

None provide missing coverage, and the 3 Bash-specific tests in `hamming.bats` (`test_no_input`, `test_invalid_input`, `test_expose_subtle_pattern_bug`) cover CLI argument count and `[[ ... == ... ]]` glob quoting separately.

## Proposed Changes
- **[MODIFY] `exercises/practice/hamming/.meta/tests.toml`:** Keep `include = false` on all 6 superseded entries and add a `comment = "..."` key on each explaining the full UUID `reimplements` chain and relation to the track's own `no input`, `invalid input`, and `expose subtle pattern bug` tests.
- Leave `.meta/example.sh`, `.meta/template.j2`, and `hamming.bats` unchanged.

## Verification Plan
1. Test `.meta/example.sh` in a temporary `/tmp` copy against all 12 tests in `hamming.bats` (including the 6 excluded cases' inputs).
2. Run `python3 bin/generate_tests --no-pull hamming` (ensuring `problem-specifications` is readable by `generate_tests` without modifying `~/practice-solution/problem-specifications`).
3. Verify `git diff -I '^# generated on' exercises/practice/hamming/hamming.bats` is empty, and verify `comment` keys survive regeneration.
4. Run `bin/validate_one_exercise exercises/practice/hamming` (on a temp copy or noting `git checkout` on stub) and `./bin/configlet lint`.
