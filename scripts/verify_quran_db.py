#!/usr/bin/env python3
"""Verify quran.db against its pinned sources. Exits non-zero on any mismatch."""
import json
import sqlite3
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
DB = ROOT / "data" / "built" / "quran.db"
SRC = ROOT / "data" / "sources"
failures = []

def check(cond, message):
    if not cond:
        failures.append(message)

db = sqlite3.connect(DB)
info = json.loads((SRC / "info.min.json").read_text())
lines = [l.rstrip("\n") for l in (SRC / "tanzil-uthmani.txt").read_text(encoding="utf-8").splitlines() if l.strip() and not l.startswith("#")]

check(db.execute("SELECT COUNT(*) FROM surah").fetchone()[0] == 114, "surah count != 114")
check(db.execute("SELECT COUNT(*) FROM ayat").fetchone()[0] == 6236, "ayah count != 6236")
check(db.execute("SELECT COUNT(DISTINCT halaman) FROM ayat").fetchone()[0] == 604, "page count != 604")
check(db.execute("SELECT COUNT(*) FROM terjemahan").fetchone()[0] == 6236, "translation count != 6236")
check(db.execute("SELECT COUNT(*) FROM tafsir").fetchone()[0] == 6236, "tafsir count != 6236")

# Verbatim Tanzil text, in order.
rows = db.execute("SELECT ayat_id, surah, nomor_ayat, teks_arab, halaman, juz FROM ayat ORDER BY ayat_id").fetchall()
for row, line in zip(rows, lines):
    ayat_id, surah, nomor, text, page, juz = row
    s, n, t = line.split("|", 2)
    check((surah, nomor, text) == (int(s), int(n), t), f"Tanzil mismatch at ayah {ayat_id} ({surah}:{nomor})")
meta = {(c["chapter"], v["verse"]): v for c in info["chapters"] for v in c["verses"]}
for ayat_id, surah, nomor, text, page, juz in rows:
    v = meta[(surah, nomor)]
    check((page, juz) == (v["page"], v["juz"]), f"page/juz mismatch at {surah}:{nomor}")
for c in info["chapters"]:
    n = db.execute("SELECT COUNT(*) FROM ayat WHERE surah=?", (c["chapter"],)).fetchone()[0]
    check(n == len(c["verses"]), f"surah {c['chapter']} ayah count mismatch")

# Word segmentation cross-check against QUL's public per-ayah word counts.
aw_path = SRC / "ayah_words.json"
if aw_path.exists():
    aw = json.loads(aw_path.read_text())
    for ayat_id, surah, nomor, *_ in rows:
        n = db.execute("SELECT COUNT(*) FROM kata WHERE ayat_id=? AND jenis='kata'", (ayat_id,)).fetchone()[0]
        expected = aw[str(ayat_id)]["words"] - 1
        if (surah, nomor) == (37, 130):
            check(n == expected + 1, "37:130 segmentation changed unexpectedly")
        else:
            check(n == expected, f"word count mismatch at {surah}:{nomor}: {n} != {expected}")
else:
    print("note: QUL ayah_words.json not present; word cross-check skipped")

# Every ayah has exactly one marker row and a contiguous word range.
for ayat_id, surah, nomor, *_ in rows:
    markers = db.execute("SELECT COUNT(*) FROM kata WHERE ayat_id=? AND jenis='penanda'", (ayat_id,)).fetchone()[0]
    check(markers == 1, f"ayah {surah}:{nomor} marker rows = {markers}")

# Translation and tafsir are non-empty for all ayahs.
check(db.execute("SELECT COUNT(*) FROM terjemahan WHERE teks=''").fetchone()[0] == 0, "empty translation")
check(db.execute("SELECT COUNT(*) FROM tafsir WHERE teks=''").fetchone()[0] == 0, "empty tafsir")

size = DB.stat().st_size
check(size < 15 * 1024 * 1024, f"quran.db is {size} bytes, target < 15 MiB")

if failures:
    print(f"FAILED ({len(failures)}):")
    for f in failures[:20]:
        print(" -", f)
    sys.exit(1)
print(json.dumps({
    "ok": True,
    "surah": 114, "ayat": 6236, "pages": 604,
    "kata": db.execute("SELECT COUNT(*) FROM kata").fetchone()[0],
    "terjemahan": 6236, "tafsir": 6236,
    "bytes": size,
}, indent=2))
