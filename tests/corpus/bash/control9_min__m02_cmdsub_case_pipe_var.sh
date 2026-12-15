v=beta; res=$(case $v in beta|gamma) echo BG;; *) echo o;; esac); echo "$res"
