#!/bin/bash
# Module 1: Empty Folder Detector
# Finds empty folders. It never deletes anything.

echo ""
echo "--- Scan Empty Folders ---"

# Ask for the directory and check it
read -r -p "Enter the directory to scan: " scan_dir || exit 0

if [ -z "$scan_dir" ]; then
    echo "Error: no directory entered."
    exit 1
fi

# Allow ~ as a shortcut for the home folder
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
echo "Scanning '$scan_dir' for empty folders..."
echo ""

count=0

# -print0 and read -d '' make filenames with spaces work correctly
while IFS= read -r -d '' folder; do
    echo "$folder"
    count=$((count + 1))
done < <(find "$scan_dir" -mindepth 1 -type d -empty -print0 2>/dev/null)

if [ "$count" -eq 0 ]; then
    echo "No empty folders found."
fi

echo ""
echo "Total empty folders found: $count"
echo "(Nothing was deleted. Use option 5 to clean up.)"
