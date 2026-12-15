banner() { echo "== $1 =="; }
cat <<EOT
$(banner Title)
body $(banner Inner)
EOT
