for f in report.txt image.png notes.md; do
  case "$f" in
    *.txt) echo "text: $f" ;;
    *.png|*.jpg) echo "image: $f" ;;
    *) echo "other: $f" ;;
  esac
done
