#!/bin/bash
false || echo "a"
true && echo "b" || echo "c"
false && echo "d" || echo "e"
true || echo "f" && echo "g"
false || false && echo "h"; echo "status=$?"
! true || echo "i"
