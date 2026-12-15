#!/bin/bash
x=global
show() { local x=local; inner; }
inner() { echo "$x"; }
show
