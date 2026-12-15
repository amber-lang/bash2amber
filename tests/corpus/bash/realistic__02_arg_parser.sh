#!/bin/bash
set -- --name Bob -v file1 file2
name=""
verbose=0
files=()
while [ $# -gt 0 ]; do
    case "$1" in
        --name)
            name="$2"
            shift 2
            ;;
        -v|--verbose)
            verbose=1
            shift
            ;;
        --)
            shift
            files+=("$@")
            break
            ;;
        -*)
            echo "unknown option: $1" >&2
            exit 2
            ;;
        *)
            files+=("$1")
            shift
            ;;
    esac
done
echo "name=$name"
echo "verbose=$verbose"
echo "files=${#files[@]}"
for f in "${files[@]}"; do
    echo "file: $f"
done
