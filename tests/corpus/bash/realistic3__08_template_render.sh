#!/bin/bash
# template renderer: replaces {{name}} placeholders from an associative array
declare -A vars=( [user]="alice" [count]=3 [greeting]="Hello" )
template='{{greeting}}, {{user}}! You have {{count}} new {{item}}.
Unknown: {{missing}}
Upper: {{user}}'
vars[item]="messages"
render() {
    local text=$1 key
    for key in "${!vars[@]}"; do
        text=${text//\{\{$key\}\}/${vars[$key]}}
    done
    printf '%s\n' "$text"
}
render "$template"
echo "---"
rendered=$(render 'Only {{user}} here')
echo "len=${#rendered}"
echo "${rendered^^}"
placeholders=$(grep -o '{{[a-z]*}}' <<< "$template" | sort -u | tr '\n' ' ')
echo "placeholders: $placeholders"
