parse() {
    local url=$1
    local rest=${url#*://}
    if [[ $rest == *b* ]]; then
        rest=${rest%%b*}
    fi
    echo "rest=$rest"
}
parse "https://a/b"
