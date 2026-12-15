# bash2amber

A transpiler that converts Bash scripts into [Amber](https://amber-lang.com) — a modern, type-safe language that compiles back to shell.

## Installation

```bash
cargo install --path .
```

## Usage

```bash
# Print Amber output to stdout
bash2amber script.sh

# Write Amber output to a file
bash2amber script.sh script.ab
```

## What It Transforms

### Variables and strings

```bash
name="World"
echo "Hello $name"
```

```amber
let name = "World"
echo("Hello {name}")
```

### Arrays and loops

```bash
groceries=("apple" "banana" "cherry")
for item in "${groceries[@]}"; do
  echo "$item"
done
```

```amber
let groceries = ["apple", "banana", "cherry"]
for item in groceries {
    echo(item)
}
```

### C-style for loops

```bash
for (( i=0; i<=5; i++ )); do
  echo "$i"
done
```

```amber
for i in 0..=5 {
    echo(i)
}
```

### Conditionals

```bash
status="200"
if [ "$status" == "200" ]; then
  echo "UP"
else
  echo "DOWN"
fi
```

```amber
let status_var = "200"
if status_var == "200" {
    echo("UP")
} else {
    echo("DOWN")
}
```

### Case statements

Case blocks are converted into if-chains.

```bash
fruit="pear"
case "$fruit" in
  apple|banana)
    echo "common"
    ;;
  pear)
    echo "pear"
    ;;
esac
```

```amber
let fruit = "pear"
if {
    fruit == "apple" or fruit == "banana" {
        echo("common")
    }
    fruit == "pear" {
        echo("pear")
    }
}
```

### Arithmetic

```bash
base=10
result=$((base + 4 / 2))
echo "$result"
```

```amber
let base = 10
let result = base + 4 / 2
echo(result)
```

### Functions

Annotate your Bash functions with `##` fundoc comments to get typed Amber output.

```bash
## (msg: Text): Text(output)
wrap() {
  local msg="$1"
  output="[${msg}]"
}
wrap "hello"
echo "$output"
```

```amber
fun wrap(msg: Text): Text {
    return "[{msg}]"
}
let output = wrap("hello")
echo(output)
```

### Ternary expressions

Simple if/else assignments are collapsed into ternary form.

```bash
mode="prod"
if [ "$mode" = "prod" ]; then
  status="live"
else
  status="test"
fi
echo "$status"
```

```amber
let mode = "prod"
let status_var = mode == "prod" then "live" else "test"
echo(status_var)
```

### Functions returning output

A function whose output is captured with `$(...)` returns the value instead,
as long as it only prints with `echo` in tail position.

```bash
max() {
  if [ "$1" -gt "$2" ]; then
    echo "$1"
  else
    echo "$2"
  fi
}
m=$(max 3 9)
echo "max is $m"
```

```amber
fun max(arg1: Int, arg2: Int): Int {
    if arg1 > arg2 {
        return arg1
    } else {
        return arg2
    }
}
let m = max(3, 9)
echo("max is {m}")
```

## Types

Bash variables only hold text, Amber variables are typed. Every variable gets
a single type for the whole script: `Int` when all of its assignments are
integers (literals or arithmetic), `[Int]` / `[Text]` for arrays and `Text`
otherwise. Values are converted where needed (`"{count}"`, `x as Int`).

## Unsupported constructs

When bash2amber encounters a construct it can't convert, it keeps the original
shell code in a command literal, so the output still compiles and behaves the
same:

```amber
trust $ original-command $
```

Amber variables are referenced from such shell code through `nameof`, which
keeps every Bash expansion intact:

```amber
let file = "archive.tar.gz"
trust $ echo "\$\{{nameof(file)}%%.*}" $
```

Conditions that Amber can't express run as a command and test its exit status:

```amber
trust $ grep -q needle haystack.txt $
if status() == 0 {
    echo("found")
}
```

Functions that are called from shell code (pipelines, conditions, background
jobs, ...) stay Bash functions.

## Known differences

- `while read -r line; do ...; done < file` becomes `for line in lines(file)`,
  which also processes a last line that has no trailing newline (Bash skips it).
- A function that returns its output strips trailing newlines from it, exactly
  like `$(...)` does, so calling it as a plain statement prints the trimmed
  value.
- `trap ... ERR` handlers never run: Amber checks the status of every command
  itself, so a failing command no longer triggers the trap.
- `$0` is the name of the compiled script, not of the original one.
- `echo "$var"` treats the value as an option (`-n`, `-e`) only when the
  variable is assigned such a literal somewhere in the script; values read at
  runtime are always printed as text.
- With `set -e`, a function that has to stay a Bash function (for example
  because it is called in a condition or a pipeline) does not stop at a
  failing command inside its body.
- A script or function that ends with an `if` or a loop returns status 0 even
  when the last command run inside it failed. The same holds for a function
  ending with `a && b`; at the end of a script such a list keeps its status.
