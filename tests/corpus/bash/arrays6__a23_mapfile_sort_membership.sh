#!/bin/bash
mapfile -t names < <(printf '%s\n' pear apple pear fig | sort -u)
for n in "${names[@]}"; do
  case " ${names[*]} " in
    *" fig "*) echo "has fig" ;;
  esac
  break
done
echo "${names[*]}"
echo "${#names[@]} ${names[-1]}"
