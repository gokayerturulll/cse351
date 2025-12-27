#!/bin/bash

# Ensure executables exist
if [ ! -f "bin/reverse" ] || [ ! -f "bin/dce_optimizer" ]; then
    echo "Executables not found. Running make..."
    make
fi

# Check input file
if [ -z "$1" ]; then
    echo "Usage: ./run.sh <input_file>"
    exit 1
fi

INPUT_FILE="$1"

# Run the pipeline
# Step 1: Reverse the code
# Step 2: Apply Dead Code Elimination
# Step 3: Reverse the code back (Output)

./bin/reverse < "$INPUT_FILE" | ./bin/dce_optimizer | ./bin/reverse
