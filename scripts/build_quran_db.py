#!/usr/bin/env python3
"""Build the compact read-only Quran database from pinned public sources.

Sources:
- Tanzil Uthmani text (CC BY 3.0): data/sources/tanzil-uthmani.txt
- Ayah/page/juz/line metadata: data/sources/info.min.json
- Indonesian translation and tafsir wajiz: data/sources/quran-api-id.json
"""
import hashlib
import json
import re
import sqlite3
import unicodedata
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SRC = ROOT / "data" / "sources"
OUT = ROOT / "data" / "built" / "quran.db"
OUT.parent.mkdir(parents=True, exist_ok=True)

info = json.loads((SRC / "info.min.json").read_text())
qapi = json.loads((SRC / "quran-api-id.json").read_text())
lines = [l.rstrip("\n") for l in (SRC / "tanzil-uthmani.txt").read_text(encoding="utf-8").splitlines() if l.strip() and not l.startswith("#")]
assert len(lines) == 6236, len(lines)
meta = {(c["chapter"], v["verse"]): (c, v) for c in info["chapters"] for v in c["verses"]}
assert len(meta) == 6236, len(meta)

PAUSE = set("ۣۖۗۘۙۚۛۜ۟۠ۡۢۤۥۦۧۨ۩۪ۭ۫۬")
BASMALAH = "بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ"

def plain(s: str) -> str:
    s = re.sub(r"[\u0610-\u061a\u064b-\u065f\u0670\u06d6-\u06ed\u06df\u06e0\u06e2\u06e3\u06e5\u06e6]", "", s)
    return (s.replace("ٱ", "ا").replace("أ", "ا").replace("إ", "ا").replace("آ", "ا")
             .replace("ى", "ي").replace("ة", "ه").replace("ـ", "").replace("۝", ""))

def is_word(token: str) -> bool:
    return any(unicodedata.category(ch).startswith("L") for ch in token)

def content_words(ayah_text: str, surah: int, nomor: int):
    words = ayah_text.split()
    if surah != 1 and nomor == 1 and len(words) > 4 and plain(" ".join(words[:4])) == plain(BASMALAH):
        words = words[4:]
    return [w for w in words if is_word(w)]

if OUT.exists():
    OUT.unlink()
db = sqlite3.connect(OUT)
db.executescript("""
PRAGMA journal_mode=DELETE;
CREATE TABLE surah (nomor INTEGER PRIMARY KEY, nama_arab TEXT NOT NULL, nama_latin TEXT NOT NULL, arti_nama TEXT, jumlah_ayat INTEGER NOT NULL, tempat_turun TEXT, halaman_awal INTEGER NOT NULL);
CREATE TABLE ayat (ayat_id INTEGER PRIMARY KEY, surah INTEGER NOT NULL, nomor_ayat INTEGER NOT NULL, teks_arab TEXT NOT NULL, teks_polos TEXT NOT NULL, halaman INTEGER NOT NULL, juz INTEGER NOT NULL, hizb INTEGER, UNIQUE(surah, nomor_ayat));
CREATE TABLE kata (id INTEGER PRIMARY KEY, ayat_id INTEGER NOT NULL, urutan_di_ayat INTEGER NOT NULL, urutan_global INTEGER NOT NULL, teks TEXT NOT NULL, teks_polos TEXT NOT NULL, halaman INTEGER NOT NULL, baris INTEGER, jenis TEXT NOT NULL DEFAULT 'kata');
CREATE TABLE layout_baris (halaman INTEGER NOT NULL, baris INTEGER NOT NULL, kata_awal_id INTEGER, kata_akhir_id INTEGER, jenis TEXT NOT NULL, PRIMARY KEY(halaman, baris));
CREATE TABLE terjemahan (ayat_id INTEGER NOT NULL, bahasa TEXT NOT NULL, sumber TEXT NOT NULL, teks TEXT NOT NULL, PRIMARY KEY (ayat_id, bahasa, sumber));
CREATE TABLE tafsir (ayat_id INTEGER NOT NULL, sumber TEXT NOT NULL, teks TEXT NOT NULL, PRIMARY KEY (ayat_id, sumber));
CREATE INDEX idx_ayat_halaman ON ayat(halaman);
CREATE INDEX idx_ayat_juz ON ayat(juz);
CREATE INDEX idx_kata_ayat ON kata(ayat_id, urutan_di_ayat);
""")

for c in info["chapters"]:
    first = c["verses"][0]
    db.execute("INSERT INTO surah VALUES (?,?,?,?,?,?,?)",
               (c["chapter"], c["arabicname"], c["name"], c["englishname"], len(c["verses"]), c["revelation"], first["page"]))

# Line counter is global in the source metadata; rank it inside each page.
page_first_line = {}
for c in info["chapters"]:
    for v in c["verses"]:
        page_first_line[v["page"]] = min(page_first_line.get(v["page"], 10**9), v["line"])

ARABIC_DIGITS = str.maketrans("0123456789", "٠١٢٣٤٥٦٧٨٩")
word_id = 1
for ayat_id, line in enumerate(lines, 1):
    surah_s, nomor_s, text = line.split("|", 2)
    surah, nomor = int(surah_s), int(nomor_s)
    c, v = meta[(surah, nomor)]
    assert v["page"] == meta[(surah, nomor)][1]["page"]
    baris = v["line"] - page_first_line[v["page"]] + 1
    db.execute("INSERT INTO ayat VALUES (?,?,?,?,?,?,?,?)",
               (ayat_id, surah, nomor, text, plain(text), v["page"], v["juz"], v.get("manzil")))
    first_word = word_id
    for n, word in enumerate(content_words(text, surah, nomor)):
        db.execute("INSERT INTO kata VALUES (?,?,?,?,?,?,?,?,?)",
                   (word_id, ayat_id, n, word_id, word, plain(word), v["page"], baris, "kata"))
        word_id += 1
    marker = "۝" + str(nomor).translate(ARABIC_DIGITS)
    db.execute("INSERT INTO kata VALUES (?,?,?,?,?,?,?,?,?)",
               (word_id, ayat_id, 10**6, word_id, marker, "", v["page"], baris, "penanda"))
    word_id += 1
    db.execute("INSERT OR REPLACE INTO layout_baris VALUES (?,?,?,?,?)",
               (v["page"], baris, first_word, word_id - 1, "ayat"))

for surah in qapi:
    for ayah in surah["ayahs"]:
        row = db.execute("SELECT ayat_id FROM ayat WHERE surah=? AND nomor_ayat=?",
                         (surah["number"], ayah["number"]["inSurah"])).fetchone()
        if not row:
            continue
        ayat_id = row[0]
        if ayah.get("translation"):
            db.execute("INSERT OR REPLACE INTO terjemahan VALUES (?,?,?,?)", (ayat_id, "id", "kemenag", ayah["translation"]))
        t = ayah.get("tafsir") or {}
        # Tafsir wajiz dibundel. Tafsir tahlili dan Quraish sengaja tidak dibundel
        # (opsional unduhan); keputusan ukuran ada di docs/data/DATABASE_BLUEPRINT.md.
        if (t.get("kemenag") or {}).get("short"):
            db.execute("INSERT OR REPLACE INTO tafsir VALUES (?,?,?)", (ayat_id, "kemenag_short", t["kemenag"]["short"]))

db.commit()
counts = {t: db.execute(f"SELECT COUNT(*) FROM {t}").fetchone()[0] for t in ("surah", "ayat", "kata", "layout_baris", "terjemahan", "tafsir")}
pages = db.execute("SELECT COUNT(DISTINCT halaman) FROM ayat").fetchone()[0]
assert counts["surah"] == 114 and counts["ayat"] == 6236
assert pages == 604, pages
db.execute("VACUUM")
db.close()
print(json.dumps({"counts": counts, "pages": pages, "bytes": OUT.stat().st_size,
                  "sha256": hashlib.sha256(OUT.read_bytes()).hexdigest()}, indent=2))
