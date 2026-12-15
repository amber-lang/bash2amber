set -u
f() {
    local a=1 b=$a
    echo "b=$b"
}
f
