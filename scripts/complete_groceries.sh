#!/usr/bin/env bash
# Mark one or more incomplete Groceries reminders as completed (exact name match).
# Usage:
#   complete_groceries.sh "Milk" "Sugar"
#   complete_groceries.sh --list Groceries "Milk"
set -euo pipefail

LIST_NAME="Groceries"
NAMES=()

while [[ $# -gt 0 ]]; do
  case "$1" in
    --list) LIST_NAME="${2:?}"; shift 2 ;;
    -h|--help)
      echo "Usage: complete_groceries.sh [--list NAME] \"Item 1\" [\"Item 2\" ...]"
      exit 0
      ;;
    *)
      NAMES+=("$1")
      shift
      ;;
  esac
done

if [[ ${#NAMES[@]} -eq 0 ]]; then
  echo "Pass at least one reminder name to complete." >&2
  exit 2
fi

# Build AppleScript list of names
AS_NAMES=""
for n in "${NAMES[@]}"; do
  # Escape backslashes and quotes for AppleScript string
  esc=${n//\\/\\\\}
  esc=${esc//\"/\\\"}
  if [[ -z "$AS_NAMES" ]]; then
    AS_NAMES="\"$esc\""
  else
    AS_NAMES+=", \"$esc\""
  fi
done

osascript <<EOF
set targetNames to {$AS_NAMES}
set completedCount to 0
set missing to {}
tell application "Reminders"
  if not (exists list "$LIST_NAME") then error "List not found: $LIST_NAME"
  tell list "$LIST_NAME"
    repeat with targetName in targetNames
      set matched to false
      set candidates to (reminders whose name is (targetName as text) and completed is false)
      repeat with r in candidates
        set completed of r to true
        set completedCount to completedCount + 1
        set matched to true
      end repeat
      if not matched then set end of missing to (targetName as text)
    end repeat
  end tell
end tell
set msg to "Completed: " & completedCount
if (count of missing) > 0 then
  set AppleScript's text item delimiters to ", "
  set msg to msg & " | Not found incomplete: " & (missing as text)
end if
return msg
EOF
