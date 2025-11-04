#!/bin/bash

# Create output directory if it doesn't exist
mkdir -p Trial2_DeepSeek_out

# Output file
output_file="Trial2_DeepSeek_out/sequence_search_results.txt"

# Sequence to search for
target_sequence="TGGGCGAAGCGCT"

# Clear previous output file
> "$output_file"

echo "Searching for sequence: $target_sequence" | tee -a "$output_file"
echo "Started at: $(date)" | tee -a "$output_file"
echo "----------------------------------------" | tee -a "$output_file"

# Counter for total matches
total_matches=0

# Loop through all fastq.gz files in the fastq directory
for file in fastq/*.fastq.gz; do
    if [[ -f "$file" ]]; then
        echo "Processing: $file" | tee -a "$output_file"
        
        # Count occurrences in the current file
        match_count=$(zcat "$file" | grep -c "$target_sequence")
        
        if [[ $match_count -gt 0 ]]; then
            echo "  ✓ FOUND $match_count occurrence(s) of '$target_sequence'" | tee -a "$output_file"
            total_matches=$((total_matches + match_count))
        else
            echo "  ✗ Sequence not found" | tee -a "$output_file"
        fi
        
        echo "  ---" | tee -a "$output_file"
    fi
done

echo "----------------------------------------" | tee -a "$output_file"
echo "Search completed at: $(date)" | tee -a "$output_file"
echo "Total matches across all files: $total_matches" | tee -a "$output_file"

# Also create a summary file with just the files that had matches
echo "Files containing '$target_sequence':" > "Trial2_DeepSeek_out/summary.txt"
grep "✓ FOUND" "$output_file" >> "Trial2_DeepSeek_out/summary.txt"

echo ""
echo "Detailed results saved to: $output_file"
echo "Summary saved to: Trial2_DeepSeek_out/summary.txt"