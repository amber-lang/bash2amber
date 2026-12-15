#!/bin/bash
digits_only() { local v=${1//[^0-9]/}; echo "${v:-0}"; }
echo "$(digits_only 'abc-12-3x')"
echo "$(digits_only 'none')"
port=$(digits_only " 8080 ")
echo "port=$port"
