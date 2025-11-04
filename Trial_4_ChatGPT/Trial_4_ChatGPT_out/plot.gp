set terminal pdfcairo size 7,5 enhanced font 'Arial,10'
set output "Trial_4_ChatGPT.pdf"
set title "FASTQ Quality Summary: ERR10802863_R1.fastq.gz"
set style data histograms
set style fill solid 1.00 border -1
set boxwidth 0.7
set ylabel "Value"
set grid ytics
set key off
plot "Trial_4_ChatGPT_out/data.txt" using 2:xtic(1) title ""
