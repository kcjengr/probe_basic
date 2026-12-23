#!/bin/bash

source ~/dev/venv/bin/activate

# $1 is an ini path relative to configs/, e.g. atc_sim_mm/vmc_index_mm.ini
INI="${1:-atc_sim_mm/vmc_index_mm.ini}"
cd ~/dev/probe_basic/configs/"$(dirname "$INI")"
linuxcnc "$(basename "$INI")"
