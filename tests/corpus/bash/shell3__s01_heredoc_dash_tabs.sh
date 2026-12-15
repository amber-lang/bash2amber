#!/bin/bash
name="world"
cat <<-EOT
	hello $name
		indented once
	done
EOT
