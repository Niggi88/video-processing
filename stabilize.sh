#!/bin/bash

# Video Stabilizer mit ffmpeg vidstab
# Usage: ./stabilize.sh input.mp4 [output.mp4]

if [ -z "$1" ]; then
    echo "Usage: $0 input.mp4 [output.mp4]"
    exit 1
fi

INPUT="$1"
OUTPUT="${2:-${INPUT%.*}_stabilized.mp4}"
TRANSFORMS="/tmp/transforms_$$.trf"

echo "=== Analysiere: $INPUT ==="
ffmpeg -i "$INPUT" -vf "vidstabdetect=shakiness=8:accuracy=15:result=$TRANSFORMS" -f null - 2>&1 | grep -E "frame|vidstab"

echo ""
echo "=== Stabilisiere ==="
ffmpeg -i "$INPUT" -vf "vidstabtransform=input=$TRANSFORMS:smoothing=15:crop=black" -c:a copy "$OUTPUT"

rm -f "$TRANSFORMS"

echo ""
echo "=== Fertig: $OUTPUT ==="
