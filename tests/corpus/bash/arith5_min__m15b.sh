for ((j = 0; j < 5; j++)); do
    if (( j == 2 )); then break; fi
done
echo "j=$j"
