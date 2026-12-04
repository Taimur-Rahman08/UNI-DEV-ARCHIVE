#!/bin/bash
# Module 2: Temporary File Scanner
# Finds files ending in .tmp .temp .bak .log. It never deletes anything.

echo ""
echo "--- Find Temporary Files ---"

read -r -p "Enter the directory to scan: " scan_dir || exit 0

if [ -z "$scan_dir" ]; then
    echo "Error: no directory entered."
    exit 1
fi

case "$scan_dir" in
    "~"|"~/"*) scan_dir="$HOME${scan_dir#\~}" ;;
esac

if [ ! -d "$scan_dir" ]; then
    echo "Error: '$scan_dir' is not a valid directory."
    exit 1
fi

if [ ! -r "$scan_dir" ]; then
    echo "Error: no permission to read '$scan_dir'."
    exit 1
fi

echo ""
echo "Scanning '$scan_dir' for .tmp, .temp, .bak and .log files..."
echo ""

count=0

while IFS= read -r -d '' file; do
    # du -h gives a human-readable size, cut keeps only the size part
    size=$(du -h -- "$file" 2>/dev/null | cut -f1)
    printf "%-8s %s\n" "$size" "$file"
    count=$((count + 1))
done < <(find "$scan_dir" -type f \( -name "*.tmp" -o -name "*.temp" -o -name "*.bak" -o -name "*.log" \) -print0 2>/dev/null)

if [ "$count" -eq 0 ]; then
    echo "No temporary files found."
fi

echo ""
echo "Total temporary files found: $count"
echo "(Nothing was deleted. Use option 5 to clean up.)"
