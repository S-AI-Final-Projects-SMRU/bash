# Evidence — Issue #9 (`R05-T009`): Make the validator preserve uncommitted work

> [!IMPORTANT]
> **Instructor Review Notice:** This is an **evidence-only submission**. No source-code change is recommended because the `git checkout` data-loss bug described in Issue #9 was already resolved in `main` (`c4941b3`) by upstream commit `9a76fab`. Accepting an evidence-only submission for `R05-T009` requires instructor approval.

---

## 1. Original Issue Requirements (Issue #9)

- **Repository:** `https://github.com/S-AI-Final-Projects-SMRU/bash` (`main` at `c4941b3105923bfb5b7649a42ec38fd88daf5e89`)
- **Goal:** Prevent `bin/validate_one_exercise` from overwriting the exercise stub in-place and restoring it via `git checkout` (which destroys uncommitted learner edits), using `exercises/practice/hello-world` as the test case.
- **Required Checks:**
  1. Read and document `bin/validate_one_exercise`, `bin/validate_exercises`, `bin/generate_tests`, `.github/scripts/ci`, and `.github/scripts/pr`.
  2. Verify uncommitted work in `hello_world.sh` is preserved (before/after `git diff`), temp files are removed afterwards, and failing tests exit non-zero.
  3. Pass `shellcheck bin/validate_one_exercise bin/validate_exercises .github/scripts/ci` and `bin/validate_exercises` across the whole track.

---

## 2. Tooling Scripts: Responsibilities & Relationships

1. **`bin/validate_one_exercise` (`[-h] [-D] path/to/exercise`):**
   - Validates a single exercise. Uses `set -o errexit` and `set -o nounset`.
   - Reads `.meta/config.json` with `jq` to locate `stub` (`.files.solution[0]`), `tests` (`.files.test[0]`), `solution` (`.files.example[0] // .files.exemplar[0]`), and `editor_files` (`.files.editor[]?`).
   - For practice exercises other than `hello-world`, checks that `tests` contains exactly one commented-out skip directive (`[[ $BATS_RUN_SKIPPED == "true" ]] || skip`) using GNU `grep -cP` (`ggrep` if present, else `grep`).
   - Creates an isolated temp directory `dir=$(mktemp -d)` with `trap cleanup EXIT` (`rm -rf "$dir"`), copies `${solution}` to `${dir}/${stub}`, plus tests, `bats-*.bash`, `editor_files`, and `.meta/config.json`.
   - Runs either local `BATS_RUN_SKIPPED=true bats "${tests}"` or Docker `exercism/bash-test-runner` (`-D`), checking `jq -e '.status == "pass"' ./results.json` and propagating non-zero exit status on failure.
2. **`bin/validate_exercises` (`[-h] [-D]`):**
   - Iterates over all `exercises/*/*` directories and calls `bin/validate_one_exercise "${opts[@]}" "$exercise"` under `set -o errexit -o nounset`. Stops and exits non-zero on the first failing exercise.
3. **`bin/generate_tests` (`[--pull] [exercises...]`):**
   - Python 3 + Jinja2 generator that reads `problem-specifications` `canonical-data.json`, `.meta/tests.toml`, and `.meta/template.j2` to regenerate `<exercise>.bats`. Skips writing if only `# generated on ...` differs; exits non-zero on missing specs/exercises or template errors.
4. **`.github/scripts/ci`:**
   - Track-wide CI entrypoint that invokes `bin/validate_exercises` and propagates its exit code.
5. **`.github/scripts/pr` (`<changed_files...>`):**
   - PR-scoped validator requiring Bash 4+ (`exit 4` otherwise). Extracts unique `exercises/(practice|concept)/<slug>` directories from changed file paths using `declare -A seen`, runs `bin/validate_one_exercise "$dir"` on each, sets `status=1` if any fail, and exits `$status`.

---

## 3. Historical Investigation (`9a76fab~1` vs `9a76fab`)

`git show 9a76fab -- bin/validate_one_exercise`:
- **Commit:** `9a76fab028df4f46037c0f76c8acee6515738b7e` (*"Copy the validate script from the jq track. (#953)"*, author: Glenn Jackman)
- **Parent (`9a76fab~1`):** Overwrote `${stub}` directly in the repository (`cp "${solution}" "${stub}"`) and registered `cleanup() { git checkout "${stub}"; }; trap cleanup EXIT`.
- **Upstream Fix (`9a76fab`):** Replaced in-place overwriting and `git checkout "${stub}"` with `dir=$(mktemp -d)` and `cleanup() { rm -rf "$dir"; }`.

---

## 4. Reproduction of the Historical `git checkout` Data-Loss Bug (Disposable `/tmp` Clone of `9a76fab~1`)

- **Setup:** Cloned repo into `/tmp`, checked out `9a76fab~1`, and appended `# uncommitted work` to `exercises/practice/hello-world/hello_world.sh`.
- **Before `bin/validate_one_exercise` (`git diff`):**
```diff
diff --git a/exercises/practice/hello-world/hello_world.sh b/exercises/practice/hello-world/hello_world.sh
index 5f126f0..3c880cd 100644
--- a/exercises/practice/hello-world/hello_world.sh
+++ b/exercises/practice/hello-world/hello_world.sh
@@ -1,3 +1,4 @@
 #!/usr/bin/env bash
 
 echo "Goodbye, Mars!"
+# uncommitted work
```
- **Validator Output:**
```text
Processing hello-world
1..1
ok 1 test_say_hi
Updated 1 path from the index
EXIT=0
```
- **After `bin/validate_one_exercise` (`git diff`):** *(empty — the uncommitted edit was permanently wiped by `git checkout`)*

---

## 5. Why Current Temporary-Directory Isolation Protects Learner Files

In `main` (`c4941b3`), `bin/validate_one_exercise` lines 70–84 create `dir=$(mktemp -d)`, copy `${solution}` into `${dir}/${stub}`, and `cd "${dir}"` before running Bats or Docker. The working-tree stub file in the repository is never opened for writing and `git checkout` is never invoked, so unstaged, staged, and mixed edits in the learner's working tree remain untouched.

---

## 6. Preservation Experiments (Isolated `/tmp` Scratch Clone of `main`)

Executed in a disposable `/tmp` clone (`TMPDIR="$tmp_work"`) without touching the workspace's `hello_world.sh`:

| Case | Scenario | Output | `git diff` (unstaged) | `git diff --cached` (staged) | Byte Compare (`cmp -s`) | Exit Status | Temp Dirs (`before -> after`) |
| :---: | :--- | :--- | :--- | :--- | :---: | :---: | :---: |
| 1 | Clean stub + passing example | `ok 1 test_say_hi` | `PRESERVED` | `PRESERVED` | `OK` | `0` | `1 -> 1` |
| 2 | Unstaged edit (`# unstaged edit`) + passing example | `ok 1 test_say_hi` | `PRESERVED` | `PRESERVED` | `OK` | `0` | `1 -> 1` |
| 3 | Staged edit (`# staged edit`) + passing example | `ok 1 test_say_hi` | `PRESERVED` | `PRESERVED` | `OK` | `0` | `1 -> 1` |
| 4 | Both staged & unstaged edits + passing example | `ok 1 test_say_hi` | `PRESERVED` | `PRESERVED` | `OK` | `0` | `1 -> 1` |
| 5 | Failing reference solution (`echo 'Wrong!'`) + mixed stub | `not ok 1 test_say_hi` | `PRESERVED` | `PRESERVED` | `OK` | `1` | `1 -> 1` |

---

## 7. Temporary-Directory Cleanup Verification

Across all 5 preservation experiments (including Case 5 where Bats failed and exited `1`), `find "$tmp_work" -maxdepth 1 -name 'tmp.*' | wc -l` remained `1 -> 1` (zero leaked validator temp directories).

---

## 8. `mktemp` and Copy-Failure Experiments

1. **Simulated `mktemp` failure** (prepended failing `mktemp` returning `1` to `PATH`):
   - Output: `Processing hello-world`
   - Exit status: `1` (Bash assigned `dir=""` on failed command substitution before `errexit` triggered `cleanup()`, so `rm -rf ""` exited `0` without an unbound-variable error).
2. **`cp` failure** (removed `bats-*.bash` in disposable scratch clone):
   - Output: `Processing hello-world` / `cp: bats-*.bash: No such file or directory`
   - Exit status: `1`, `leftover_tmp=0` (`cleanup()` removed the created temp directory).

---

## 9. Combined ShellCheck & Hello World Validator Results

Command:
```bash
/opt/homebrew/bin/shellcheck bin/validate_one_exercise bin/validate_exercises .github/scripts/ci && PATH="/opt/homebrew/opt/grep/libexec/gnubin:/opt/homebrew/bin:$PATH" /opt/homebrew/bin/bash ./bin/validate_one_exercise exercises/practice/hello-world
```
- **Output:**
```text
Processing hello-world
1..1
ok 1 test_say_hi
```
- **Exit status:** `0`

---

## 10–11. Full-Track Validation (`bin/validate_exercises`) & Tool Versions

### Environment & Tool Versions
- **Bash:** `GNU bash, version 5.3.20(1)-release (aarch64-apple-darwin27.0.0)`
- **Bats:** `Bats 1.14.0`
- **ShellCheck:** `0.12.0`
- **jq:** `jq-1.7.1-apple`
- **Configlet:** `configlet 4.0.3`
- **GNU `paste`:** `paste (GNU coreutils) 9.12`
- **GNU `grep`:** `grep (GNU grep) 3.12`

### Run 1: Default macOS `paste` (without GNU Coreutils in `PATH`)
```bash
PATH="/opt/homebrew/opt/grep/libexec/gnubin:/opt/homebrew/bin:$PATH" /opt/homebrew/bin/bash ./bin/validate_exercises
```
- **Result:** `shopping` (4/4) and `acronym` (10/10) passed; failed on `affine-cipher` (`not ok 1..8`) with `usage: paste [-s] [-d delimiters] file ...` (**exit status `1`**).
- **Diagnosis:** Platform-specific macOS BSD `paste` incompatibility in `affine-cipher/.meta/example.sh`, not a validator defect.

### Run 2: With GNU Coreutils + GNU `grep` + Bash 5.3.20
```bash
PATH="/opt/homebrew/opt/coreutils/libexec/gnubin:/opt/homebrew/opt/grep/libexec/gnubin:/opt/homebrew/bin:$PATH" /opt/homebrew/bin/bash ./bin/validate_exercises
```
- **Result:** **Exit status `0`** — all **101** exercises (`shopping` through `yacht`) validated and passed (`processing_count: 101`, `not_ok_count: 0`).
  - First 5: `Processing shopping`, `Processing acronym`, `Processing affine-cipher`, `Processing all-your-base`, `Processing allergies`
  - Last 5: `Processing two-fer`, `Processing variable-length-quantity`, `Processing word-count`, `Processing wordy`, `Processing yacht` (`1..29`, `ok 1..29`)

---

## 12. Configlet Lint Results

Command:
```bash
./bin/configlet lint
```
- **Result:** `Basic linting finished successfully` (**exit status `0`**).

---

## 13–14. Conclusion, Recommendation & Instructor Approval

- **No source-code change is recommended:** Upstream commit `9a76fab` already replaced `git checkout` with `mktemp -d` isolation in `main` (`c4941b3`). Replacing `mktemp -d` isolation with an in-place overwrite-and-restore temp-file approach would be a step backward, and no remaining validator failure was reproduced.
- **Instructor Approval:** The instructor explicitly approved an evidence-only PR for `R05-T009`:
  > "Raise a separate PR with only evidence.md. Don't change the validator. In the PR, mention commit 9a76fab, and include the exact command and output showing all 101 exercises pass."
