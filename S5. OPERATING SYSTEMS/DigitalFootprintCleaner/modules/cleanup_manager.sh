#!/bin/bash
# Module 5: Safe Cleanup Manager
# Deletes files or EMPTY folders, but only after the user confirms each one.
# Safety rules:
#   - only items inside the directory the user selected can be deleted
#   - critical system directories are blocked
#   - non-empty folders are never deleted

# Return 0 (true) if the path is a protected system location
is_critical_path() {
    case "$1" in
        / | /bin | /boot | /dev | /etc | /lib | /lib32 | /lib64 | /opt | /proc | /root | \
        /run | /sbin | /srv | /sys | /usr | /var | /home | /Users | /System | /Library | \
        /Applications | /c | /c/Users | "/c/Windows" | "/c/Program Files")
            return 0 ;;
        /bin/* | /boot/* | /dev/* | /etc/* | /lib/* | /lib32/* | /lib64/* | /opt/* | \
        /proc/* | /root/* | /run/* | /sbin/* | /srv/* | /sys/* | /usr/* | /var/* | \
        /System/* | /Library/* | /Applications/* | \
        "/c/Windows"/* | "/c/Program Files"/* | "/c/Program Files (x86)"/* | \
        /mnt/c/Windows | /mnt/c/Windows/* | "/mnt/c/Program Files"/*)
            return 0 ;;
    esac
    return 1
}

# Check one item before deleting. Return 0 only if it is safe.
is_safe_to_delete() {
    item="$1"

    # Must be inside the selected directory (not the directory itself)
    case "$item" in
        "$base_dir"/*) ;;
        *) echo "Blocked: '$item' is outside the selected directory."; return 1 ;;
    esac

    # No tricks like /../ in the path
    case "$item" in
        */../* | */..)
            echo "Blocked: path contains '..'."; return 1 ;;
    esac

    if is_critical_path "$item"; then
        echo "Blocked: '$item' is a protected system location."
        return 1
    fi

    # Never follow symbolic links
    if [ -L "$item" ]; then
        echo "Blocked: '$item' is a symbolic link."
        return 1
    fi

    return 0
}

# Delete one item (file or empty folder) and print success/failure
delete_item() {
    item="$1"

    if ! is_safe_to_delete "$item"; then
        return 1
    fi

    if [ -d "$item" ]; then
        # Never delete non-empty folders
        if [ -n "$(ls -A -- "$item" 2>/dev/null)" ]; then
            echo "Blocked: folder is not empty: $item"
            return 1
        fi
        error_text=$(rmdir -- "$item" 2>&1)
    elif [ -f "$item" ]; then
        error_text=$(rm -- "$item" 2>&1)
    else
        echo "Failed: item no longer exists: $item"
        return 1
    fi

    if [ $? -eq 0 ]; then
        echo "SUCCESS: deleted $item"
        return 0
    else
        echo "FAILED: could not delete $item"
        echo "Reason: $error_text"
        return 1
    fi
}

echo ""
echo "--- Cleanup Selected Files ---"

# ---------- Step 1: choose the directory ----------
read -r -p "Enter the directory to clean: " scan_dir || exit 0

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

# Get the full real path so safety checks are reliable
base_dir=$(cd -- "$scan_dir" 2>/dev/null && pwd -P)
if [ -z "$base_dir" ]; then
    echo "Error: cannot open '$scan_dir' (permission denied?)."
    exit 1
fi

if is_critical_path "$base_dir"; then
    echo "Blocked: '$base_dir' is a protected system directory. Choose another one."
    exit 1
fi

# ---------- Step 2: choose what to look for ----------
echo ""
echo "What do you want to clean in '$base_dir'?"
echo "1. Empty folders"
echo "2. Temporary files (.tmp .temp .bak .log)"
echo "3. Large files"
echo "4. Cancel"
read -r -p "Enter your choice: " clean_choice || exit 0

items=()

case "$clean_choice" in
    1)
        while IFS= read -r -d '' found; do
            items+=("$found")
        done < <(find "$base_dir" -mindepth 1 -type d -empty -print0 2>/dev/null)
        ;;
    2)
        while IFS= read -r -d '' found; do
            items+=("$found")
        done < <(find "$base_dir" -type f \( -name "*.tmp" -o -name "*.temp" -o -name "*.bak" -o -name "*.log" \) -print0 2>/dev/null)
        ;;
    3)
        read -r -p "Enter the minimum file size in MB: " min_mb || exit 0
        case "$min_mb" in
            ""|*[!0-9]*|0*)
                echo "Error: please enter a whole number of 1 or more (example: 10)."
                exit 1
                ;;
        esac
        while IFS= read -r -d '' found; do
            items+=("$found")
        done < <(find "$base_dir" -type f -size +"${min_mb}"M -print0 2>/dev/null)
        ;;
    4)
        echo "Cleanup cancelled."
        exit 0
        ;;
    *)
        echo "Invalid choice. Cleanup cancelled."
        exit 1
        ;;
esac

total_items=${#items[@]}

if [ "$total_items" -eq 0 ]; then
    echo ""
    echo "Nothing found to clean."
    exit 0
fi

# ---------- Step 3: let the user pick items to delete ----------
deleted_count=0

while true; do
    echo ""
    echo "Items found (deleted items are hidden):"
    shown=0
    for ((i = 0; i < total_items; i++)); do
        if [ -n "${items[$i]}" ]; then
            echo "  $((i + 1)). ${items[$i]}"
            shown=$((shown + 1))
        fi
    done

    if [ "$shown" -eq 0 ]; then
        echo "  (no items left)"
        break
    fi

    echo ""
    read -r -p "Enter the number of the item to delete (0 to finish): " number || break

    case "$number" in
        ""|*[!0-9]*)
            echo "Invalid input. Please enter a number."
            continue
            ;;
    esac

    if [ "$number" -eq 0 ]; then
        break
    fi

    if [ "$number" -lt 1 ] || [ "$number" -gt "$total_items" ]; then
        echo "Invalid number. Choose between 1 and $total_items."
        continue
    fi

    index=$((number - 1))
    chosen="${items[$index]}"

    if [ -z "$chosen" ]; then
        echo "That item was already deleted."
        continue
    fi

    echo "You selected: $chosen"
    read -r -p "Are you sure you want to delete it? (y/n): " answer || break

    case "$answer" in
        y|Y|yes|YES)
            if delete_item "$chosen"; then
                items[$index]=""
                deleted_count=$((deleted_count + 1))
            fi
            ;;
        *)
            echo "Skipped. Nothing was deleted."
            ;;
    esac
done

echo ""
echo "Cleanup finished. Items deleted: $deleted_count"
