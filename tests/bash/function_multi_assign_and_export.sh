foo() {
    a=1 b=2
    export c=3
}
foo
echo "$a $b $c"
