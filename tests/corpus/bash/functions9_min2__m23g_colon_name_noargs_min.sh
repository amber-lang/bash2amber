util::join() {
    local IFS=-
    echo "$*"
}
util::join a b c
