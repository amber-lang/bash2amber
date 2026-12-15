#!/bin/bash
expect="a b"
got="a  b"
if [[ "$got" == "$expect" ]]; then echo same; else echo differ; fi
if [[ "$got" == "a  b" ]]; then echo literal-match; fi
pat="a*"
if [[ "$expect" == $pat ]]; then echo glob-match; fi
if [[ "$expect" == "$pat" ]]; then echo quoted-match; else echo quoted-nomatch; fi
