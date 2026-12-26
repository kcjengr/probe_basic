#!/bin/bash

source ~/dev/venv/bin/activate

# $1 is an ini path relative to configs/, e.g. probe_basic_lathe/probe_basic_lathe.ini
INI="${1:-probe_basic_lathe/probe_basic_lathe.ini}"
cd ~/dev/probe_basic/configs/"$(dirname "$INI")"
linuxcnc "$(basename "$INI")"
