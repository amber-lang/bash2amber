#!/bin/bash
emit() {
	cat <<-EOT
		indented $1
		  keeps two
		EOT
}
text=$(emit one)
echo "$text" | sed -n '2p' | od -c | head -1 | tr -s ' '
echo "$text" | head -1
