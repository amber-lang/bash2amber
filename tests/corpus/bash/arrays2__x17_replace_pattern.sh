#!/bin/bash
files=(report.txt notes.txt report_old.txt)
echo "${files[@]/report/summary}"
echo "${files[@]/.txt/.md}"
echo "${files[0]/#report/R}"
