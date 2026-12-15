#!/bin/bash
s="foo bar foo baz"
echo "${s/foo/X}"
echo "${s//foo/X}"
echo "${s/#foo/Y}"
echo "${s/%baz/Z}"
