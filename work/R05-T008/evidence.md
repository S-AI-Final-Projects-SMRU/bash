# R05-T008: Fix `'save-the-cow'` Metadata in `config.json`

## 1. What the Issue Is
In `config.json`, the practice exercise `save-the-cow` (difficulty `4`, 10 tests, 41-line `example.sh`) was missing its `topics` list (`topics` was `null` in `jq`). Other difficulty-4 exercises in the track include `topics` so learners can see what Bash concepts an exercise covers.

**Before (`config.json`, lines 796–803):**
```json
      {
        "slug": "save-the-cow",
        "name": "Save the Cow",
        "uuid": "21b2a344-925e-427a-a2bb-69122df2ce61",
        "practices": [],
        "prerequisites": [],
        "difficulty": 4
      }
```

---

## 2. How I Solved It
1. **Inspected existing difficulty-4 exercises with `jq`** to see how `topics` are formatted and which topic names are valid in `config.json`.
2. **Compared `save-the-cow` against 3 other difficulty-4 exercises** (`diamond`, `roman-numerals`, and `kindergarten-garden`) by checking their test counts, `example.sh` line counts, and Bash features used.
3. **Analyzed `exercises/practice/save-the-cow/.meta/example.sh` (41 lines)** line-by-line to derive a justified list of valid topics based strictly on the Bash features it uses.
4. **Updated `config.json`** to add the `topics` array to `save-the-cow` only (leaving all other entries and fields unchanged).
5. **Verified the fix** using both the `jq` check and `./bin/configlet lint`.

**After (`config.json`):**
```json
      {
        "slug": "save-the-cow",
        "name": "Save the Cow",
        "uuid": "21b2a344-925e-427a-a2bb-69122df2ce61",
        "practices": [],
        "prerequisites": [],
        "difficulty": 4,
        "topics": [
          "arrays",
          "conditionals",
          "games",
          "loops",
          "regular_expressions",
          "strings",
          "text_formatting"
        ]
      }
```

---

## 3. Difficulty-4 Comparison (`jq`)

Command used:
```bash
jq -r '[.exercises.practice[] | select(.difficulty == 4) | {slug, topics}]' config.json
```

| Exercise | Difficulty | Tests (`# @test`) | `example.sh` Lines | `topics` in `config.json` | Bash Features Used |
| :--- | :---: | :---: | :---: | :--- | :--- |
| **`save-the-cow`** | 4 | **10** | **41** | `arrays`, `conditionals`, `games`, `loops`, `regular_expressions`, `strings`, `text_formatting` | `local -a` arrays, `for` & C-style `for ((...))` loops, `if/elif/else`, `[[ ... =~ ... ]]` regex, parameter expansion (`${word//?/_}`, `${word:i:1}`), `(( ... ))` arithmetic, `printf` |
| `diamond` | 4 | 5 | 90 | `loops`, `string_transformation`, `strings` | `declare -A` associative arrays, `while` & `for` loops, `{A..Z}` brace expansion, `printf` |
| `roman-numerals` | 4 | 27 | 19 | `integers`, `logic`, `loops`, `strings` | Indexed & sparse arrays, `for` & `while` loops, `(( num >= value ))` arithmetic, string concatenation (`+=`) |
| `kindergarten-garden` | 4 | 17 | 55 | `arrays`, `parsing`, `strings` | `declare -A` associative arrays, `local -n` nameref, `while` & C-style `for` loops, string slicing (`${row1#??}`, `${plot:i:1}`), here-string `<<<` |

---

## 4. Topic Justifications (`exercises/practice/save-the-cow/.meta/example.sh`)

- **`arrays`** — Line 5 (`local -a guesses=( "$@" )`) and Line 11 (`"${guesses[@]}"`).
- **`conditionals`** — Lines 12–18 and 20–35 (`if` / `elif` / `else` branching with `[[ ... ]]` and `(( remaining_failures == 0 ))`).
- **`games`** — Lines 6–7, 12–18, 26–34 (game state transitions between `Ongoing`, `Win`, and `Lose` using `remaining_failures`).
- **`loops`** — Line 11 (`for guess in "${guesses[@]}"`) and Line 21 (`for (( i = 0; i < ${#word}; i++ ))`).
- **`regular_expressions`** — Lines 20 and 26 (`=~` regex matching: `$word =~ $guess` and `! $masked_word =~ "_"`).
- **`strings`** — Lines 8 and 21–23 (parameter expansion and substring slicing: `${word//?/_}`, `${#word}`, `${word:i:1}`, `${masked_word:0:i}${guess}${masked_word:i+1}`).
- **`text_formatting`** — Line 38 (`printf "State: %s\nMasked word: %s\nRemaining failures: %s"`).

---

## 5. Verification Outputs

### `jq` Check
```bash
jq '.exercises.practice[] | select(.slug == "save-the-cow") | (.topics | length > 0)' config.json
```
Output:
```text
true
```

### `bin/configlet lint`
```bash
./bin/configlet lint
```
Output:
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
jq -r '[.exercises.practice[] | select(.difficulty == 4) | {slug, topics}]' config.json

for slug in save-the-cow diamond roman-numerals kindergarten-garden; do
  echo "=== $slug ==="
  wc -l "exercises/practice/$slug/.meta/example.sh"
  grep -c '# @test' "exercises/practice/$slug/"*.bats
done