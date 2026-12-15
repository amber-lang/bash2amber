#!/bin/bash
CONF=$(mktemp)
cat > "$CONF" <<'C'
# sample config
host=localhost
port = 8080
   # indented comment
debug=true

name=my app
empty=
C
host="" ; port=""; debug=""; name=""; timeout=30
while IFS='=' read -r key value; do
    case "$key" in
        ''|\#*) continue ;;
    esac
    key="${key// /}"
    value="${value## }"
    value="${value%% }"
    case $key in
        host) host=$value ;;
        port) port=$value ;;
        debug) debug=$value ;;
        name) name="$value" ;;
        *) echo "ignoring unknown key '$key'" ;;
    esac
done < "$CONF"
: "${host:=127.0.0.1}"
: "${port:=80}"
echo "host=$host"
echo "port=$port"
echo "debug=$debug"
echo "name=$name"
echo "timeout=$timeout"
if [[ $debug == true ]]; then
    echo "debug mode on"
fi
rm -f "$CONF"
