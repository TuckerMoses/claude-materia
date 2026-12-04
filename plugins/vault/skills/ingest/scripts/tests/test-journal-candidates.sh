#!/bin/bash
cd "$(dirname "$0")"; . ./helpers.sh
SCRIPT=../journal-candidates
V=$(new_vault)
TODAY=$(date +%F); OLD1="2026-01-02"; OLD2="2026-01-03"
printf 'morning thought\n' > "$V/journal/$OLD1.md"                             # closed, unmarked, no frontmatter
printf -- '---\ningested: true\n---\nprocessed\n' > "$V/journal/$OLD2.md"      # closed, marked
printf 'today thought\n' > "$V/journal/$TODAY.md"                              # open day
printf 'not a day file\n' > "$V/journal/some-topical-note.md"                  # squatter
touch -t 202601022300 "$V/journal/$OLD1.md"                                    # last written long ago: settled
closed() { python3 -c 'import json,sys; print(" ".join(json.load(sys.stdin)[sys.argv[1]]))' "$1"; }
OUT=$(python3 "$SCRIPT" "$V")
assert_eq "closed is the unmarked, settled past" "journal/$OLD1.md" "$(echo "$OUT" | closed closed)"
assert_eq "nothing settling" "" "$(echo "$OUT" | closed settling)"
OLD3="2026-01-04"; printf 'still arriving\n' > "$V/journal/$OLD3.md"            # closed by date, written just now
OUT4=$(python3 "$SCRIPT" "$V")
assert_eq "a just-written past day is settling, not closed" "journal/$OLD3.md" "$(echo "$OUT4" | closed settling)"
assert_eq "and closed leaves it out" "journal/$OLD1.md" "$(echo "$OUT4" | closed closed)"
assert_eq "--settle 0 turns the guard off" "journal/$OLD1.md journal/$OLD3.md" "$(python3 "$SCRIPT" "$V" --settle 0 | closed closed)"
rm "$V/journal/$OLD3.md"
assert_eq "marked past excluded" "" "$(echo "$OUT" | grep -o "$OLD2" || true)"
assert_eq "today excluded without flag" "" "$(echo "$OUT" | grep -o "$TODAY" || true)"
assert_eq "squatter excluded" "" "$(echo "$OUT" | grep -o "some-topical" || true)"
OUT2=$(python3 "$SCRIPT" "$V" --today)
assert_contains "today included with --today" "journal/$TODAY.md" "$OUT2"
OUT3=$(python3 "$SCRIPT" "/nonexistent/vault" 2>&1 || true)
assert_contains "loud failure on bad vault" "not found" "$OUT3"
finish
