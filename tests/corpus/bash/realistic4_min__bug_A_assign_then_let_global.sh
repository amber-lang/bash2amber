url="https://a/b"
rest=${url#*://}
if [[ $rest == *b* ]]; then
    rest=${rest%%b*}
fi
echo "rest=$rest"
