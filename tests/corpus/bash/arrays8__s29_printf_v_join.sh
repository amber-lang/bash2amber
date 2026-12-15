#!/bin/bash
parts=(10 20 30)
printf -v joined '%s,' "${parts[@]}"
joined=${joined%,}
echo "$joined"
printf -v "last" '%s' "${parts[-1]}"
echo "last=$last"
