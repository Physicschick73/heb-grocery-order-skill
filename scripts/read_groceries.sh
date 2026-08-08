#!/usr/bin/env bash
# Export incomplete items from the Apple Reminders "Groceries" list.
# Usage:
#   read_groceries.sh              # human-readable
#   read_groceries.sh --json       # JSON array
#   read_groceries.sh --list NAME  # different list name
set -euo pipefail

LIST_NAME="Groceries"
FORMAT="text"

while [[ $# -gt 0 ]]; do
  case "$1" in
    --json) FORMAT="json"; shift ;;
    --list) LIST_NAME="${2:?}"; shift 2 ;;
    -h|--help)
      sed -n '2,7p' "$0"
      exit 0
      ;;
    *)
      echo "Unknown option: $1" >&2
      exit 2
      ;;
  esac
done

TMP_AS="$(mktemp)"
TMP_TSV="$(mktemp)"
cleanup() { rm -f "$TMP_AS" "$TMP_TSV"; }
trap cleanup EXIT

# Write AppleScript to a temp file to avoid shell quoting issues.
cat > "$TMP_AS" <<'APPLESCRIPT'
on run argv
  set listName to item 1 of argv
  tell application "Reminders"
    if not (exists list listName) then error "Reminders list not found: " & listName
    set linesOut to {}
    tell list listName
      set incomplete to reminders whose completed is false
      repeat with r in incomplete
        set itemName to name of r
        set itemNote to ""
        try
          set itemNote to body of r
          if itemNote is missing value then set itemNote to ""
        end try
        set end of linesOut to itemName & tab & itemNote
      end repeat
    end tell
    set AppleScript's text item delimiters to linefeed
    return linesOut as text
  end tell
end run
APPLESCRIPT

osascript "$TMP_AS" "$LIST_NAME" > "$TMP_TSV" || {
  echo "Failed to read Reminders list: $LIST_NAME" >&2
  exit 1
}

if [[ ! -s "$TMP_TSV" ]]; then
  if [[ "$FORMAT" == "json" ]]; then
    echo "[]"
  else
    echo "No incomplete items in Reminders list: $LIST_NAME"
  fi
  exit 0
fi

if [[ "$FORMAT" == "json" ]]; then
  python3 - "$TMP_TSV" <<'PY'
import json, sys
path = sys.argv[1]
items = []
with open(path, encoding="utf-8") as f:
    for line in f:
        line = line.rstrip("\n")
        if not line.strip():
            continue
        if "\t" in line:
            name, note = line.split("\t", 1)
        else:
            name, note = line, ""
        name = name.strip()
        note = (note or "").strip()
        if not name:
            continue
        items.append({"name": name, "note": note or None})
print(json.dumps(items, indent=2, ensure_ascii=False))
PY
else
  count=0
  while IFS=$'\t' read -r name note || [[ -n "${name:-}" ]]; do
    [[ -z "${name// /}" ]] && continue
    count=$((count + 1))
    if [[ -n "${note// /}" ]]; then
      printf "%s. %s  (note: %s)\n" "$count" "$name" "$note"
    else
      printf "%s. %s\n" "$count" "$name"
    fi
  done < "$TMP_TSV"
  echo "---"
  echo "List: $LIST_NAME | Incomplete: $count"
fi
