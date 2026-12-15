#!/bin/bash
path="/srv/data/reports/2024.summary.csv"
file=${path##*/}
dir=${path%/*}
stem=${file%.*}
ext=${file##*.}
echo "file=$file dir=$dir stem=$stem ext=$ext"
echo "base=$(basename "$path" .csv) parent=$(dirname "$path")"
short=${dir##*/}
echo "$short"
