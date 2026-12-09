# R05-T007: Write `instructions.append.md` for `'grains'`

## 1. Existing `instructions.append.md` Conventions Checked
- `exercises/practice/darts/.docs/instructions.append.md`: starts with `# Dummy header`, followed by a `##` topic heading and concise Bash-specific guidance.
- `exercises/practice/list-ops/.docs/instructions.append.md`: starts with `# Dummy header`, followed by `##` / `###` headings and short verified Bash code blocks.

---

## 2. Verified Hint Examples (Executed on Bash 5.3.20)
All examples in `exercises/practice/grains/.docs/instructions.append.md` were executed with `/opt/homebrew/bin/bash` (`GNU bash, version 5.3.20(1)-release`):

| Hint | Command Executed | Actual Output |
| :--- | :--- | :--- |
| Hint 1 (Arithmetic expansion) | `n=4; echo $(( 2 + 3 * n ))` | `14` |
| Hint 2 (Exponentiation) | `echo $(( 2 ** 3 ))` | `8` |
| Hint 2 (Bit shifting) | `echo $(( 1 << 3 ))` | `8` |
| Hint 3 (64-bit signed limit) | `echo $(( 2 ** 62 ))` | `4611686018427387904` |
| Hint 3 (Max signed 64-bit) | `echo $(( (1 << 62) + ((1 << 62) - 1) ))` | `9223372036854775807` |
| Hint 4 (Square 64 overflow) | `echo $(( 2 ** 63 ))` | `-9223372036854775808` |
| Hint 4 (Board total overflow) | `echo $(( (1 << 63) + ((1 << 63) - 1) ))` | `-1` |
| Hint 5 (Binary base `2#`) | `echo $(( 2#1010 ))` | `10` |
| Hint 5 (Hexadecimal base `16#`) | `echo $(( 16#A ))` | `10` |

GNU Bash Manual links verified (`HTTP 200`):
- `https://www.gnu.org/software/bash/manual/html_node/Shell-Arithmetic.html`
- `https://www.gnu.org/software/bash/manual/html_node/Bash-Builtins.html`

---

## 3. Private Solution Verification (`bats`)
Tested `work/R05-T007/grains.sh` (kept private/unstaged) using a temporary copy of `exercises/practice/grains/` in `/tmp` so `exercises/practice/grains/grains.sh` was never overwritten:

```text
1..11
ok 1 test_returns_the_number_of_grains_on_the_square_grains_on_square_1
ok 2 test_returns_the_number_of_grains_on_the_square_grains_on_square_2
ok 3 test_returns_the_number_of_grains_on_the_square_grains_on_square_3
ok 4 test_returns_the_number_of_grains_on_the_square_grains_on_square_4
ok 5 test_returns_the_number_of_grains_on_the_square_grains_on_square_16
ok 6 test_returns_the_number_of_grains_on_the_square_grains_on_square_32
ok 7 test_returns_the_number_of_grains_on_the_square_grains_on_square_64
ok 8 test_returns_the_number_of_grains_on_the_square_square_0_is_invalid
ok 9 test_returns_the_number_of_grains_on_the_square_negative_square_is_invalid
ok 10 test_returns_the_number_of_grains_on_the_square_square_greater_than_64_is_invalid
ok 11 test_returns_the_total_number_of_grains_on_the_board
```

Additional validation edge cases tested with `/opt/homebrew/bin/bash`:
- Input `08` (leading zero / octal check): `128`
- Input `99999999999999999999999999` (overflow guard): `Error: invalid input` (exit `1`)

---

## 4. Linter Results

### `bin/configlet lint`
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

### `markdownlint-cli2`
```text
markdownlint-cli2 v0.24.2 (markdownlint v0.42.2)
Finding: exercises/practice/grains/.docs/instructions.append.md
Linting: 1 file
Summary: 0 issues in 0 files
```

---

## 5. Environment Note
- Verified locally on `Darwin` (`arm64`) using Homebrew **GNU Bash 5.3.20(1)-release** (`/opt/homebrew/bin/bash`).
- Linux container/VM (`docker`) was not available locally; if required by CI, run final validation in GitHub Codespaces or Ubuntu Linux with Bash 5.
