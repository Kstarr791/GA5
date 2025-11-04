#!/bin/bash
# FASTQ analysis for a single compressed file with auto PDF generation
# Author: ChatGPT
# Date: 2025-11-04

# ======= Configuration =======
INPUT_FILE="GA5/fastq/ERR10802863_R1.fastq.gz"
OUTPUT_DIR="Trial_4_ChatGPT_out"
PDF_REPORT="Trial_4_ChatGPT.pdf"

mkdir -p "$OUTPUT_DIR"

SUMMARY_FILE="$OUTPUT_DIR/summary.txt"
PLOT_DATA="$OUTPUT_DIR/data.txt"
PLOT_SCRIPT="$OUTPUT_DIR/plot.gp"

# ======= Compute statistics =======
echo "Analyzing $INPUT_FILE ..."

gzip -cd "$INPUT_FILE" | \
awk 'NR % 4 == 2 {
    read_count++
    len = length($0)
    total_length += len
    total_gc += gsub(/[GCgc]/, "")
    if ($0 ~ /N/) n_reads++
}
END {
    avg_len = (read_count > 0) ? total_length / read_count : 0
    gc_pct = (total_length > 0) ? (total_gc / total_length) * 100 : 0
    n_pct = (read_count > 0) ? (n_reads / read_count) * 100 : 0
    printf "Read Count: %d\nAverage Read Length: %.2f bp\nGC Content: %.2f%%\nReads Containing Ns: %d (%.2f%%)\n", \
        read_count, avg_len, gc_pct, n_reads, n_pct
}' > "$SUMMARY_FILE"

echo "✅ Summary written to $SUMMARY_FILE"

# ======= Prepare data for plotting =======
awk -F': ' '/Read Count/{read=$2}
            /Average Read Length/{len=$2}
            /GC Content/{gc=$2}
            /Reads Containing Ns/{split($2,a," "); n=a[1]}
            END {
                printf "Metric\tValue\nRead_Count\t%s\nAverage_Read_Length(bp)\t%s\nGC_Content(%%)\t%s\nReads_with_Ns\t%s\n", read, len, gc, n
            }' "$SUMMARY_FILE" > "$PLOT_DATA"

# ======= Generate PDF report =======
if command -v gnuplot >/dev/null 2>&1; then
    echo "gnuplot detected → generating bar chart PDF..."
    cat > "$PLOT_SCRIPT" <<EOF
set terminal pdfcairo size 7,5 enhanced font 'Arial,10'
set output "$PDF_REPORT"
set title "FASTQ Quality Summary: $(basename "$INPUT_FILE")"
set style data histograms
set style fill solid 1.00 border -1
set boxwidth 0.7
set ylabel "Value"
set grid ytics
set key off
plot "$PLOT_DATA" using 2:xtic(1) title ""
EOF
    gnuplot "$PLOT_SCRIPT"
    echo "PDF report created: $PDF_REPORT"
else
    echo "gnuplot not found → generating text-only PDF..."
    if command -v enscript >/dev/null 2>&1 && command -v ps2pdf >/dev/null 2>&1; then
        enscript "$SUMMARY_FILE" -p - | ps2pdf - "$PDF_REPORT"
        echo "Text-only PDF report created: $PDF_REPORT"
    else
        echo "⚠️ Neither gnuplot nor enscript+ps2pdf are available."
        echo "Summary file is available at: $SUMMARY_FILE"
    fi
fi

echo "Analysis complete."
