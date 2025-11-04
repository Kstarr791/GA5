## For each trial, I will be using DeepSeek AI and ChatGPT AI as comparisons. I have first copied the first 5 (R1 and R2) samples from the fastq folder of our Garrigos data into GA5 directory to use for the trials. 

# Trial 1 - Troubleshooting chmod and .gitignore issues

When trying to create a .gitignore file to exclude fastq files, I used the following commands:

```
/fs/ess/PAS2880/users/kstarr791/GA5/fastq/* > .gitignore
```

I got the following output:
```
/fs/ess/PAS2880/users/kstarr791/GA5/fastq/ERR10802863_R1.fastq.gz: Permission denied
```
Even after changing the permissions of the fastq files by using the commands

```
chmod u+w /fs/ess/PAS2880/users/kstarr791/GA5/fastq

chmod u+w /fs/ess/PAS2880/users/kstarr791/GA5/fastq/*
```

using ls -lh fastq/ I saw

```
-rw-r--r--+ 1 kstarr791 PAS1046 21M Nov  3 21:42 ERR10802863_R1.fastq.gz
``` 
with the file name in red. 

I still got the same error trying to add to the .gitignore, despite showing that I had write permissions for the files. The in-line help from Copilot suggested that I use chmod 755, which I am not familiar with, so I used this as the first question for DeepSeek AI.

My prompt:
```
in Ohio Supercomputer, what is chmod 755?
```

DeepSeek AI gave a long response, but in summary it said
```
The numbers in 755 are an octal (numeric) representation of permissions for three types of users:

The first digit (7) sets permissions for the file owner.

The second digit (5) sets permissions for the group.

The third digit (5) sets permissions for others (all other users on the system)

Permission	Symbol	Value
Read	r	4
Write	w	2
Execute	x	1
Here is the breakdown of 755:

7 (Owner): 4 (Read) + 2 (Write) + 1 (Execute) = Read, Write, Execute (rwx)

5 (Group): 4 (Read) + 0 + 1 (Execute) = Read and Execute (r-x)

5 (Others): 4 (Read) + 0 + 1 (Execute) = Read and Execute (r-x)
```

I followed up with:
```
Would using chmod 744 then give everyone but me (the user) read only permissions, and myself full permissions?
```

DeepSeek AI responded with
```
Yes, that's exactly correct!
 Comparison with chmod 755
744: Only you can execute/modify, others can only read

755: You can execute/modify, others can read AND execute
```

I ran the following command:
```
chmod 744 /fs/ess/PAS2880/users/kstarr791/GA5/fastq/*
``` 
after using ls -lh fastq/ to confirm the permissions were now:
```
-rwxr--r--+ 1 kstarr791 PAS1046 21M Nov  3 21:42 ERR10802863_R1.fastq.gz
``` 
and the file names are in green. I then tried again to create the .gitignore file:
```/fs/ess/PAS2880/users/kstarr791/GA5/fastq/* > .gitignore
```

but I again got an error:
```/fs/ess/PAS2880/users/kstarr791/GA5/fastq/ERR10802863_R1.fastq.gz: cannot execute binary file: Exec format error
```
Something is obviously going wrong. I followed up with DeepSeek AI:
```
I am trying to add some files to a .gitignore, but it was telling me that I did not have permission. I have changed the permissions of the files that I am trying to add by using chmod 744 on those files, and the permissions are now set to -rwxr--r--+ 1. I am now encountering a new issue when running command "fastq/* > .gitignore" : "bash: fastq/ERR10802863_R1.fastq.gz: cannot execute binary file: Exec format error" the permissions for the .gitignore itself are -rw-rw----+
 What is the problem and how do I fix it?
```
DeepSeek AI responded with:
```
Option 1: Add specific file patterns to .gitignore
bash
# Edit .gitignore and add these lines
echo "fastq/ERR10802863_R1.fastq.gz" >> .gitignore
echo "fastq/ERR10802863_R2.fastq.gz" >> .gitignore

Option 2: Ignore all FASTQ files in the fastq directory
bash
echo "fastq/*.fastq.gz" >> .gitignore

Option 3: Ignore the entire fastq directory
bash
echo "fastq/" >> .gitignore

Option 4: Use a text editor
bash
nano .gitignore
Then add the patterns you want to ignore.
```

I tried Option 3 above, and that worked. That was clearly an issue with me forgetting the proper command and some lack of insight into how .gitignore files work, rather than a permissions issue. I will now run the same prompts and follow-ups with ChatGPT AI to see how it compares. 


My prompt to ChatGPT AI:
```
in Ohio Supercomputer, what is chmod 755?
```

ChatGPT AI responded with:

```
This stands for change mode — it modifies the permission bits of a file or directory.

🔹 The number 755

This is an octal (base 8) representation of permissions.
Each digit represents access rights for:

Owner (user)

Group

Others (everyone else)

So, 755 means:

Who	Number	Binary	Permission	Meaning
Owner	7	111	rwx	read, write, execute
Group	5	101	r-x	read, execute
Others	5	101	r-x	read, execute
```
I followed up with:
```
Would using chmod 744 then give everyone but me (the user) read only permissions, and myself full permissions?
```

ChatGPT AI responded with:
```
Exactly right ✅ — that’s a perfect understanding.

Here’s how chmod 744 breaks down:

Who	Number	Binary	Permission	Meaning
Owner (user)	7	111	rwx	read, write, execute
Group	4	100	r--	read only
Others	4	100	r--	read only
```

I followed up again with:
```
I am trying to add some files to a .gitignore, but it was telling me that I did not have permission. I have changed the permissions of the files that I am trying to add by using chmod 744 on those files, and the permissions are now set to -rwxr--r--+ 1. I am now encountering a new issue when running command "fastq/* > .gitignore" : "bash: fastq/ERR10802863_R1.fastq.gz: cannot execute binary file: Exec format error" the permissions for the .gitignore itself are -rw-rw----+
 What is the problem and how do I fix it?
```

ChatGPT AI responded with:
```
Here’s what Bash is actually trying to do:

fastq/* expands into a list of files (like fastq/ERR10802863_R1.fastq.gz fastq/ERR10802863_R2.fastq.gz ...)

Bash sees that as a command — as if you’re trying to run those files as executables.

What You Probably Want

You’re trying to write a list of filenames into .gitignore, so Git ignores them.
To do that, you need to output the filenames as text, not try to execute them.

Here are correct ways to do that:

Option 1: Use ls
ls fastq/* > .gitignore


This lists the files inside fastq/ and writes that list to .gitignore.

Option 2: Use find
find fastq/ -type f > .gitignore


This is safer — it works recursively (includes subdirectories).

Option 3: Add pattern directly

If you just want Git to ignore everything in the fastq folder, it’s even simpler:

echo "fastq/" >> .gitignore
```

Both AIs were able to correctly identify my mistake and provide multiple solutions to fix the issue. 


# Trial 2

For Trial 2, I am prompting both AIs with this:

```
Write me a simple and efficient script that allows me to check through 10 different fastq.gz files one after another for the sequence "TGGGCGAAGCGCT" and report each time that sequence is encountered as well as which file it was found in. All the files  to be checked are in the relative path fastq/. I want the output dir to be created if it doesn't exist, and be called Trial2_<name of AI>_out
```

DeepSeek AI response:
it gave a long script option (with steps to make and save the script and make executable) and a one-liner option:

```
Here's a simple and efficient bash script to search for your sequence across multiple FASTQ files:

bash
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
🚀 How to Use This Script:
Save the script to a file (e.g., search_sequence.sh):

bash
nano search_sequence.sh
Copy and paste the script above.

Make it executable:

bash
chmod +x search_sequence.sh
Run the script:

bash
./search_sequence.sh
🔧 What This Script Does:
✅ Creates the Trial2_DeepSeek_out directory if it doesn't exist

✅ Processes each .fastq.gz file in the fastq/ directory

✅ Uses zcat to decompress and grep -c to count occurrences efficiently

✅ Reports results for each file in real-time

✅ Creates both detailed and summary output files

✅ Shows timestamps and total match count

📊 Sample Output:
text
Searching for sequence: TGGGCGAAGCGCT
Started at: Mon Dec 11 14:30:00 EST 2023
----------------------------------------
Processing: fastq/sample1.fastq.gz
  ✓ FOUND 3 occurrence(s) of 'TGGGCGAAGCGCT'
  ---
Processing: fastq/sample2.fastq.gz
  ✗ Sequence not found
  ---
...
Total matches across all files: 15
⚡ Alternative One-Liner Version:
If you prefer a quick one-liner for immediate use:

bash
mkdir -p Trial2_DeepSeek_out && for f in fastq/*.fastq.gz; do matches=$(zcat "$f" | grep -c "TGGGCGAAGCGCT"); [[ $matches -gt 0 ]] && echo "✓ $f: $matches matches" || echo "✗ $f: 0 matches"; done | tee Trial2_DeepSeek_out/results.txt
The full script is recommended as it's more robust and provides better organization of results!
```

I created and ran the script as instructed, and it worked without issue. The output dir was created as Trial2_DeepSeek_out and contained the results files, it even tallied the number of sequence matches per file.  Now it is time to see how ChatGPT AI handles the same prompt.

ChatGPT AI response:
```
Excellent — you’re asking for a small Bash script that:

Iterates through 10 .fastq.gz files in fastq/

Searches each file for the sequence "TGGGCGAAGCGCT"

Reports each match along with the filename

Creates an output directory Trial2_ChatGPT_out/ if it doesn’t exist

Writes results there

Here’s a clean, efficient, and readable version of that script 👇

🧬 Script: search_sequence.sh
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

✅ How to use

Save the script as search_sequence.sh

Make it executable:

chmod +x search_sequence.sh


Run it:

./search_sequence.sh

📁 Output

The directory Trial2_ChatGPT_out/ will be created if it doesn’t exist.

Each file with hits will generate a results file like:

Trial2_ChatGPT_out/ERR10802863_R1_hits.txt


containing lines from the FASTQ file where the sequence occurs.

A summary report:

Trial2_ChatGPT_out/sequence_hits_summary.txt


showing which files had hits and how many.
```

ChatGPT did name its script the same as DeepSeek, so I will rename it to search_sequence_ChatGPT.sh to avoid issues, and then run it as well. 

Both scripts worked well and had identical hits to that supplied sequence, but the DeepSeek version gave an output that, to  me, is easier to look at. However, the ChatGPT version created separate files for each fastq file that had hits, which could be useful in some situations, but could be unnecessary in others. Overall, both did a good job.

# Trial 3

For Trial 3, I am prompting both AIs with this:

```
Generate a script which contains a for loop that will run through all of the same 10 previous fastq files and check for a sequence with 8 or more consecutive Ns, report the file name and total number of consecutive N reads found and print it to a single file (called Trial3_<AI name>) that lists the following for each file checked: file name, number of consecutive Ns found
```

DeepSeek AI response:
```
Here's a script that will check for sequences with 8 or more consecutive Ns in your FASTQ files:

bash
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
🚀 How to Use This Script:
Save the script to a file (e.g., find_consecutive_Ns.sh):

bash
nano find_consecutive_Ns.sh
Make it executable:

bash
chmod +x find_consecutive_Ns.sh
Run the script:

bash
./find_consecutive_Ns.sh
📊 What This Script Does:
✅ Processes each .fastq.gz file in the fastq/ directory

✅ Searches for sequences with 8 or more consecutive Ns using the regex pattern N\{8,\}

✅ Reports results for each file in real-time

✅ Creates a clean output file (Trial3_DeepSeek) with:

File name

Count of reads with 8+ consecutive Ns

Total across all files

🔧 Alternative More Detailed Version:
If you want more detailed information about where the consecutive Ns occur:

bash
#!/bin/bash

output_file="Trial3_DeepSeek"
> "$output_file"

echo "File Name,Number of Reads with 8+ Consecutive Ns" >> "$output_file"
echo "==============================================" >> "$output_file"

total_all_files=0

for file in fastq/*.fastq.gz; do
    if [[ -f "$file" ]]; then
        echo "Processing: $file"
        
        # Extract just sequence lines (every 4th line starting from line 2)
        # and count sequences with 8+ consecutive Ns
        count=$(zcat "$file" | awk 'NR % 4 == 2' | grep -c "N\{8,\}")
        
        echo "$(basename "$file"),$count" >> "$output_file"
        total_all_files=$((total_all_files + count))
        
        echo "  Found $count reads with 8+ consecutive Ns"
        
        # Optional: Show actual sequences with consecutive Ns (for debugging)
        if [[ $count -gt 0 ]]; then
            echo "  Sample sequences with 8+ consecutive Ns:"
            zcat "$file" | awk 'NR % 4 == 2' | grep "N\{8,\}" | head -3 | while read seq; do
                echo "    - $seq"
            done
        fi
    fi
done

echo "==============================================" >> "$output_file"
echo "Total across all files,$total_all_files" >> "$output_file"

echo ""
echo "Results saved to: $output_file"
echo "Total reads with 8+ consecutive Ns: $total_all_files"
📋 Sample Output Format:
The Trial3_DeepSeek file will look like:

text
File Name,Number of Reads with 8+ Consecutive Ns
==============================================
sample1.fastq.gz,15
sample2.fastq.gz,0
sample3.fastq.gz,8
...
==============================================
Total across all files,42
💡 Key Features:
Efficient: Uses zcat to decompress on the fly and grep -c for fast counting

Clear output: Simple CSV-like format that's easy to read

Progress tracking: Shows which file is being processed in real-time

Total calculation: Provides sum across all files

The script will efficiently process all 10 FASTQ files and give you exactly the information you requested!
```

This script is a bit more advanced for me, but I created and ran the script as instructed, and it worked without issue. The output file Trial3_DeepSeek was created and contained the file names and counts of reads with 8 or more consecutive Ns. Now it is time to see how ChatGPT AI handles the same prompt.

ChatGPT AI response:
```
Perfect — you want a Bash script that:

Iterates through the same 10 .fastq.gz files in fastq/

Checks each for any stretch of 8 or more consecutive Ns (NNNNNNNN)

Counts how many reads (FASTQ entries) contain that pattern

Reports each filename and count into a single output file called
Trial3_ChatGPT

Here’s a simple, efficient solution:

🧬 Script: count_consecutive_Ns.sh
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

✅ How this works

awk 'NR % 4 == 2'
Extracts only the sequence lines from the FASTQ file (every 4th line, starting from line 2).
FASTQ format structure:

@read1
ACTGACTG...
+
IIIIIIII...


grep -cE "N{8,}"
Uses extended regex to count sequences that contain 8 or more consecutive Ns.

gzip -cd
Streams compressed data directly without creating temporary files.

Results are appended line by line to Trial3_ChatGPT, formatted as:

File_Name                     Reads_with_8+_Ns
--------------------------------
ERR10802863_R1.fastq.gz       27
ERR10802863_R2.fastq.gz       14
...

🧩 Usage
chmod +x count_consecutive_Ns.sh
./count_consecutive_Ns.sh

⚡ Optional Improvement

If you’d like the output aligned in neat columns (tabulated), replace the echo line inside the loop with:

printf "%-30s %10d\n" "$BASENAME" "$COUNT" >> "$OUTPUT_FILE"
```

Both scripts contained a for loop, as requested, and both scripts came up with identical values as the output in a single file. DeepSeek additionally tallied up the total number of reads with 8 or more consecutive Ns across all files, which ChatGPT did not. However, ChatGPT provided an optional improvement to format the output in neat columns, which is a nice touch. Overall, both scripts performed the task well.


# Trial 4





