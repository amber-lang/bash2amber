status_of() { echo "$1" | tr a-z A-Z; }
if [[ $(status_of ok) == OK ]]; then echo match; fi
if [[ $(status_of no) != OK* ]]; then echo nomatch; fi
[[ -n $(status_of "") ]] || echo empty
