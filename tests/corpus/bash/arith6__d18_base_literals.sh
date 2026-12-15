#!/bin/bash
echo "$((16#ff)) $((8#17)) $((2#1011)) $((36#zz))"
echo "$((0x1F + 010)) $((0b101))"
hex=1A
echo "$((16#$hex + 1))"
oct=017
echo "$((8#$oct)) $((10#$oct))"
