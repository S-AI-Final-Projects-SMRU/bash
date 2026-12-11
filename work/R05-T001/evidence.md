# R05-T001 Evidence: Resolve Unexplained Exclusions in `'hamming'`

## 1. Excluded UUIDs & `reimplements` Chains
Verified against `/Users/ayaan/practice-solution/problem-specifications/exercises/hamming/canonical-data.json`:

| Excluded UUID | Description | Input (`strand1`, `strand2`) | Old Expected Error | Full `reimplements` Chain -> Included Replacement |
| :--- | :--- | :--- | :--- | :--- |
| `919f8ef0-b767-4d1b-8516-6379d07fcb28` | `disallow first strand longer` | `("AATG", "AAA")` | `left and right strands must be of equal length` | Superseded by **`b9228bb1-465f-4141-b40f-1f99812de5a8`** (`reimplements: 919f8ef0-...`, error `strands must be of equal length`) — **included** (`test_disallow_first_strand_longer`) |
| `8a2d4ed0-ead5-4fdd-924d-27c4cf56e60e` | `disallow second strand longer` | `("ATA", "AGTG")` | `left and right strands must be of equal length` | Superseded by **`dab38838-26bb-4fff-acbe-3b0a9bfeba2d`** (`reimplements: 8a2d4ed0-...`, error `strands must be of equal length`) — **included** (`test_disallow_second_strand_longer`) |
| `5dce058b-28d4-4ca7-aa64-adfe4e17784c` | `disallow left empty strand` | `("", "G")` | `left strand must not be empty` | Reimplemented by `db92e77e-7c72-499d-8fe6-9354d2bfd504` -> superseded by **`b764d47c-83ff-4de2-ab10-6cfe4b15c0f3`** (`disallow empty first strand`, error `strands must be of equal length`) — **included** (`test_disallow_empty_first_strand`) |
| `db92e77e-7c72-499d-8fe6-9354d2bfd504` | `disallow left empty strand` | `("", "G")` | `left and right strands must be of equal length` | Reimplements `5dce058b-...`; superseded by **`b764d47c-83ff-4de2-ab10-6cfe4b15c0f3`** (`disallow empty first strand`) — **included** (`test_disallow_empty_first_strand`) |
| `38826d4b-16fb-4639-ac3e-ba027dec8b5f` | `disallow right empty strand` | `("G", "")` | `right strand must not be empty` | Reimplemented by `920cd6e3-18f4-4143-b6b8-74270bb8f8a3` -> superseded by **`9ab9262f-3521-4191-81f5-0ed184a5aa89`** (`disallow empty second strand`, error `strands must be of equal length`) — **included** (`test_disallow_empty_second_strand`) |
| `920cd6e3-18f4-4143-b6b8-74270bb8f8a3` | `disallow right empty strand` | `("G", "")` | `left and right strands must be of equal length` | Reimplements `38826d4b-...`; superseded by **`9ab9262f-3521-4191-81f5-0ed184a5aa89`** (`disallow empty second strand`) — **included** (`test_disallow_empty_second_strand`) |

---

## 2. Justification & Relationship with Bash-Specific Tests
- **Why all 6 stay excluded (`include = false` + `comment = "..."`):**
  Every excluded UUID has the exact same `(strand1, strand2)` input as its included replacement UUID, and only differs by older wording of the error message. Re-enabling `5dce058b-...` (`"left strand must not be empty"`) or `38826d4b-...` (`"right strand must not be empty"`) would duplicate coverage and fail against `.meta/example.sh`, which outputs `"left and right strands must be of equal length"`.
- **Relationship with Bash-specific tests in `hamming.bats` (from `.meta/template.j2`):**
  - `test_no_input` (0 arguments -> `Usage: hamming.sh <string1> <string2>`)
  - `test_invalid_input` (1 argument -> `Usage: hamming.sh <string1> <string2>`)
  - `test_expose_subtle_pattern_bug` (`'AAA' 'A?A'` -> `1`, guarding against unquoted glob matching in `[[ ... == ... ]]`)
  These 3 track-specific tests cover CLI argument validation and Bash pattern-matching semantics that are orthogonal to the canonical unequal-length strand cases.

---

## 3. Commands Executed & Actual Results

### Reference Solution (`example.sh`) Against `hamming.bats` (`/tmp` copy)
```text
1..12
ok 1 test_empty_strands
ok 2 test_single_letter_identical_strands
ok 3 test_single_letter_different_strands
ok 4 test_long_identical_strands
ok 5 test_long_different_strands
ok 6 test_disallow_first_strand_longer
ok 7 test_disallow_second_strand_longer
ok 8 test_disallow_empty_first_strand
ok 9 test_disallow_empty_second_strand
ok 10 test_no_input
ok 11 test_invalid_input
ok 12 test_expose_subtle_pattern_bug
```
Excluded case inputs tested directly against a scratch copy of `.meta/example.sh`:

| Excluded UUID | Input (`strand1`, `strand2`) | Canonical Expected Output | Observed Output (`example.sh`) | Exit Status |
| :--- | :--- | :--- | :--- | :---: |
| `919f8ef0-b767-4d1b-8516-6379d07fcb28` | `('AATG', 'AAA')` | `error: "left and right strands must be of equal length"` | `left and right strands must be of equal length` | `1` |
| `8a2d4ed0-ead5-4fdd-924d-27c4cf56e60e` | `('ATA', 'AGTG')` | `error: "left and right strands must be of equal length"` | `left and right strands must be of equal length` | `1` |
| `5dce058b-28d4-4ca7-aa64-adfe4e17784c` | `('', 'G')` | `error: "left strand must not be empty"` | `left and right strands must be of equal length` | `1` |
| `db92e77e-7c72-499d-8fe6-9354d2bfd504` | `('', 'G')` | `error: "left and right strands must be of equal length"` | `left and right strands must be of equal length` | `1` |
| `38826d4b-16fb-4639-ac3e-ba027dec8b5f` | `('G', '')` | `error: "right strand must not be empty"` | `left and right strands must be of equal length` | `1` |
| `920cd6e3-18f4-4143-b6b8-74270bb8f8a3` | `('G', '')` | `error: "left and right strands must be of equal length"` | `left and right strands must be of equal length` | `1` |

### `bin/generate_tests` & `hamming.bats` Verification
- Virtual environment `/tmp/r05-t001-venv` created with `jinja2 3.1.6` (`MarkupSafe 3.0.4`).
- Symlinked `~/.cache/exercism/configlet/problem-specifications` -> `/Users/ayaan/practice-solution/problem-specifications`.
- `python3 bin/generate_tests --no-pull hamming` -> exit `2` (`generate_tests: error: unrecognized arguments: --no-pull`; this script does not pull by default and uses `--pull` to opt in).
- `python3 bin/generate_tests hamming` -> exit `0` (regenerated without pulling).
- `git diff --exit-code -I '^# generated on' exercises/practice/hamming/hamming.bats` -> exit `0` (no changes to `hamming.bats`).
- `grep -c '^comment = ' exercises/practice/hamming/.meta/tests.toml` -> `6` (all six exclusion comments intact).

### `./bin/configlet lint`
```text
Basic linting finished successfully:
- config.json exists and is valid JSON
- config.json has these valid fields:
    language, slug, active, blurb, version, status, online_editor, key_features, tags
- Every concept has the required .md files
- Every concept has a valid links.json file
- Every concept has a valid .meta/config.json file
- Every concept exercise has the required .md files
- Every concept exercise has a valid .meta/config.json file
- Every practice exercise has the required .md files
- Every practice exercise has a valid .meta/config.json file
- Every approach and article is valid
- Required track docs are present
- Required shared exercise docs are present
```

---

## 4. Files Changed
- `exercises/practice/hamming/.meta/tests.toml` — Added `comment = "..."` keys to all 6 `include = false` entries explaining their `reimplements` chains and relation to `hamming.bats`.
- `work/R05-T001/implementation_plan_R05_T001.md` — Implementation plan for Issue #1.
- `work/R05-T001/evidence.md` — Investigation findings, UUID chains, and validation outputs.

---

## 5. Final Validator Run (`bin/validate_one_exercise`)
- **Resolved environment blockers (previous runs):**
  - Running `./bin/validate_one_exercise exercises/practice/hamming` under macOS default `/bin/bash` (`3.2.57`) previously failed at line 52 (`readarray: command not found`).
  - Running with Homebrew Bash `5.3.20` previously exited `1` (`GNU grep is required for -P option: install it with homebrew`).
- **Resolved by:** Installing Homebrew GNU grep (`brew install grep` -> `grep (GNU grep) 3.12`) and prepending `/opt/homebrew/opt/grep/libexec/gnubin:/opt/homebrew/bin` to `PATH`.
- **Latest command executed:**
  ```bash
  PATH="/opt/homebrew/opt/grep/libexec/gnubin:/opt/homebrew/bin:$PATH" /opt/homebrew/bin/bash ./bin/validate_one_exercise exercises/practice/hamming
  ```
- **Output:**
  ```text
  Processing hamming
  1..12
  ok 1 test_empty_strands
  ok 2 test_single_letter_identical_strands
  ok 3 test_single_letter_different_strands
  ok 4 test_long_identical_strands
  ok 5 test_long_different_strands
  ok 6 test_disallow_first_strand_longer
  ok 7 test_disallow_second_strand_longer
  ok 8 test_disallow_empty_first_strand
  ok 9 test_disallow_empty_second_strand
  ok 10 test_no_input
  ok 11 test_invalid_input
  ok 12 test_expose_subtle_pattern_bug
  ```
- **Exit status:** `0` (**PASS** — `12/12` tests passed; no remaining failures).

---

## 6. PR #14 Reviewer Feedback Follow-Up
- **Updated all 6 `comment` keys in `exercises/practice/hamming/.meta/tests.toml`** to explain each case's specific relationship to `test_no_input` (0 args), `test_invalid_input` (1 arg), and `test_expose_subtle_pattern_bug` (literal pattern-character comparison), while preserving all replacement UUIDs and `reimplements` chains:
  - `919f8ef0-...` & `8a2d4ed0-...`: covered by `b9228bb1-...` / `dab38838-...` (two non-empty arguments where first/second strand is longer).
  - `5dce058b-...`, `db92e77e-...`, `38826d4b-...`, `920cd6e3-...`: covered by `b764d47c-...` / `9ab9262f-...` (an explicitly supplied empty first/second strand still counts as a 2-argument call).
- **`--no-pull` investigation in `bin/generate_tests`:**
  - `argparser()` (lines 190–203) only defines `--pull` (`action="store_true"`), so pulling is disabled by default (`args.pull` is `False` unless `--pull` is explicitly passed).
  - `--no-pull` is not defined in `argparser()`, causing `generate_tests: error: unrecognized arguments: --no-pull` (exit `2`).
  - `/tmp/r05-t001-venv/bin/python3 bin/generate_tests --help` confirms only `[-h] [--pull] [exercises ...]` are supported (exit `0`).
- **Re-validation after comment updates:**
  - `/tmp/r05-t001-venv/bin/python3 bin/generate_tests hamming` -> exit `0`
  - `git diff --exit-code -I '^# generated on' exercises/practice/hamming/hamming.bats` -> exit `0`
  - `grep -c '^comment = ' exercises/practice/hamming/.meta/tests.toml` -> `6`
  - `./bin/configlet lint` -> exit `0` (`Basic linting finished successfully`)
- **Post-feedback official exercise validator (`bin/validate_one_exercise`):**
  ```bash
  PATH="/opt/homebrew/opt/grep/libexec/gnubin:/opt/homebrew/bin:$PATH" /opt/homebrew/bin/bash ./bin/validate_one_exercise exercises/practice/hamming
  ```
  ```text
  Processing hamming
  1..12
  ok 1 test_empty_strands
  ok 2 test_single_letter_identical_strands
  ok 3 test_single_letter_different_strands
  ok 4 test_long_identical_strands
  ok 5 test_long_different_strands
  ok 6 test_disallow_first_strand_longer
  ok 7 test_disallow_second_strand_longer
  ok 8 test_disallow_empty_first_strand
  ok 9 test_disallow_empty_second_strand
  ok 10 test_no_input
  ok 11 test_invalid_input
  ok 12 test_expose_subtle_pattern_bug
  ```
  Exit status: `0` (**PASS** — `12/12` passed without skips).
