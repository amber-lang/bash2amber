#!/bin/bash
f="pre_name_pre"
echo "${f/#pre_/}"
echo "${f/%_pre/}"
echo "${f/#name/X}"
