#!/bin/bash

# Findet automatisch alle GoPro-Ordner auf gemounteten Medien
DIRS=$(find /media/$USER -maxdepth 4 -type d -name "1??GOPRO" 2>/dev/null)

if [ -z "$DIRS" ]; then
  echo "❌ Keine GoPro-Ordner gefunden in /media/$USER/"
  exit 1
fi

for DIR in $DIRS; do
  echo "=================================="
  echo "=== $DIR ==="
  echo "=================================="
  echo "MP4: $(ls $DIR/*.MP4 2>/dev/null | wc -l)"
  echo "JPG: $(ls $DIR/*.JPG 2>/dev/null | wc -l)"
  echo ""
  echo "Aufnahmen pro Tag:"
  exiftool -CreateDate -s -s -s $DIR/*.MP4 2>/dev/null | awk '{print $1}' | sort | uniq -c
  echo ""
  echo "Größe: $(du -sh $DIR 2>/dev/null | cut -f1)"
  echo ""
done
OUTER

chmod +x ~/check-sd.sh