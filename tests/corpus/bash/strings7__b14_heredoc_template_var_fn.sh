#!/bin/bash
title() { printf '%s' "${1^}"; }
name="widget"
cat <<END
Title: $(title "$name")
Count: ${#name}
Quote: "$name" 'literal'
END
