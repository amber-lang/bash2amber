#!/bin/bash
show() {
    echo "last=${!#}"
    echo "tail1=${@: -1}"
    echo "second=${@:2:1}"
    echo "count=${#}"
}
show alpha beta gamma
