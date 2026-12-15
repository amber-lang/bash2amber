for ((;;)); do
    for ((j = 0; ; j++)); do
        if (( j == 2 )); then break 2; fi
    done
done
echo "j=$j"
