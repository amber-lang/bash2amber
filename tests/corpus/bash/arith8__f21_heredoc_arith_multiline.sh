#!/bin/bash
w=3
h=4
cat <<END
area: $(( w *
  h ))
perim: $((2 * (w + h)))
END
