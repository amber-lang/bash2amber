#!/bin/bash
arr=(p q r)
ref='arr[@]'
echo "${!ref}"
name=arr
echo "${!name}"
