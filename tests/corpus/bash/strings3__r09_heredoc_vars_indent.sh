#!/bin/bash
user=bob
n=3
cat <<-END
	Hello $user
	Count: $n
	Path: $HOME_NOT_SET_X
	END
echo done
