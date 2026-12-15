#!/bin/bash
get_port() {
  grep -E '^port=' <<< "$1" | cut -d= -f2
}
p=$(get_port "$(printf 'host=x\nport=8080\n')")
echo "port=$p"
get_port "nothing" || echo "fallback"
