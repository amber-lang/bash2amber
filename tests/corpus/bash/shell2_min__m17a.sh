#!/bin/bash
shopt -s extglob
touch x.c x.h
echo *.@(c|h)
