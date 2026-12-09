# Dummy header

## Integer Math in Bash

Bash does not require external tools for basic integer calculations, but its
built-in arithmetic has a 64-bit signed limit that matters for the largest
squares on the chessboard.

### Hint 1: Use Arithmetic Expansion

In Bash, integer math is written inside `$(( ... ))`. Variables used inside
`$(( ... ))` do not need a `$` prefix, and standard operator precedence applies:

```bash
n=4
echo $(( 2 + 3 * n ))
# => 14
```

Read more in [Shell Arithmetic][bash-arithmetic] in the GNU Bash Manual.

### Hint 2: Exponentiation and Bit Shifting

To compute powers of `2`, Bash supports both exponentiation (`**`) and left
bit shifting (`<<`), where `1 << k` equals `2^k`:

```bash
echo $(( 2 ** 3 ))
# => 8

echo $(( 1 << 3 ))
# => 8
```

See the operator list in [Shell Arithmetic][bash-arithmetic] in the GNU Bash
Manual.

### Hint 3: Know the Signed 64-bit Integer Limit

Bash evaluates `$(( ... ))` using **signed 64-bit integers**. The largest
positive number a signed 64-bit integer can hold is `2^63 - 1`
(`9223372036854775807`):

```bash
echo $(( 2 ** 62 ))
# => 4611686018427387904

echo $(( (1 << 62) + ((1 << 62) - 1) ))
# => 9223372036854775807
```

Check [Shell Arithmetic][bash-arithmetic] in the GNU Bash Manual for fixed-width
integer evaluation details.

### Hint 4: Watch Out for Integer Overflow on Square 64 and the Total

Square 64 has `2^63` grains (`9223372036854775808`), and the full board total is
`2^64 - 1` (`18446744073709551615`). Both exceed `2^63 - 1`, so `$(( ... ))`
wraps around into negative numbers:

```bash
echo $(( 2 ** 63 ))
# => -9223372036854775808

echo $(( (1 << 63) + ((1 << 63) - 1) ))
# => -1
```

Learn why fixed-width arithmetic wraps in [Shell Arithmetic][bash-arithmetic] in
the GNU Bash Manual.

### Hint 5: Same Bit Pattern, Different Representations

Bash arithmetic uses fixed-width integers. The same numerical value can
be represented using different number bases, such as binary (`2#...`)
or hexadecimal (`16#...`):

```bash
echo $(( 2#1010 ))
# => 10

echo $(( 16#A ))
# => 10
```

When a 64-bit calculation wraps into negative numbers in `$(( ... ))`, the
underlying bit pattern is still intact — only its interpretation changes.
Explore Bash's built-in output formatting options to see how you can display a
64-bit integer using a different numerical interpretation. See
[Bash Builtins][bash-builtins] and [Shell Arithmetic][bash-arithmetic] in the
GNU Bash Manual for details.

[bash-arithmetic]: https://www.gnu.org/software/bash/manual/html_node/Shell-Arithmetic.html
[bash-builtins]: https://www.gnu.org/software/bash/manual/html_node/Bash-Builtins.html
