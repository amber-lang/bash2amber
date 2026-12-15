#!/bin/bash
parts=(one "two three" four)
(IFS=,; echo "${parts[*]}")
(IFS=:; echo "${parts[@]:1}")
