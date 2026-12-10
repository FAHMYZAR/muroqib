#!/usr/bin/env bash
# Fetch and verify the pinned data sources used by build_quran_db.py.
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p data/sources

fetch() { # url path sha256
  local url="$1" path="$2" sha="$3"
  if [ ! -f "$path" ]; then
    curl -fL --retry 3 -o "$path.tmp" "$url"
    mv "$path.tmp" "$path"
  fi
  echo "$sha  $path" | sha256sum -c -
}

# Tanzani Uthmani text (CC BY 3.0), downloaded from the official Tanzil export form.
fetch "https://tanzil.net/pub/download/index.php?quranType=uthmani&outType=txt-2&agree=true&marks=true&sajdah=true&alef=true&rub=false&laa=false&stanween=true" \
  data/sources/tanzil-uthmani.txt b9027e22eb7e69d326f1eb7467fed8b7bc1eccbe1a894887ed2b3feb4ef5fc90
# Ayah metadata: page/juz/line (Quran.com-derived metadata distributed by fawazahmed0/quran-api).
fetch "https://cdn.jsdelivr.net/gh/fawazahmed0/quran-api@1/info.min.json" \
  data/sources/info.min.json 44bd3c0564927b476736ef5239281de0291b305199254d61a9bcc420fe39250a
# QUL public per-ayah word counts (used only to cross-check segmentation).
fetch "https://raw.githubusercontent.com/TarteelAI/quranic-universal-library/main/scripts/ayah_words.json" \
  data/sources/ayah_words.json 62eb8f3fba05501978fc99687d04c16799ed363b2f64c91c1c498de90915d2bc
# Indonesian translation + tafsir (MIT dataset, renomureza/quran-api-id).
fetch "https://raw.githubusercontent.com/renomureza/quran-api-id/main/src/data/quran.json" \
  data/sources/quran-api-id.json f3e77016664baba34cf87d6764051b425bea99f5a64f0313a868170c15d2b90e
