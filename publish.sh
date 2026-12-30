#!/bin/bash
# Salin hunting-vonny.html dan folder gambar aset/ dari iCloud ke repo ini lalu unggah bila berubah.
set -eu
export PATH="/usr/local/bin:/opt/homebrew/bin:/usr/bin:/bin"
DIR="${HV_SUMBER:-$HOME/Library/Mobile Documents/com~apple~CloudDocs/Downloads Macbook Ridho/PROJECT/AFFILIATE}"
SRC="$DIR/hunting-vonny.html"
cd "$(dirname "$0")"
sleep 5   # tunggu file selesai ditulis
[ -s "$SRC" ] && tail -c 200 "$SRC" | grep -qi '</html>' || { echo "$(date): file sumber belum lengkap, dilewati"; exit 0; }
# Gambar suasana disalin lebih dulu supaya halaman tidak pernah tayang tanpa gambarnya.
if [ -d "$DIR/aset" ]; then
  mkdir -p aset
  cp "$DIR"/aset/*.webp aset/ || { echo "$(date): gambar belum bisa dibaca, dilewati"; exit 0; }
fi
if grep -q 'aset/studio-' "$SRC" && [ ! -s aset/studio-siang.webp ]; then echo "$(date): gambar suasana belum ada, dilewati"; exit 0; fi
sed 's|<head>|<head>\
<meta name="robots" content="noindex, nofollow">|' "$SRC" > index.html
git add index.html
[ -d aset ] && git add aset
if ! git diff --cached --quiet; then
  git commit -q -m "update halaman $(date '+%F %H:%M')" -m "Co-Authored-By: RuFlo <ruv@ruv.net>"
fi
if git remote get-url origin >/dev/null 2>&1; then
  git push -q -u origin main && echo "$(date): terunggah"
fi
