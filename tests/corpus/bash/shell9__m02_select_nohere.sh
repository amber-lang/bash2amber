#!/bin/bash
select opt in apple banana; do
  echo "got $opt"
  break
done < /dev/null
echo end
