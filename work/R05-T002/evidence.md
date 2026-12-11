# R05-T002 Evidence: Create `.meta/template.j2` for `'beer-song'`

## 1. Purpose of Special Formatting Conditions in `.meta/template.j2`
To reproduce the committed `exercises/practice/beer-song/beer_song.bats` byte-for-byte (with only the header line changing from `# local version: 2.1.0.1` to `# generated on ...`):
- `name_map`: Maps 4 canonical descriptions (`last generic verse` -> `3rd_last_generic_verse`, `verse with 2 bottles` -> `2nd_last_generic_verse`, `verse with 1 bottle` -> `penultimate_verse`, `verse with 0 bottles` -> `verse_with_zero_bottles`) to the existing `@test` names.
- `if case.description == "last three verses"`: Preserves the 8-space indentation on `expected=` in test 7.
- `if case.input.takeDown >= 3`: Preserves the blank line between `expected="..."` and `run bash beer_song.sh ...` in `last_three_verses` (`takeDown == 3`) and `all_verses` (`takeDown == 100`).

---

## 2. Regenerating `beer_song.bats` (`bin/generate_tests`)
- **Command:**
  ```bash
  /tmp/r05-t001-venv/bin/python3 bin/generate_tests beer-song
  ```
- **Exit status:** `0`
- **Diff check (`git diff exercises/practice/beer-song/beer_song.bats`):**
  ```diff
  diff --git a/exercises/practice/beer-song/beer_song.bats b/exercises/practice/beer-song/beer_song.bats
  index f7be848..1d4f5bd 100644
  --- a/exercises/practice/beer-song/beer_song.bats
  +++ b/exercises/practice/beer-song/beer_song.bats
  @@ -1,7 +1,7 @@
   #!/usr/bin/env bats
   load bats-extra

  -# local version: 2.1.0.1
  +# generated on 2026-12-09T09:13:56+00:00

   @test 'first_generic_verse' {
       #[[ $BATS_RUN_SKIPPED == "true" ]] || skip
  ```

---

## 3. Bats Verification (Scratch `/tmp` Copy of `.meta/example.sh`)
- Note: Running with macOS default `/bin/bash` (`3.2.57`) failed on `example.sh` line 44 (`local: -u: invalid option`). Running with Homebrew **GNU Bash 5.3.20** (`/opt/homebrew/bin` in `PATH`) passed all 11 tests:
- **Command:**
  ```bash
  tmpdir=$(mktemp -d /tmp/beer-song-check.XXXXXX)
  cp -R exercises/practice/beer-song/. "$tmpdir/"
  cp "$tmpdir/.meta/example.sh" "$tmpdir/beer_song.sh"
  (cd "$tmpdir" && PATH="/opt/homebrew/bin:$PATH" BATS_RUN_SKIPPED=true bats beer_song.bats)
  rm -rf "$tmpdir"
  ```
- **Output (`exit 0`):**
  ```text
  1..11
  ok 1 first_generic_verse
  ok 2 3rd_last_generic_verse
  ok 3 2nd_last_generic_verse
  ok 4 penultimate_verse
  ok 5 verse_with_zero_bottles
  ok 6 first_two_verses
  ok 7 last_three_verses
  ok 8 all_verses
  ok 9 no_arguments
  ok 10 too_many_arguments
  ok 11 wrong_order_arguments
  ```

---

## 4. `./bin/configlet lint`
- **Exit status:** `0`
- **Output:**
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

## 5. Official Exercise Validator (`bin/validate_one_exercise`)
- **Command:**
  ```bash
  PATH="/opt/homebrew/opt/grep/libexec/gnubin:/opt/homebrew/bin:$PATH" /opt/homebrew/bin/bash ./bin/validate_one_exercise exercises/practice/beer-song
  ```
- **Output (`exit 0`):**
  ```text
  Processing beer-song
  1..11
  ok 1 first_generic_verse
  ok 2 3rd_last_generic_verse
  ok 3 2nd_last_generic_verse
  ok 4 penultimate_verse
  ok 5 verse_with_zero_bottles
  ok 6 first_two_verses
  ok 7 last_three_verses
  ok 8 all_verses
  ok 9 no_arguments
  ok 10 too_many_arguments
  ok 11 wrong_order_arguments
  ```
- All 11 tests passed without skips (**PASS**).
