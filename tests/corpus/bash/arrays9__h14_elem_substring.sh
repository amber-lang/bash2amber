#!/bin/bash
arr=(hello world)
echo "${arr[0]:1:3}" "${arr[1]: -2}"
