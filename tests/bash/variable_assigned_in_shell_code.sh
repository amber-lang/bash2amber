url="https://a/b"
rest=${url#*://}
if [[ $rest == *b* ]]; then
  rest=${rest%%b*}
fi
echo "rest=$rest"
declare -a widths
widths[0]=5
show() { echo "${widths[0]} $1"; }
show "x"
