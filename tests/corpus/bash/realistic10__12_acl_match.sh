#!/bin/bash
acl=$(cat <<'EOF'
# user-pattern  action  path-glob
alice*   allow  /srv/www/*
bob      allow  /srv/www/public/*
*        deny   /srv/www/secret*
dev-?    allow  /srv/*
admin    allow  *
EOF
)

check() {
    local user=$1 path=$2 pat action glob verdict="deny" rule="(default)"
    while read -r pat action glob; do
        [[ -z $pat || $pat == \#* ]] && continue
        if [[ $user == $pat && $path == $glob ]]; then
            verdict=$action
            rule="$pat $glob"
            break
        fi
    done <<< "$acl"
    printf '%-8s %-22s %-5s via %s\n' "$user" "$path" "$verdict" "$rule"
    [[ $verdict == allow ]]
}

requests=(
    "alice:/srv/www/index.html"
    "alice:/srv/www/secret.key"
    "bob:/srv/www/public/a.css"
    "bob:/srv/www/private/x"
    "dev-1:/srv/app"
    "dev-12:/srv/app"
    "admin:/etc/shadow"
    "carol:/srv/www/secret-plan"
)
allowed=0
for req in "${requests[@]}"; do
    user=${req%%:*}
    path=${req#*:}
    if check "$user" "$path"; then
        (( allowed++ ))
    fi
done
echo "allowed $allowed of ${#requests[@]}"
