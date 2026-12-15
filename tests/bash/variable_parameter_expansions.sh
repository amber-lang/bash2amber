s="Hello World"
echo "${#s}"
echo "${s:0:5}"
echo "${s/World/There}"
echo "${s,,}"
file="archive.tar.gz"
echo "${file%%.*} ${file#*.}"
x=${undefined:-default}
echo "$x"
