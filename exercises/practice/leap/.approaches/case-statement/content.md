# Case statement

```bash
[[ $# -eq 1 && $1 =~ ^[0-9]+$ ]] || { echo "Usage: leap.sh <year>"; exit 1; }
year=$(( 10#$1 ))
case "$(( year % 4 )):$(( year % 100 )):$(( year % 400 ))" in
    0:0:0) echo true ;;
    0:0:*) echo false ;;
    0:*)   echo true ;;
    *)     echo false ;;
esac
```

First, the script verifies that exactly one non-negative integer argument was
passed, and `10#$1` forces base-10 conversion so leading zeros are never parsed
as octal.

The [case conditional construct][conditional-constructs] matches a string
against a sequence of glob patterns from top to bottom and runs only the first
matching branch.

Here, we compute the three remainders using
[arithmetic expansion][shell-arithmetic] (`$(( ... ))`) and join them with
colons into a single string `"<mod 4>:<mod 100>:<mod 400>"`:

1. `0:0:0` — divisible by `4`, `100`, and `400` → leap year (`true`).
2. `0:0:*` — divisible by `4` and `100`, but not `400` → common year (`false`).
3. `0:*` — divisible by `4`, but not `100` → leap year (`true`).
4. `*` — not divisible by `4` → common year (`false`).

| year | `year % 4` | `year % 100` | `year % 400` | pattern matched | result |
| ---- | ---------- | ------------ | ------------ | --------------- | ------ |
| 2020 | 0          | 20           | 20           | `0:*`           | true   |
| 2019 | 3          | 19           | 19           | `*`             | false  |
| 2000 | 0          | 0            | 0            | `0:0:0`         | true   |
| 1900 | 0          | 0            | 300          | `0:0:*`         | false  |

Because `case` evaluates patterns in order, placing the most specific pattern
(`0:0:0`) before `0:0:*` and `0:*` is essential. This makes the decision table
easy to read at a glance, though unlike short-circuit Boolean operators
(`&&` / `||`), all three modulo operations are computed up front.

~~~~exercism/note
In `case`, `*` is a wildcard glob pattern that matches any characters (similar
to filename globbing).
Each branch ends with `;;`, which tells Bash to exit the `case` block after
running that branch.

See [the Conditional Constructs section][conditional-constructs] in the Bash
manual.
~~~~

[conditional-constructs]: https://www.gnu.org/software/bash/manual/bash.html#Conditional-Constructs
[shell-arithmetic]: https://www.gnu.org/software/bash/manual/bash.html#Shell-Arithmetic
