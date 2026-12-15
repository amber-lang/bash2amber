#!/bin/bash
big() { return 300; }
neg() { return -1; }
big; echo "big=$?"
neg; echo "neg=$?"
