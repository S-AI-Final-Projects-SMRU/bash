# Bash-Specific Instructions

## Command-Line Interface

Invoke your script with three arguments:

```bash
bash matrix.sh <row|column> <matrix_string> <index>
```

- First argument: `row` or `column`.
- Second argument: a single string containing the matrix, with rows separated by
  newlines and numbers within a row separated by spaces.
- Third argument: a 1-based positive integer index.

Print the extracted row or column as space-separated numbers on stdout.

### Examples

```bash
bash matrix.sh row $'1 2\n3 4' 2
# Output: 3 4

bash matrix.sh column $'1 2 3\n4 5 6\n7 8 9' 3
# Output: 3 6 9
```
