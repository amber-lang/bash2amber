#!/bin/bash
trap 'echo "got INT"' INT
trap 'echo "got TERM"' TERM
echo "no signals sent"
trap - INT
echo "trap reset"
