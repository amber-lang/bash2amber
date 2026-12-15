#!/bin/bash
# Print a calendar for a fixed month using Zeller-style day-of-week
year=2024
month=2

days_in_month() {
  case $1 in
    4|6|9|11) echo 30 ;;
    2)
      if (( ($2 % 4 == 0 && $2 % 100 != 0) || $2 % 400 == 0 )); then
        echo 29
      else
        echo 28
      fi ;;
    *) echo 31 ;;
  esac
}

# 0=Sunday
first_weekday() {
  local y=$1 m=$2 d=1
  if (( m < 3 )); then (( m += 12 )); (( y-- )); fi
  local k=$((y % 100)) j=$((y / 100))
  local h=$(( (d + (13 * (m + 1)) / 5 + k + k / 4 + j / 4 + 5 * j) % 7 ))
  echo $(( (h + 6) % 7 ))
}

names=(January February March April May June July August September October November December)
header="${names[month-1]} $year"
printf '%*s\n' $(( (20 + ${#header}) / 2 )) "$header"
echo "Su Mo Tu We Th Fr Sa"

ndays=$(days_in_month "$month" "$year")
offset=$(first_weekday "$year" "$month")
line=""
for (( i = 0; i < offset; i++ )); do line+="   "; done
for (( d = 1; d <= ndays; d++ )); do
  line+=$(printf '%2d' "$d")
  if (( (d + offset) % 7 == 0 )); then
    echo "${line% }"
    line=""
  else
    line+=" "
  fi
done
[[ -n $line ]] && echo "${line% }"
echo "days: $ndays, starts on weekday $offset"
