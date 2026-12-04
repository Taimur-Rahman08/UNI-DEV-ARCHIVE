#!/bin/bash
# Module 4: Large File Finder
# Finds files bigger than a size (in MB) chosen by the user.

echo ""
echo "--- Find Large Files ---"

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

read -r -p "Enter the minimum file size in MB: " min_mb || exit 0

# The size must be a whole number of 1 or more (digits only, not starting with 0)
case "$min_mb" in
    ""|*[!0-9]*|0*)
        echo "Error: please enter a whole number of 1 or more (example: 10)."
        exit 1
        ;;
esac

echo ""
echo "Scanning '$scan_dir' for files larger than ${min_mb} MB..."
echo ""

count=0

while IFS= read -r -d '' file; do
    size=$(du -h -- "$file" 2>/dev/null | cut -f1)
    printf "%-8s %s\n" "$size" "$file"
    count=$((count + 1))
done < <(find "$scan_dir" -type f -size +"${min_mb}"M -print0 2>/dev/null)

if [ "$count" -eq 0 ]; then
    echo "No files larger than ${min_mb} MB found."
fi

echo ""
echo "Total large files found: $count"
echo "(Nothing was deleted. Use option 5 to clean up.)"
