#!/bin/bash
# Digital Footprint Cleaner - main controller
# This script shows the menu and calls the correct module.

# Find the folder where run.sh lives, so it works from any location
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MODULE_DIR="$SCRIPT_DIR/modules"

# Show the main menu
show_menu() {
    echo ""
    echo "========================================"
    echo "       DIGITAL FOOTPRINT CLEANER"
    echo "========================================"
    echo ""
    echo "1. Scan Empty Folders"
    echo "2. Find Temporary Files"
    echo "3. Detect Duplicate Filenames"
    echo "4. Find Large Files"
    echo "5. Cleanup Selected Files"
    echo "6. Exit"
    echo ""
    echo "========================================"
}

# Run one module by file name (example: empty_folder.sh)
run_module() {
    module_file="$MODULE_DIR/$1"
    if [ -f "$module_file" ]; then
        bash "$module_file"
    else
        echo "Error: module file not found: $module_file"
    fi
    echo ""
    read -r -p "Press Enter to return to the menu..." _ || exit 0
}

# Main loop: keeps showing the menu until the user chooses Exit
while true; do
    show_menu
    read -r -p "Enter your choice: " choice || { echo ""; echo "Goodbye!"; exit 0; }

    case "$choice" in
        1) run_module "empty_folder.sh" ;;
        2) run_module "temp_file_scanner.sh" ;;
        3) run_module "duplicate_detector.sh" ;;
        4) run_module "large_file_finder.sh" ;;
        5) run_module "cleanup_manager.sh" ;;
        6) echo "Goodbye!"; exit 0 ;;
        *) echo "Invalid choice. Please enter a number from 1 to 6." ;;
    esac
done
