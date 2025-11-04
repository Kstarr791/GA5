#!/bin/bash

# Self-contained FASTQ Analysis Script with PDF Generation
# Analyzes: ERR10802863_R1.fastq.gz and generates Trial_4_DeepSeek.pdf

input_file="/fs/ess/PAS2880/users/kstarr791/GA5/fastq/ERR10802863_R1.fastq.gz"
output_pdf="Trial_4_DeepSeek.pdf"
temp_data="temp_analysis_data.txt"

# Check if input file exists
if [[ ! -f "$input_file" ]]; then
    echo "Error: Input file $input_file not found!"
    exit 1
fi

echo "Analyzing file: $input_file"

# Initialize counters
total_reads=0
total_length=0
total_gc=0
reads_with_n=0
qual_sum=0
qual_count=0

# Create a function to calculate quality score
calculate_quality() {
    local qual_line="$1"
    local sum=0
    local len=${#qual_line}
    
    for (( i=0; i<len; i++ )); do
        char="${qual_line:$i:1}"
        score=$(printf "%d" "'$char")
        score=$((score - 33))  # Convert from Phred+33
        sum=$((sum + score))
    done
    echo "scale=2; $sum / $len" | bc
}

# Process the FASTQ file
echo "Processing FASTQ file..."
line_count=0
current_read=""

zcat "$input_file" | while IFS= read -r line; do
    case $((line_count % 4)) in
        0)  # Header line
            current_read="$line"
            ;;
        1)  # Sequence line
            seq_length=${#line}
            total_length=$((total_length + seq_length))
            
            # Count GC content
            gc_count=$(echo "$line" | tr -d -c 'GCgc' | wc -c)
            gc_percent=$(echo "scale=2; ($gc_count / $seq_length) * 100" | bc 2>/dev/null || echo "0")
            total_gc=$(echo "scale=2; $total_gc + $gc_percent" | bc 2>/dev/null || echo "0")
            
            # Check for Ns
            if echo "$line" | grep -q "[Nn]"; then
                reads_with_n=$((reads_with_n + 1))
            fi
            ;;
        3)  # Quality line
            avg_qual=$(calculate_quality "$line")
            qual_sum=$(echo "scale=2; $qual_sum + $avg_qual" | bc 2>/dev/null || echo "0")
            qual_count=$((qual_count + 1))
            total_reads=$((total_reads + 1))
            ;;
    esac
    line_count=$((line_count + 1))
    
    # Progress indicator
    if [[ $((line_count % 40000)) -eq 0 ]]; then
        echo "  Processed $((line_count / 4)) reads..."
    fi
done

# Calculate final metrics
avg_length=$(echo "scale=2; $total_length / $total_reads" | bc 2>/dev/null || echo "0")
avg_gc=$(echo "scale=2; $total_gc / $total_reads" | bc 2>/dev/null || echo "0")
avg_quality=$(echo "scale=2; $qual_sum / $qual_count" | bc 2>/dev/null || echo "0")
n_percent=$(echo "scale=2; ($reads_with_n / $total_reads) * 100" | bc 2>/dev/null || echo "0")

# Save data to temporary file
cat > "$temp_data" << EOF
File: $(basename "$input_file")
Total Reads: $total_reads
Average Read Length: $avg_length
Average Quality Score: $avg_quality
GC Content: $avg_gc%
Reads Containing Ns: $reads_with_n ($n_percent%)
Analysis Date: $(date)
EOF

echo "Analysis complete!"
echo "=========================================="
cat "$temp_data"
echo "=========================================="

# Create R script for PDF generation
r_script="
library(ggplot2)
library(gridExtra)
library(pander)

# Read analysis results
data <- read.table('$temp_data', sep=':', strip.white=TRUE, fill=TRUE)
metrics <- setNames(data[,2], data[,1])

# Create PDF
pdf('$output_pdf', width=10, height=8)

# Title page
grid.newpage()
grid.text('FASTQ Quality Analysis Report', 
          gp=gpar(fontsize=20, fontface='bold'), 
          y=0.7)
grid.text(paste('File:', metrics['File']), 
          gp=gpar(fontsize=14), 
          y=0.6)
grid.text(paste('Generated:', metrics['Analysis Date']), 
          gp=gpar(fontsize=12), 
          y=0.5)

# Summary table
grid.newpage()
summary_data <- data.frame(
  Metric = c('Total Reads', 'Average Read Length', 
             'Average Quality Score', 'GC Content', 
             'Reads with Ns'),
  Value = c(metrics['Total Reads'], 
            paste0(metrics['Average Read Length'], ' bp'),
            metrics['Average Quality Score'],
            metrics['GC Content'],
            metrics['Reads Containing Ns'])
)

# Create table grob
tg <- tableGrob(summary_data, rows=NULL, 
                theme=ttheme_default(
                  core=list(bg_params=list(fill='lightblue', alpha=0.7)),
                  colhead=list(bg_params=list(fill='darkblue', alpha=0.8))
                ))

grid.arrange(
  grobTree(
    rectGrob(gp=gpar(fill='lightgray', alpha=0.5)),
    tg
  ),
  top='Quality Metrics Summary'
)

# Create visualizations
grid.newpage()

# Prepare data for bar plot
plot_data <- data.frame(
  Metric = c('Read Count', 'Avg Length', 'Quality', 'GC %', 'Reads with N'),
  Value = c(as.numeric(metrics['Total Reads']), 
            as.numeric(metrics['Average Read Length']),
            as.numeric(metrics['Average Quality Score']),
            as.numeric(sub('%', '', metrics['GC Content'])),
            as.numeric(strsplit(metrics['Reads Containing Ns'], ' ')[[1]][1])),
  Scale = c('count', 'bp', 'score', 'percent', 'count')
)

# Create bar plot
p1 <- ggplot(plot_data[1:2,], aes(x=Metric, y=Value, fill=Metric)) +
  geom_bar(stat='identity', alpha=0.7) +
  geom_text(aes(label=ifelse(Scale=='bp', 
                            paste(Value, Scale), 
                            format(Value, big.mark=','))), 
            vjust=-0.5) +
  labs(title='Basic Read Statistics', y='') +
  theme_minimal() +
  theme(legend.position='none')

p2 <- ggplot(plot_data[3:5,], aes(x=Metric, y=Value, fill=Metric)) +
  geom_bar(stat='identity', alpha=0.7) +
  geom_text(aes(label=ifelse(Metric=='GC %', 
                            paste(Value, '%'), 
                            format(Value, big.mark=','))), 
            vjust=-0.5) +
  labs(title='Quality and Content Metrics', y='') +
  theme_minimal() +
  theme(legend.position='none')

grid.arrange(p1, p2, ncol=2, 
             top=paste('FASTQ Analysis:', metrics['File']))

# Interpretation page
grid.newpage()
interpretation <- data.frame(
  Metric = c('Total Reads', 'Average Quality', 'GC Content', 'Reads with Ns'),
  Value = c(
    ifelse(as.numeric(metrics['Total Reads']) > 1000000, 'Excellent', 
           ifelse(as.numeric(metrics['Total Reads']) > 500000, 'Good', 'Low')),
    ifelse(as.numeric(metrics['Average Quality Score']) > 30, 'Excellent',
           ifelse(as.numeric(metrics['Average Quality Score']) > 20, 'Good', 'Poor')),
    ifelse(abs(as.numeric(sub('%', '', metrics['GC Content'])) - 50) < 10, 'Normal', 
           'Atypical'),
    ifelse(as.numeric(strsplit(metrics['Reads Containing Ns'], ' ')[[1]][3]) < 5, 'Good', 
           'High')
  )
)

tg_interpret <- tableGrob(interpretation, rows=NULL,
                         theme=ttheme_default(
                           core=list(bg_params=list(fill=c('lightgreen', 'lightyellow', 'lightblue', 'lightcoral')))
                         ))

grid.arrange(
  grobTree(
    rectGrob(gp=gpar(fill='lightgray', alpha=0.3)),
    tg_interpret
  ),
  top='Quality Assessment Interpretation'
)

dev.off()

print('PDF report generated successfully!')
"

# Check if R is available and generate PDF
if command -v Rscript &> /dev/null; then
    echo "Generating PDF report..."
    echo "$r_script" | Rscript -
    
    if [[ -f "$output_pdf" ]]; then
        echo ""
        echo "✅ SUCCESS: PDF report generated: $output_pdf"
        echo ""
        echo "Report contains:"
        echo "  - Quality metrics summary"
        echo "  - Visualizations of key metrics"
        echo "  - Quality assessment interpretation"
    else
        echo "Error: PDF generation failed"
    fi
else
    echo "Error: R is not available. Cannot generate PDF."
    echo "Analysis results saved to: $temp_data"
fi

# Clean up temporary file
rm -f "$temp_data"

echo ""
echo "Analysis completed!"