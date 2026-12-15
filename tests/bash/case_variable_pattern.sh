#!/bin/bash
p='*.sh'
case "file.sh" in
  $p) echo "matched" ;;
  *) echo "no match" ;;
esac
