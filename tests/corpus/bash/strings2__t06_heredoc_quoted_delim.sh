#!/bin/bash
v=VALUE
cat <<'RAW'
literal $v and $(echo no) and \n stays
back\slash "quotes" 'single'
RAW
cat <<"RAW2"
also $v \t
RAW2
