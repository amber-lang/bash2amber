#!/bin/bash
v="it's a \"test\""
echo "${v@Q}"
x="tab	here"
printf '%s\n' "${x@E}"
echo "${v@U}"
echo "${v@L}"
