printf '%s\n' pear apple pear fig apple pear | sort | uniq -c | sort -k1,1nr -k2
printf '%s\n' 5 10 2 | sort -n | tr '\n' ' '; echo
printf 'x y\nx z\n' | cut -d' ' -f1 | uniq
