#!/bin/bash
items=(one two) && echo "${#items[@]}"
items+=("three")
echo "${#items[@]}"
