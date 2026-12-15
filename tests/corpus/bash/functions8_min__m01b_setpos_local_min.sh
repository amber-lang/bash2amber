#!/bin/bash
f() { set -- x y; local z=$1; echo "$z"; }
f a
