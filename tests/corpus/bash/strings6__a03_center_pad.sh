#!/bin/bash
center() {
  local text=$1 width=$2 fill=${3:- }
  local total=$(( width - ${#text} ))
  local left=$(( total / 2 )) right=$(( total - total / 2 ))
  local out=""
  printf -v out '%*s' "$left" ''
  out=${out// /$fill}
  local r=""
  printf -v r '%*s' "$right" ''
  r=${r// /$fill}
  printf '[%s%s%s]\n' "$out" "$text" "$r"
}
center "title" 11
center "ab" 9 '*'
center "odd" 8 '.'
