#!/bin/bash
if [ "$1" = fast ]; then x=1; else y=2; fi
if [ -z "${x+set}" ]; then echo "x not set"; fi
