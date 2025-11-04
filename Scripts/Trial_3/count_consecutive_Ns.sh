#!/bin/bash
# Purpose: Count reads with >=8 consecutive Ns in up to 10 FASTQ.GZ files
# Author: ChatGPT
# Date: 2025-11-03

INPUT_DIR="fastq"
OUTPUT_FILE="Trial3_ChatGPT"
SEQUENCE_REGEX="N{8,}"   # pattern for 8 or more consecutive Ns

# Clear or create output file
> "$OUTPUT_FILE"

echo "File_Name    Reads_with_8+_Ns" >> "$OUTPUT_FILE"
echo "--------------------------------" >> "$OUTPUT_FILE"

# Loop through the first 10 fastq.gz files
for FILE in $(ls "$INPUT_DIR"/*.fastq.gz | head -n 10); do
    BASENAME=$(basename "$FILE")

    # Count the number of reads (lines in sequence position of FASTQ)
    # that contain 8 or more consecutive Ns
    COUNT=$(gzip -cd "$FILE" \
        | awk 'NR % 4 == 2' \
        | grep -cE "$SEQUENCE_REGEX")

    echo "$BASENAME    $COUNT" >> "$OUTPUT_FILE"
    echo "Processed $BASENAME → $COUNT reads with 8+ consecutive Ns"
done

echo "Analysis complete. Results saved to $OUTPUT_FILE"
