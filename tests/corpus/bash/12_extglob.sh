shopt -s extglob
touch a.c b.h c.o
for f in *.@(c|h); do echo $f; done
