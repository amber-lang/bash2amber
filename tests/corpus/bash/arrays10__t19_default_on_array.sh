#!/bin/bash
empty=()
full=(q)
echo "[${empty[@]:-none}]"
echo "[${full[@]:-none}]"
echo "[${empty[0]-unset}]"
echo "[${empty[*]:+has}]"
