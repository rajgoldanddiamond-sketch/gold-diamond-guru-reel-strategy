#!/usr/bin/env bash
# Makes a small, phone-friendly review copy (under 32 MB). The original is not touched.
# Usage: ./make_review_copy.sh "KTV06_final.mp4"  ->  KTV06_final_review.mp4
set -euo pipefail
in="$1"; out="${in%.*}_review.mp4"
dur=$(ffprobe -v error -show_entries format=duration -of csv=p=0 "$in")
# Share about 26 MB across the length, never above 1500 kbit/s of video.
kbps=$(awk -v d="$dur" 'BEGIN{v=26*8000/d-96; if(v>1500)v=1500; if(v<200){print "Too long for a review copy" > "/dev/stderr"; exit 1} print int(v)}')
ffmpeg -v error -y -i "$in" -vf "scale=720:720:force_original_aspect_ratio=increase:force_divisible_by=2" \
  -c:v libx264 -preset medium -b:v "${kbps}k" -maxrate "$((kbps*3/2))k" -bufsize "$((kbps*2))k" \
  -pix_fmt yuv420p -c:a aac -b:a 96k -movflags +faststart "$out"
ls -lh "$out"
