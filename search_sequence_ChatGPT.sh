#!/bin/bash
# Purpose: Search multiple fastq.gz files for a specific sequence
# Author: ChatGPT
# Date: 2025-11-03

# Define input and output directories
INPUT_DIR="fastq"
OUTPUT_DIR="Trial2_ChatGPT_out"
SEQUENCE="TGGGCGAAGCGCT"

# Create output directory if it doesn't exist
mkdir -p "$OUTPUT_DIR"

# Output summary file
SUMMARY_FILE="$OUTPUT_DIR/sequence_hits_summary.txt"

# Clear old summary file if it exists
> "$SUMMARY_FILE"

echo "Searching for sequence '$SEQUENCE' in FASTQ files..." | tee -a "$SUMMARY_FILE"

# Loop through the first 10 fastq.gz files in the input directory
for FILE in $(ls "$INPUT_DIR"/*.fastq.gz | head -n 10); do
    BASENAME=$(basename "$FILE")
    OUTPUT_FILE="$OUTPUT_DIR/${BASENAME%.fastq.gz}_hits.txt"

    echo "Processing $BASENAME..." | tee -a "$SUMMARY_FILE"

    # Search for the sequence within decompressed contents
    # -F: fixed string search (faster than regex)
    # -n: print line number
    # gzip -cd: decompress to stdout without creating temp files
    gzip -cd "$FILE" | grep -n -F "$SEQUENCE" > "$OUTPUT_FILE"

    # Check if we found any hits
    if [[ -s "$OUTPUT_FILE" ]]; then
        COUNT=$(wc -l < "$OUTPUT_FILE")
        echo "  Found $COUNT matches in $BASENAME" | tee -a "$SUMMARY_FILE"
    else
        echo "  No matches found in $BASENAME" | tee -a "$SUMMARY_FILE"
        rm "$OUTPUT_FILE"  # remove empty result files
    fi
done

echo "Search complete. Results saved in '$OUTPUT_DIR/'"
