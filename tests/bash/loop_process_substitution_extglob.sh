while read -r l; do
  echo "line $l"
done < <(printf 'a\nb\n')
shopt -s extglob
touch a.c b.h c.o
for f in *.@(c|h); do echo $f; done
rm a.c b.h c.o
