#!/bin/bash
name='hello\nworld'
echo "${name@P}"
x=$'tab\there'
echo "${x@E}"
echo "${x@Q}"
