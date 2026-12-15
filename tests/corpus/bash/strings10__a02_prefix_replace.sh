#!/bin/bash
path="/usr/local/bin/tool"
echo "${path/#\/usr/\/opt}"
name="foo.tar.gz"
echo "${name/%.gz/.xz}"
echo "${name//./_}"
