data="alice:30:paris;bob:25:london;carol:41:rome"
OLDIFS="$IFS"
IFS=';'
for rec in $data; do
  echo "record: $rec"
done
IFS=':'
set -- alice:30:paris
echo "fields: $# -> $1 | $2 | $3"
IFS="$OLDIFS"
echo "restored"
