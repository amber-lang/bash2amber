#!/bin/bash
x=5
y=10
if [ "$x" -lt "$y" ]; then echo lt; fi
if [ $x -eq 5 ]; then echo eq5; fi
if [ $x -ne $y ]; then echo ne; fi
if [ $x -le 5 ]; then echo le; fi
if [ $y -gt 20 ]; then echo wrong; else echo gt-no; fi
if [ $y -ge 10 ]; then echo ge; fi
if [[ $x -lt 3 ]]; then echo wrong; elif [[ $x -eq 5 ]]; then echo elif-ok; fi
