#!/bin/bash
# Tiny static site generator: markdown-ish pages -> html in a temp dir
set -e
SRC=$(mktemp -d)
OUT=$(mktemp -d)
trap 'rm -rf "$SRC" "$OUT"' EXIT

cat > "$SRC/index.md" <<'MD'
# Welcome
This is the home page.
- link one
- link two
MD
cat > "$SRC/about.md" <<'MD'
# About us
We *build* things & break them.
MD
cat > "$SRC/blog-first.md" <<'MD'
## First post
Hello <world>.
MD

escape_html() {
    local s=$1
    s=${s//&/&amp;}
    s=${s//</&lt;}
    s=${s//>/&gt;}
    printf '%s' "$s"
}

render_line() {
    local line=$1 out
    case $line in
        '# '*)  out="<h1>${line#\# }</h1>" ;;
        '## '*) out="<h2>${line#\#\# }</h2>" ;;
        '- '*)  out="<li>$(escape_html "${line:2}")</li>" ;;
        '')     out="" ;;
        *)      out="<p>$(escape_html "$line")</p>" ;;
    esac
    out=${out//\*build\*/<em>build<\/em>}
    printf '%s\n' "$out"
}

count=0
for md in "$SRC"/*.md; do
    name=$(basename "$md" .md)
    body=""
    in_list=0
    while IFS= read -r line; do
        html=$(render_line "$line")
        if [[ $line == -* && $in_list -eq 0 ]]; then
            body+="<ul>"$'\n'; in_list=1
        elif [[ $line != -* && $in_list -eq 1 ]]; then
            body+="</ul>"$'\n'; in_list=0
        fi
        body+="$html"$'\n'
    done < "$md"
    (( in_list )) && body+="</ul>"$'\n'
    printf '<html><head><title>%s</title></head>\n<body>\n%s</body></html>\n' \
        "$name" "$body" > "$OUT/$name.html"
    ((count++))
done

echo "built $count pages"
for f in "$OUT"/*.html; do
    echo "== $(basename "$f") ($(wc -l < "$f") lines)"
    grep -E '<(h[12]|li|em)' "$f" | sed 's/^ *//'
done
