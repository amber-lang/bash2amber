#!/bin/bash
a=""; b=""; c="deep"
echo "${a:-${b:-$c}}"
echo "${a:-${b:-}}end"
