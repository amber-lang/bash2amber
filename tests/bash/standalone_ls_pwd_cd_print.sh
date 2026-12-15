dir=$(mktemp -d)
cd "$dir"
touch b.txt a.txt
ls
ls -a
basename "$(pwd)" > /dev/null
mkdir sub
cd sub
cd ..
cd -- sub
cd - > /dev/null
ls
cd /
rm -rf "$dir"
