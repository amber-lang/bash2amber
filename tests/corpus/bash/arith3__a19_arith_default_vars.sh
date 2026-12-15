#!/bin/bash
echo $(( unset_var + 5 ))
echo $(( missing * 2 ))
(( undefined_counter++ ))
echo "uc=$undefined_counter"
echo $(( ${EMPTY_V:-3} + 1 ))
