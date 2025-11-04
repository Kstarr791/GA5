#!/bin/bash

# Create output file
output_file="Trial3_DeepSeek"
> "$output_file"

# Print header
echo "File Name,Number of Reads with 8+ Consecutive Ns" >> "$output_file"
echo "==============================================" >> "$output_file"

# Counter for total across all files
total_all_files=0

# Loop through all fastq.gz files in the fastq directory
for file in fastq/*.fastq.gz; do
    if [[ -f "$file" ]]; then
        echo "Processing: $file"
        
        # Count reads with 8 or more consecutive Ns
        # Using zgrep to search compressed files directly
        count=$(zcat "$file" | awk 'NR % 4 == 2' | grep -c "N\{8,\}")
        
        # Alternative method using zgrep on the entire file (more efficient)
        # count=$(zgrep -c "N\{8,\}" "$file")
        
        echo "$(basename "$file"),$count" >> "$output_file"
        total_all_files=$((total_all_files + count))
        
        echo "  Found $count reads with 8+ consecutive Ns"
    fi
done

# Add total to the output file
echo "==============================================" >> "$output_file"
echo "Total across all files,$total_all_files" >> "$output_file"

echo ""
echo "Results saved to: $output_file"
echo "Total reads with 8+ consecutive Ns across all files: $total_all_files"