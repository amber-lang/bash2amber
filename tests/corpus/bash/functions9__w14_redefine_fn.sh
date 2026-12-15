#!/bin/bash
step() { echo "version one"; }
step
step() { echo "version two $1"; }
step 2
