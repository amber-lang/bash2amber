greet_en() { echo "hello"; }
greet_fr() { echo "bonjour"; }
for lang in en fr; do
  "greet_$lang"
done
