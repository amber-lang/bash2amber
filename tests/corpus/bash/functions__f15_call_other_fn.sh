#!/bin/bash
double() { echo $(( $1 * 2 )); }
quad() { echo $(( $(double $1) * 2 )); }
echo "quad 3 = $(quad 3)"
double 21
