# R05-T006: Document Ways to Solve `'leap'`

## 1. New Approach Added (`case-statement`)
- **UUID (generated via `./bin/configlet uuid`):** `b9bfce9f-243e-443a-96a4-1d14cbdd94e0`
- **Registered in:** `exercises/practice/leap/.approaches/config.json`
- **Approach files:**
  - `exercises/practice/leap/.approaches/case-statement/snippet.txt` (8 lines, complete standalone solution using `case "$(( year % 4 )):$(( year % 100 )):$(( year % 400 ))"`)
  - `exercises/practice/leap/.approaches/case-statement/content.md` (explains CLI validation, `10#$1` base-10 conversion, pattern order, and truth table)
- **Introduction updated:** `exercises/practice/leap/.approaches/introduction.md` (shows core `case` logic, comparison bullet, and link)

---

## 2. Existing Approach Fixes
- Added CLI argument validation (`[[ $# -eq 1 && $1 =~ ^[0-9]+$ ]] || { echo "Usage: leap.sh <year>"; exit 1; }`) to `boolean-chain/snippet.txt`, `ternary-operator/snippet.txt`, and `external-tools/snippet.txt` so every approach is a complete solution passing invalid-input tests (tests 10–13) while staying within `configlet`'s 8-line `snippet.txt` limit.
- Added `10#$1` base-10 conversion to `boolean-chain/snippet.txt`, `ternary-operator/snippet.txt`, and `case-statement/snippet.txt` to prevent octal interpretation of leading zeros.
- Updated `boolean-chain/content.md`, `ternary-operator/content.md`, and `external-tools/content.md` to match their `snippet.txt` files and explain the validation / decimal conversion.

---

## 3. Testing Methodology
- `work/R05-T006/check_snippets.sh` copies `exercises/practice/leap/` into a temporary `/tmp/leap-check.XXXXXX` directory (preserving original `leap.sh` and `leap.bats`).
- For each approach slug in `exercises/practice/leap/.approaches/config.json`, it prepends `#!/usr/bin/env bash` + `<slug>/snippet.txt` into the temporary `leap.sh` and runs `BATS_RUN_SKIPPED=true bats leap.bats` (all 13 tests).

---

## 4. Actual Validation Results

### `work/R05-T006/check_snippets.sh`
- **Environment:** macOS (`Darwin arm64`), Homebrew **GNU Bash 5.3.20(1)-release** (`/opt/homebrew/bin/bash`), and Homebrew **GNU Coreutils** (`/opt/homebrew/opt/coreutils/libexec/gnubin` prepended to `PATH` so `date` provides GNU `date -d`). *(Not tested on Linux directly.)*
- **Command:**
  ```bash
  PATH="/opt/homebrew/opt/coreutils/libexec/gnubin:$PATH" /opt/homebrew/bin/bash work/R05-T006/check_snippets.sh
  ```

| Approach | Result | Notes |
| :--- | :---: | :--- |
| `boolean-chain` | **13 / 13 passed** | All valid-year and invalid-input tests pass |
| `ternary-operator` | **13 / 13 passed** | All valid-year and invalid-input tests pass |
| `external-tools` | **13 / 13 passed** | All valid-year and invalid-input tests pass with GNU Coreutils `date` |
| `case-statement` | **13 / 13 passed** | All valid-year and invalid-input tests pass |

Total verified: **52 / 52** (`Command exited with code 0`).

### `markdownlint-cli2`
Ran `npx --yes markdownlint-cli2 "exercises/practice/leap/.approaches/**/*.md"`:
- Pre-existing repo files (`boolean-chain/content.md`, `ternary-operator/content.md`, `external-tools/content.md`, `introduction.md`) have pre-existing `MD013` (>80 chars) and `MD048` (`~~~~exercism/...` fence style required by Exercism).
- In `case-statement/content.md`, all prose lines are wrapped to `<= 80` chars (only `~~~~exercism/note` triggers `MD048`, matching the existing approaches).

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
