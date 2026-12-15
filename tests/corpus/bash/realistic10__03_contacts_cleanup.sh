#!/bin/bash
input=$(cat <<'EOF'
  Alice   Smith ,ALICE@Example.COM,  555-0101
bob jones,bob@example,555 0202
,nobody@example.com,
Carol White,carol@example.org,(555) 030-3
dave,DAVE.L+work@mail.example.co.uk,5550404
Erin Q,erin@example.net
EOF
)
email_re='^[a-z0-9._+-]+@[a-z0-9-]+(\.[a-z0-9-]+)*\.[a-z]{2,}$'
valid=0
invalid=0
out=()
trim() {
    local s=$1
    s=${s#"${s%%[![:space:]]*}"}
    s=${s%"${s##*[![:space:]]}"}
    printf '%s' "$s"
}
while IFS=, read -r name email phone; do
    name=$(trim "$name")
    read -ra parts <<< "$name"
    name="${parts[*]}"
    email=$(trim "$email")
    email=${email,,}
    digits=${phone//[^0-9]/}
    if [[ -z $name ]]; then
        echo "skip: no name for $email" >&2
        (( invalid++ ))
        continue
    fi
    if [[ ! $email =~ $email_re ]]; then
        echo "bad email for '$name': '$email'" >&2
        (( invalid++ ))
        continue
    fi
    if (( ${#digits} == 7 )); then
        digits="555-${digits:0:3}-${digits:3}"
    elif [[ -z $digits ]]; then
        digits="n/a"
    fi
    out+=("$name <$email> $digits")
    (( valid++ ))
done <<< "$input"

printf '%s\n' "${out[@]}"
echo "valid=$valid invalid=$invalid"
exit $(( invalid > 0 ))
