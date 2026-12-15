#!/bin/bash
read first rest <<< "one two   three four"
echo "[$first]"
echo "[$rest]"
