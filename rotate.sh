#!/bin/bash
cd "$1" || exit 1

for file in *.MOV *.mov *.MP4 *.mp4; do
  [ -e "$file" ] || continue
  
  echo "---"
  echo "Checking: $file"
  rotation=$(ffprobe -v error -select_streams v:0 -show_entries stream_side_data=rotation -of default=noprint_wrappers=1:nokey=1 "$file" 2>/dev/null | head -n1)
  echo "Detected rotation: '$rotation'"
  
  if [ "$rotation" = "90" ] || [ "$rotation" = "-90" ] || [ "$rotation" = "270" ] || [ "$rotation" = "-270" ]; then
    echo "Drehe: $file (Rotation: ${rotation}°)"
    ffmpeg -i "$file" -vf "transpose=2" -metadata:s:v rotate=0 -c:v libx264 -crf 18 -preset slow -c:a copy "temp_$file" && mv "temp_$file" "$file"
  else
    echo "Überspringe: $file (no rotation or unsupported value)"
  fi
done