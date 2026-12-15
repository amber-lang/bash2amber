#!/bin/bash
value=5
value() {
  echo "function value called with $1"
}
value 9
echo "variable value=$value"
