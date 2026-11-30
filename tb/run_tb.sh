#!/usr/bin/env bash
set -e

# Usage: ./run_tb.sh <testbench_name> [-sim]
TB="$1"
SIM=false

if [ -z "$TB" ]; then
    echo "Usage: $0 <testbench_name> [-sim]"
    echo "Example: $0 simple_fifo_tb -sim"
    exit 1
fi

# Enable GTKWave only when -sim is provided
if [ "$2" = "-sim" ]; then
    SIM=true
fi

BUILD_DIR="build"
BUILD="${BUILD_DIR}/${TB}"
VCD="${TB}.vcd"

mkdir -p "$BUILD_DIR"

# Compile RTL plus selected testbench
iverilog -g2012 -o "$BUILD" ../rtl/*.v "${TB}.v"

# Run simulation
vvp "$BUILD"

# Open waveform only with -sim
if [ "$SIM" = true ]; then
    if [ -f "$VCD" ]; then
        gtkwave "$VCD"
    else
        echo "No VCD found: $VCD"
        echo "Ensure ${TB}.v contains \$dumpfile(\"${VCD}\") and \$dumpvars(...)."
    fi
fi

