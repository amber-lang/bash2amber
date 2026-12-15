#!/bin/bash
mid() { local s=$1; echo "${s:${2}:${3}}"; }
mid "abcdefghij" 2 3
mid "abcdefghij" 7
