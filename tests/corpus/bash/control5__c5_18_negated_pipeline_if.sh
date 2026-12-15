#!/bin/bash
if ! echo abc | grep -q z; then echo "no z"; fi
if echo abc | grep -q b && ! echo abc | grep -q c; then echo "b-not-c"; else echo "b-and-c"; fi
if ! ! true; then echo "double-neg"; fi
