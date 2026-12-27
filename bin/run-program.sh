#!/bin/bash

# Usage:
# INTEROP_CALLS=~/pipes/calls INTEROP_REPLIES=~/pipes/replies ./bin/run-program.sh ~/input/

exec ruby "$(dirname "$0")/run-program.rb" "$1"
