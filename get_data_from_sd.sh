#!/usr/bin/env bash

# Usage:
#   ./get_data_from_sd.sh                    -> alle Aufnahmen
#   ./get_data_from_sd.sh 2025-06-09         -> nur 9. Juni 2025
#   ./get_data_from_sd.sh 2025-06-08 2025-06-10  -> Bereich 8.-10. Juni 2025

DEST="$HOME/Videos/gopro-import"
DATE_FROM="$1"
DATE_TO="${2:-$1}"

[ -n "$DATE_FROM" ] && DATE_FROM=$(echo "$DATE_FROM" | tr '-' ':')
[ -n "$DATE_TO" ]   && DATE_TO=$(echo "$DATE_TO" | tr '-' ':')

mkdir -p "$DEST"

DIRS=$(find /media/$USER -maxdepth 4 -type d -name "1??GOPRO" 2>/dev/null)

if [ -z "$DIRS" ]; then
  echo "❌ Keine GoPro-Ordner gefunden"
  exit 1
fi

if [ -z "$DATE_FROM" ]; then
  echo "📂 Modus: ALLE Dateien kopieren"
else
  echo "📅 Modus: Filter $DATE_FROM bis $DATE_TO"
fi
echo "📍 Ziel: $DEST"
echo ""

TOTAL_FILES=0

for DIR in $DIRS; do
  echo "=================================="
  echo "📁 $DIR"
  echo "=================================="

  FILES=$(find "$DIR" -maxdepth 1 \( -name "*.MP4" -o -name "*.JPG" \) 2>/dev/null)

  if [ -z "$FILES" ]; then
    echo "  (keine Dateien)"
    continue
  fi

  if [ -n "$DATE_FROM" ]; then
    MATCHING=""
    while IFS= read -r f; do
      DATE=$(exiftool -CreateDate -s -s -s "$f" 2>/dev/null | awk '{print $1}')
      if [ -n "$DATE" ] && [[ "$DATE" > "$DATE_FROM" || "$DATE" == "$DATE_FROM" ]] && [[ "$DATE" < "$DATE_TO" || "$DATE" == "$DATE_TO" ]]; then
        MATCHING="$MATCHING$f"$'\n'
      fi
    done <<< "$FILES"
    FILES="$MATCHING"
  fi

  if [ -z "$FILES" ]; then
    echo "  (keine passenden Dateien für Datumsfilter)"
    continue
  fi

  COUNT=$(echo "$FILES" | grep -c .)
  echo "  → $COUNT Dateien werden kopiert"
  echo ""

  echo "$FILES" | grep . | rsync -av --progress --partial --files-from=- / "$DEST/"

  TOTAL_FILES=$((TOTAL_FILES + COUNT))
done

echo ""
echo "=================================="
echo "✅ FERTIG"
echo "=================================="
echo "Kopierte Dateien: $TOTAL_FILES"
echo "Ziel: $DEST"
du -sh "$DEST" 2>/dev/null
echo ""
echo "💡 Tipp: Dateisystem-Datum auf echtes Aufnahmedatum setzen mit:"
echo "   exiftool \"-FileModifyDate<CreateDate\" $DEST/*.MP4"