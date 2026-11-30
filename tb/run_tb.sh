#!/usr/bin/env bash
set -e

# Usage: ./run_tb.sh simple_fifo_tb
TB="$1"

if [ -z "$TB" ]; then
    echo "Usage: $0 <testbench_name>"
    echo "Example: $0 simple_fifo_tb"
    exit 1
fi

BUILD_DIR="build"
BUILD="${BUILD_DIR}/${TB}"
VCD="${TB}.vcd"

mkdir -p "$BUILD_DIR"

# Compile RTL plus selected testbench
iverilog -g2012 -o "$BUILD" ../rtl/*.v "${TB}.v"

# Run simulation
vvp "$BUILD"

# Open its waveform file
if [ -f "$VCD" ]; then
    gtkwave "$VCD"
else
    echo "No VCD found: $VCD"
    echo "Ensure ${TB}.v contains \$dumpfile(\"${VCD}\") and \$dumpvars(...)."
fi

