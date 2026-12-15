#!/bin/bash
f() {
	cat <<-EOT
		indented $1
		  keep two
		done
	EOT
}
f one
f two | wc -l
