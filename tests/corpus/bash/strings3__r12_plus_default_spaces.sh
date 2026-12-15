#!/bin/bash
v="  padded  "
echo "[${v:+yes}]"
u=""
echo "[${u:+yes}]"
echo "[${u:-  spaced default  }]"
echo "[${v}]"
