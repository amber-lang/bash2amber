#!/bin/bash
printf '%b' 'one\ntwo\c'
printf 'after\n'
printf '%b\n' 'a\0101b'
