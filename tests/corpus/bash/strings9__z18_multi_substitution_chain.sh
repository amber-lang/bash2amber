#!/bin/bash
path="/usr/local/lib/some-file.tar.gz"
base=${path##*/}
stem=${base%%.*}
ext=${base#*.}
dir=${path%/*}
echo "$base|$stem|$ext|$dir"
