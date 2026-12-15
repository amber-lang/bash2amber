#!/bin/bash
old=$(umask)
umask 027
touch perm.txt
mkdir pdir
echo "umask now $(umask)"
stat -c '%a' perm.txt pdir 2>/dev/null || ls -ld pdir | cut -c1-10
umask "$old"
