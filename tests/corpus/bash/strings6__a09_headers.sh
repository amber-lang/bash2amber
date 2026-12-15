#!/bin/bash
headers='Content-Type: text/html
X-Count:  42  
X-Note: a: b: c
Empty:
bad line without colon
Accept-Language:en'
declare -A h
while IFS= read -r line; do
  [[ $line != *:* ]] && { echo "skip: $line"; continue; }
  key=${line%%:*}
  val=${line#*:}
  val=${val#"${val%%[![:space:]]*}"}
  val=${val%"${val##*[![:space:]]}"}
  h[$key]=$val
done <<< "$headers"
for k in Content-Type X-Count X-Note Empty Accept-Language; do
  echo "$k=[${h[$k]}]"
done
