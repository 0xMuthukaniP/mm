#!/bin/bash

# Script to remove addTaskStateWithLogs methods from all handlers

files=(
    "/root/market-maker/packages/task-runner/src/handlers/pump-amm-swap.ts"
    "/root/market-maker/packages/task-runner/src/handlers/single-pump-swap.ts"
    "/root/market-maker/packages/task-runner/src/handlers/token-release.ts"
    "/root/market-maker/packages/task-runner/src/handlers/script-execution.ts"
    "/root/market-maker/packages/task-runner/src/handlers/address-boost-buy.ts"
    "/root/market-maker/packages/task-runner/src/handlers/address-boost-distribution.ts"
    "/root/market-maker/packages/task-runner/src/handlers/batch-transfer.ts"
)

for file in "${files[@]}"; do
    echo "Processing $file..."
    
    # Find the start line of the method
    start_line=$(rg "private async addTaskStateWithLogs" "$file" -n | cut -d: -f1)
    
    if [ ! -z "$start_line" ]; then
        echo "Found method at line $start_line"
        
        # Find the end of the method by looking for the closing brace
        # This is a bit tricky, but we know it ends before the class closing brace
        end_line=$(awk -v start="$start_line" 'NR >= start && /^  }$/ { print NR; exit }' "$file")
        
        if [ ! -z "$end_line" ]; then
            echo "Method ends at line $end_line"
            
            # Also need to remove the comment above it
            comment_start=$((start_line - 2))
            
            # Create a temporary file without the method
            {
                head -n $((comment_start - 1)) "$file"
                tail -n +$((end_line + 1)) "$file"
            } > "${file}.tmp"
            
            # Replace the original file
            mv "${file}.tmp" "$file"
            echo "Removed method from $file"
        else
            echo "Could not find end of method in $file"
        fi
    else
        echo "Method not found in $file"
    fi
done

echo "Done processing all files"