# Evidence — Issue #10 (`R05-T010`): Add the `'matrix'` Exercise to the Bash Track

## 1. Environment & Tool Versions

- **Branch:** `R05-T010` (created from `main` at `c4941b3105923bfb5b7649a42ec38fd88daf5e89`)
- **Bash:** `GNU bash, version 5.3.20(1)-release (aarch64-apple-darwin27.0.0)`
- **Bats:** `Bats 1.14.0`
- **ShellCheck:** `0.12.0`
- **Configlet:** `configlet 4.0.3`
- **Python / Jinja2:** `/tmp/matrix-venv` (Python 3.14 + `jinja2` installed for `bin/generate_tests`, cleaned up afterwards)

---

## 2. CLI Design & Reference Algorithm

- **CLI Signature:** `bash matrix.sh <row|column> <matrix_string> <index>`
  - `$1`: `row` or `column`
  - `$2`: newline-delimited matrix string (space-separated integers per row)
  - `$3`: 1-based positive integer index
  - **Stdout:** space-separated numbers (e.g., `3 4`, `3 6 9`), exit `0`.
- **Reference Implementation (`exercises/practice/matrix/.meta/example.sh`):**
  - Validates argument count (`(($# == 3))`), non-empty matrix (`[[ -n ${matrix} ]]`), positive decimal index (`[[ ${index_arg} =~ ^[1-9][0-9]*$ ]]`), and length (`((${#index_arg} <= 18)) || die "index out of range"`) **before** `local -i index=${index_arg}` to prevent both Bash arithmetic coercion of alphabetic/octal tokens (`R05-T003`) and signed 64-bit integer wrap-around (e.g., `18446744073709551617` = $2^{64} + 1$ wrapping to `1`).
  - Uses `readarray -t rows <<< "${matrix}"` to split rows and `read -r -a cols <<< ...` to tokenize numbers of any digit width cleanly.
  - For `row`, checks `index <= ${#rows[@]}` and prints `"${cols[*]}"`.
  - For `column`, iterates every row, checks `index <= ${#cols[@]}`, appends `"${cols[index - 1]}"`, and prints `"${result[*]}"`.

---

## 3. Scaffolding & Configuration

- **Commands:**
  ```bash
  XDG_CACHE_HOME="$HOME/.cache" ./bin/configlet create --practice-exercise matrix --offline
  XDG_CACHE_HOME="$HOME/.cache" ./bin/configlet sync -e matrix --offline --tests include --docs --metadata -u -y
  ```
- **Scaffolding Failures Encountered & Resolution:**
  1. Initial sandboxed `./bin/configlet create --practice-exercise matrix --offline` failed because `~/.cache/exercism/configlet/problem-specifications` is outside the workspace sandbox, and Configlet on macOS defaults to `~/Library/Caches/exercism/configlet/problem-specifications` when `XDG_CACHE_HOME` is unset.
  2. Resolved by running `XDG_CACHE_HOME="$HOME/.cache" ./bin/configlet create --practice-exercise matrix --offline` and `sync` outside the sandbox (`exit 0`).
  3. `configlet create` also reordered `"status": "wip"` in an unrelated `config.json` entry (`save-the-cow`); this unrelated diff was reverted manually.
- **`config.json` Changes:**
  - Added `matrix` (`uuid: "7b207b77-cdfe-4557-8a66-a34f1f8b84de"`, `difficulty: 3`, `topics: ["arrays", "parsing", "strings"]`) under `exercises.practice`.
  - Removed `"matrix"` from `"foregone"`.
  - Reverted an unrelated key-order diff Configlet introduced in `save-the-cow` so `config.json` only registers `matrix`.
- **Additional Track Files:**
  - Copied `exercises/practice/transpose/bats-extra.bash` to `exercises/practice/matrix/bats-extra.bash`.
  - Created `exercises/practice/matrix/.docs/instructions.append.md` documenting the CLI and examples.

---

## 4. Canonical Test Coverage & Reproducible Generation

All 8 canonical UUIDs from `problem-specifications/exercises/matrix/canonical-data.json` are included in `exercises/practice/matrix/.meta/tests.toml`:
1. `ca733dab-9d85-4065-9ef6-a880a951dafd` — `extract row from one number matrix` (unskipped by default)
2. `5c93ec93-80e1-4268-9fc2-63bc7d23385c` — `can extract row`
3. `2f1aad89-ad0f-4bd2-9919-99a8bff0305a` — `extract row where numbers have different widths`
4. `68f7f6ba-57e2-4e87-82d0-ad09889b5204` — `can extract row from non-square matrix with no corresponding column`
5. `e8c74391-c93b-4aed-8bfe-f3c9beb89ebb` — `extract column from one number matrix`
6. `7136bdbd-b3dc-48c4-a10c-8230976d3727` — `can extract column`
7. `ad64f8d7-bba6-4182-8adf-0c14de3d0eca` — `can extract column from non-square matrix with no corresponding row`
8. `9eddfa5c-8474-440e-ae0a-f018c2a0dd89` — `extract column where numbers have different widths`

`matrix.bats` was generated twice with `bin/generate_tests matrix` (`diff -u` returned `0`, `REPRODUCIBLE=YES`), using `{{ case.input.string | quote }}` to preserve multiline inputs as single `$'...\n...'` arguments.

---

## 5. Validation Results

- **Default Bats (scratch copy of `.meta/example.sh`, `exit 0`):** `1 passed, 7 skipped` (`test_extract_row_from_one_number_matrix` passed; tests 2–8 skipped).
- **`BATS_RUN_SKIPPED=true bats matrix.bats` (scratch copy, `exit 0`):** `8/8 passed, 0 skipped`.
- **Invalid CLI Checks (`exit 1` on all 8 cases):**
  - `no_args` → `usage: matrix.sh <row|column> <matrix_string> <index>` (`rc=1`)
  - `wrong_op` (`diag "1 2" 1`) → `first arg should be 'row' or 'column'` (`rc=1`)
  - `alpha_index` (`row "1 2" foo`) → `index must be a positive integer` (`rc=1`)
  - `zero_index` (`row "1 2" 0`) → `index must be a positive integer` (`rc=1`)
  - `neg_index` (`column "1 2" -1`) → `index must be a positive integer` (`rc=1`)
  - `row_oob` (`row $'1 2\n3 4' 3`) → `row index out of range` (`rc=1`)
  - `col_oob` (`column $'1 2\n3 4' 3`) → `column index out of range` (`rc=1`)
  - `empty_matrix` (`row "" 1`) → `matrix must not be empty` (`rc=1`)
  - **64-bit Overflow (`18446744073709551617`):**
    - Before fix: `row $'1 2\n3 4' 18446744073709551617` wrapped mod $2^{64}$ to `1` and output `1 2` (`rc=0`); `column` output `1 3` (`rc=0`).
    - After fix (`((${#index_arg} <= 18)) || die "index out of range"`): both `row` and `column` exit `1` with `index out of range`.
- **Re-validated Bats After Overflow Fix:**
  - Default Bats: `1 passed, 7 skipped` (`default_rc=0`)
  - `BATS_RUN_SKIPPED=true bats matrix.bats`: `8/8 passed, 0 skipped` (`all_rc=0`)
- **ShellCheck (`-o all`):** `/opt/homebrew/bin/shellcheck -o all exercises/practice/matrix/.meta/example.sh` → **exit `0`** (zero warnings, zero suppressions).
- **Markdownlint (`instructions.append.md`):** `npx --yes markdownlint-cli exercises/practice/matrix/.docs/instructions.append.md` → **exit `0`** (fixed `MD041` top-level heading and `MD013` 80-char line length).
- **Configlet Lint:** `./bin/configlet lint` → **exit `0`**.
- **Git Whitespace Check:** `git diff --check` → **exit `0`**.
- **Exercise Helper & Permissions:** `cmp -s exercises/practice/transpose/bats-extra.bash exercises/practice/matrix/bats-extra.bash` → identical; all files `-rw-r--r--` matching `transpose/`.
- **Intended Commit Files (11 total):** 9 files under `exercises/practice/matrix/` (`matrix.sh`, `matrix.bats`, `bats-extra.bash`, `.docs/instructions.md`, `.docs/instructions.append.md`, `.meta/config.json`, `.meta/example.sh`, `.meta/template.j2`, `.meta/tests.toml`), `config.json`, and `work/R05-T010/evidence.md`.
---

## 6. Post-Commit Validation (`8e96226` on `R05-T010`)

- **Committed Files (`git diff --stat main..HEAD`):** Confirmed **11** intended files on `R05-T010` (`8e96226`).
- **Official Exercise Validator:**
  ```bash
  PATH="/opt/homebrew/opt/coreutils/libexec/gnubin:/opt/homebrew/opt/grep/libexec/gnubin:/opt/homebrew/bin:$PATH" /opt/homebrew/bin/bash ./bin/validate_one_exercise exercises/practice/matrix
  ```
  - **Result:** `8/8` passed, `0` skipped (`validate_one_rc=0`).
- **Whole-Track Validation:**
  ```bash
  PATH="/opt/homebrew/opt/coreutils/libexec/gnubin:/opt/homebrew/opt/grep/libexec/gnubin:/opt/homebrew/bin:$PATH" /opt/homebrew/bin/bash ./bin/validate_exercises
  ```
  - **Result:** `102` exercises validated (including `matrix`), `0` failed tests (`validate_all_rc=0`).
- **Linters & Whitespace Checks (Post-Commit):**
  - `./bin/configlet lint` → **exit `0`**
  - `/opt/homebrew/bin/shellcheck -o all exercises/practice/matrix/.meta/example.sh` → **exit `0`**
  - `npx --yes markdownlint-cli exercises/practice/matrix/.docs/instructions.append.md` → **exit `0`**
  - `git diff --check main..HEAD` → **exit `0`**
- **Working-Tree Check:** No learner files, validator scripts, or unrelated exercises were modified by validation.
