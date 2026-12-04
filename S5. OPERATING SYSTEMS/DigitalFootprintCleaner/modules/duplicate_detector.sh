#!/bin/bash
# Module 3: Duplicate Filename Detector
# Finds files that share the same filename (contents are NOT compared).
# It never deletes anything.

echo ""
echo "--- Detect Duplicate Filenames ---"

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
echo "Scanning '$scan_dir' for duplicate filenames..."

# Step 1: list every file path
all_files=$(find "$scan_dir" -type f 2>/dev/null)

# Step 2: keep only the filename part, sort, and keep names that appear more than once
duplicate_names=$(printf '%s\n' "$all_files" | awk -F/ 'NF {print $NF}' | sort | uniq -d)

group_count=0

# Step 3: for each duplicated name, print every full path that has that name
if [ -n "$duplicate_names" ]; then
    while IFS= read -r name; do
        group_count=$((group_count + 1))
        echo ""
        echo "Group $group_count: $name"
        while IFS= read -r path; do
            if [ "$(basename "$path")" = "$name" ]; then
                echo "   $path"
            fi
        done <<< "$all_files"
    done <<< "$duplicate_names"
fi

if [ "$group_count" -eq 0 ]; then
    echo ""
    echo "No duplicate filenames found."
fi

echo ""
echo "Total duplicate groups found: $group_count"
echo "(Nothing was deleted.)"
