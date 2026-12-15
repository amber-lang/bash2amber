#!/bin/bash
# Timesheet calculator: parses HH:MM ranges, handles breaks and overnight shifts
to_minutes() {
    local t=$1
    local h=${t%%:*} m=${t##*:}
    echo $(( 10#$h * 60 + 10#$m ))
}

fmt_hm() {
    local m=$1
    printf '%d:%02d' $(( m / 60 )) $(( m % 60 ))
}

entries='Mon 09:00-17:30 break=30
Tue 08:15-12:00 break=0
Wed 22:00-06:15 break=45
Thu 10:00-10:00 break=0
Fri 13:20-18:05 break=15'

grand=0
while read -r day span brk; do
    start=${span%-*}; end=${span#*-}
    s=$(to_minutes "$start"); e=$(to_minutes "$end")
    if (( e < s )); then
        e=$(( e + 24 * 60 ))
        note=" (overnight)"
    elif (( e == s )); then
        e=$s; note=" (empty)"
    else
        note=""
    fi
    b=${brk#break=}
    worked=$(( e - s - b ))
    grand=$(( grand + worked ))
    printf '%s %s-%s worked %s%s\n' "$day" "$start" "$end" "$(fmt_hm $worked)" "$note"
done <<< "$entries"

echo "total: $(fmt_hm $grand)"
hours=$(( grand / 60 ))
rem=$(( grand % 60 ))
if (( rem >= 30 )); then
    echo "rounded hours: $(( hours + 1 ))"
else
    echo "rounded hours: $hours"
fi
