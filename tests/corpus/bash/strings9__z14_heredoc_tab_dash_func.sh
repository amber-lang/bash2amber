#!/bin/bash
show() {
	cat <<-EOF
		name: $1
		count: $2
	EOF
}
show alpha 3
