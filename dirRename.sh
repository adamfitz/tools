
#!/bin/bash

# Replace periods in directory names with spaces.
#
# Default: Dry run (prints changes only).
# --apply:  Actually perform the renames.
#
# Usage:
#   ./mangaDirectoryNameFix.sh
#   ./mangaDirectoryNameFix.sh /mnt/storage/manga
#   ./mangaDirectoryNameFix.sh /mnt/storage/manga --apply

set -euo pipefail

DRY_RUN=true
TARGET_DIR="."

for arg in "$@"; do
    case "$arg" in
        --apply)
            DRY_RUN=false
            ;;
        --help|-h)
            echo "Usage: $0 [directory] [--apply]"
            echo "Default mode is dry run."
            exit 0
            ;;
        -*)
            echo "Unknown option: $arg" >&2
            exit 1
            ;;
        *)
            if [[ "$TARGET_DIR" != "." ]]; then
                echo "Error: Only one directory can be specified." >&2
                exit 1
            fi
            TARGET_DIR="$arg"
            ;;
    esac
done

if [[ ! -d "$TARGET_DIR" ]]; then
    echo "Error: Directory does not exist: $TARGET_DIR" >&2
    exit 1
fi

# Process directories immediately inside the target directory.
while IFS= read -r -d '' DIR; do

    DIR_NAME=$(basename "$DIR")

    # Replace all periods with spaces.
    NEW_NAME="${DIR_NAME//./ }"

    # Skip directories without periods.
    [[ "$DIR_NAME" == "$NEW_NAME" ]] && continue

    NEW_PATH="$(dirname "$DIR")/$NEW_NAME"

    # Avoid overwriting existing directories or files.
    if [[ -e "$NEW_PATH" || -L "$NEW_PATH" ]]; then
        if [[ "$DRY_RUN" == false ]]; then
            echo "SKIPPED (destination exists): $(printf '%q' "$DIR_NAME")" >&2
        fi
        continue
    fi

    if [[ "$DRY_RUN" == true ]]; then
        # Dry run: ONLY print the proposed changes.
        printf '%q -> %q\n' "$DIR_NAME" "$NEW_NAME"
    else
        mv -- "$DIR" "$NEW_PATH"
        echo "Renamed: $DIR_NAME -> $NEW_NAME"
    fi

done < <(find "$TARGET_DIR" -mindepth 1 -maxdepth 1 -type d -print0)
