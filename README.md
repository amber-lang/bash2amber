<div align="center">
  <img src="assets/icon.png" alt="bash2amber icon" width="160">

# bash2amber

</div>

A transpiler that converts Bash scripts into [Amber](https://amber-lang.com), the programming language that compiles to shell.

## Installation

**macOS / Linux**

```bash
curl -fsSL https://github.com/amber-lang/bash2amber/releases/latest/download/install.sh | bash
```

The script installs the latest release to `~/.local/bin`. Set `BASH2AMBER_VERSION`
(e.g. `v3`) to install a specific release, or `BASH2AMBER_INSTALL_DIR` to choose
another location.

**Windows**

Download `bash2amber-x86_64-pc-windows-msvc.zip` (or `aarch64` for ARM) from the
[latest release](https://github.com/amber-lang/bash2amber/releases/latest),
extract `bash2amber.exe` and put it in a folder on your `PATH`.

**From source**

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

| Construct | Bash | Converted Amber |
| --- | --- | --- |
| `while read -r line; do ...; done < file` | Skips a last line that has no trailing newline | Becomes `for line in lines(file)`, which also processes that line |
| Function whose output is used as a value, called as a plain statement | Prints its output unchanged | Prints the output with trailing newlines stripped, as `$(...)` would |
| `trap '...' ERR` | Handler runs when a command fails | Handler never runs (Amber checks every command status itself) |
| `$0` | Name of the original script | Name of the compiled script |
| `echo "$var"` where `$var` is `-n` or `-e` at runtime | Value is taken as an `echo` option | Value is printed as text, unless the script assigns that literal to the variable |
| Exit status of a function (or of a script ending with an `if` or a loop) | Status of the last command it ran | The last command's status is not propagated; returns 0 |

## Testing

```bash
cargo test
```

- `tests/bash/*.sh` → `tests/amber/*.ab`: hand-picked fixtures. The converted output must match the stored Amber, and the Bash script and the compiled Amber must give the same stdout, stderr and exit code. Set `TEST_COMPARE_ONLY=1` to only compare the converted output (CI does this).
- `tests/corpus/bash/<area>.sh` → `tests/corpus/amber/<area>.ab`: about 2300 scripts from differential testing, grouped into 7 files by area. Each `# === name ===` section is a separate script, verified in a throwaway container to behave exactly like its converted Amber. Some of them touch the filesystem, so this suite never runs them (each file starts with `exit 1` as a guard): every section is converted on its own and compared with the matching `// === name ===` section of the `.ab` file. After an intended converter change, check the new output and regenerate it with `BLESS=1 cargo test corpus`.
