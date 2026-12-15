#!/bin/bash
# Bump a semver in a temp changelog file and prepend an entry
work=$(mktemp -d)
cd "$work" || exit 1
cat > VERSION <<'V'
2.4.9
V
cat > CHANGELOG.md <<'C'
# Changelog

## 2.4.9
- fixed parser crash
C

bump() {
  local kind=$1 cur major minor patch
  cur=$(< VERSION)
  IFS=. read -r major minor patch <<< "$cur"
  case $kind in
    major) major=$((major + 1)); minor=0; patch=0 ;;
    minor) minor=$((minor + 1)); patch=0 ;;
    patch) patch=$((patch + 1)) ;;
    *) echo "bad kind: $kind" >&2; return 1 ;;
  esac
  new="$major.$minor.$patch"
  echo "$new" > VERSION
  printf '%s\n' "$new"
}

entry=""
for kind in minor patch major bogus; do
  if v=$(bump "$kind"); then
    entry+="* $kind -> $v"$'\n'
    echo "now $v"
  else
    echo "error for $kind" >&2
  fi
done

{
  head -n 1 CHANGELOG.md
  echo
  printf '%s' "$entry"
  tail -n +2 CHANGELOG.md
} > CHANGELOG.new && mv CHANGELOG.new CHANGELOG.md
cat CHANGELOG.md
echo "final: $(cat VERSION)"
rm -rf "$work"
