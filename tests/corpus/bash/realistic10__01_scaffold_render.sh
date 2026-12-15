#!/bin/bash
set -u
root=$(mktemp -d)
trap 'rm -rf "$root"' EXIT
cd "$root" || exit 1

declare -A vars=([name]="widget-svc" [port]=8080 [owner]="ops team")
tmpl="$root/templates"
mkdir -p "$tmpl/src" "$tmpl/conf"

cat > "$tmpl/README.tpl" <<'TPL'
# {{name}}
Owner: {{owner}}
Port: {{port}}
TPL
cat > "$tmpl/conf/app.conf.tpl" <<'TPL'
[server]
name = {{name}}
listen = :{{port}}
TPL
printf 'echo "starting {{name}}"\n' > "$tmpl/src/main.sh.tpl"

render() {
    local content key
    content=$(<"$1")
    for key in $(printf '%s\n' "${!vars[@]}" | sort); do
        content=${content//"{{$key}}"/${vars[$key]}}
    done
    printf '%s\n' "$content"
}

out="$root/out/${vars[name]}"
mkdir -p "$out"
count=0
shopt -s nullglob
for tpl in "$tmpl"/*.tpl "$tmpl"/*/*.tpl; do
    rel=${tpl#"$tmpl"/}
    dest="$out/${rel%.tpl}"
    mkdir -p "$(dirname "$dest")"
    render "$tpl" > "$dest"
    [[ $dest == *.sh ]] && chmod +x "$dest"
    (( count++ ))
done

echo "rendered $count templates"
find "$out" -type f | sort | sed "s|$root/||"
for f in $(find "$out" -type f | sort); do
    echo "--- ${f#"$root"/}"
    cat "$f"
    [[ -x $f ]] && echo "(executable)"
done
left=$(grep -l '{{' -r "$out" | wc -l)
echo "unresolved placeholders in $left files"
exit "$left"
