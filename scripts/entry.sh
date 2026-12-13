#!/usr/bin/env bash
set -euo pipefail

LOG_FILE="entries.md"
MAX_LINES=100
WEIGHTS=(20 12 12 11 10 9 8 7 5 4 2)

total=0
for w in "${WEIGHTS[@]}"; do
  total=$((total + w))
done

pick=$((RANDOM % total))
cum=0
count=0
for i in "${!WEIGHTS[@]}"; do
  cum=$((cum + WEIGHTS[$i]))
  if [ "$pick" -lt "$cum" ]; then
    count=$i
    break
  fi
done

if [ "$count" -eq 0 ]; then
  echo "Rest day (0 commits)"
  exit 0
fi

for ((n = 1; n <= count; n++)); do
  ts="$(date -u +'%Y-%m-%dT%H:%M:%SZ')"
  echo "- $ts: journal entry #$n" >> "$LOG_FILE"
  if [ -f "$LOG_FILE" ]; then
    tail -n "$MAX_LINES" "$LOG_FILE" > "${LOG_FILE}.tmp" && mv "${LOG_FILE}.tmp" "$LOG_FILE"
  fi
  git add "$LOG_FILE"
  git commit -m "entry: $ts"
done
