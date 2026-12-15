#!/bin/bash
while read -r l; do echo hi; done < <(echo alpha)
