#!/bin/bash
items=(x y z)
printf -v joined '%s,' "${items[@]}"
joined=${joined%,}
echo "[$joined]"
