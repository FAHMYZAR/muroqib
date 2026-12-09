# Model Data — Muroqib

Skema database lokal Muroqib. Semua **[usulan]** kecuali kebutuhan fiturnya yang berasal dari konsep fahmy: riwayat setoran, kesalahan per ayat, target hafalan, jadwal muraja'ah, dan posisi bacaan tersimpan lokal di perangkat.

## 1. Dua database terpisah

| Database | Isi | Sifat |
|---|---|---|
| `quran.db` | Teks ayat, pemetaan halaman/juz, terjemahan, tafsir, timing audio | Baca-saja, dibundel/diunduh, boleh diganti saat update data |
| `muroqib.db` (Room) | Riwayat pengguna: sesi, kesalahan, target, jadwal, penanda, pengaturan | Milik pengguna, tidak pernah ditimpa update aplikasi/data |

Pemisahan ini penting: update data Quran tidak boleh menghapus riwayat hafalan, dan backup data pengguna cukup menyalin `muroqib.db`.

Kunci ayat yang dipakai di kedua database: pasangan `(surah, ayat)` dan `ayat_id` global 1–6236 **[usulan: nomor urut ayat keseluruhan]** agar join dan rentang mudah dihitung.

## 2. Skema `quran.db` (baca-saja)

```sql
CREATE TABLE surah (
    nomor        INTEGER PRIMARY KEY,   -- 1..114
    nama_arab    TEXT NOT NULL,
    nama_latin   TEXT NOT NULL,
    arti_nama    TEXT,
    jumlah_ayat  INTEGER NOT NULL,
    tempat_turun TEXT,                  -- Makkiyah / Madaniyah
    halaman_awal INTEGER NOT NULL
);

CREATE TABLE ayat (
    ayat_id      INTEGER PRIMARY KEY,   -- 1..6236, urutan keseluruhan
    surah        INTEGER NOT NULL REFERENCES surah(nomor),
    nomor_ayat   INTEGER NOT NULL,
    teks_arab    TEXT NOT NULL,         -- teks mushaf dengan harakat
    teks_polos   TEXT NOT NULL,         -- tanpa harakat, untuk pencarian & pencocokan tasmi'
    halaman      INTEGER NOT NULL,      -- 1..604 [usulan mushaf Madinah]
    juz          INTEGER NOT NULL,      -- 1..30
    hizb         INTEGER,
    UNIQUE (surah, nomor_ayat)
);
CREATE INDEX idx_ayat_halaman ON ayat(halaman);
CREATE INDEX idx_ayat_juz ON ayat(juz);

CREATE TABLE terjemahan (
    ayat_id INTEGER NOT NULL REFERENCES ayat(ayat_id),
    bahasa  TEXT NOT NULL,              -- 'id'
    sumber  TEXT NOT NULL,              -- mis. nama penerjemah/lembaga
    teks    TEXT NOT NULL,
    PRIMARY KEY (ayat_id, bahasa, sumber)
);

CREATE TABLE tafsir (
    ayat_id INTEGER NOT NULL REFERENCES ayat(ayat_id),
    sumber  TEXT NOT NULL,              -- mis. nama kitab tafsir
    teks    TEXT NOT NULL,
    PRIMARY KEY (ayat_id, sumber)
);

CREATE TABLE transliterasi (
    ayat_id INTEGER PRIMARY KEY REFERENCES ayat(ayat_id),
    teks    TEXT NOT NULL
);

-- Timing murottal; diisi per qari yang audionya tersedia/diunduh
CREATE TABLE audio_ayat (
    ayat_id     INTEGER NOT NULL REFERENCES ayat(ayat_id),
    qari        TEXT NOT NULL,
    berkas      TEXT,                   -- path relatif bila satu berkas per ayat
    mulai_ms    INTEGER,                -- bila satu berkas per surah
    selesai_ms  INTEGER,
    PRIMARY KEY (ayat_id, qari)
);
```

Catatan: `teks_polos` disiapkan sejak awal agar pencocokan tasmi' dan pencarian tidak menormalisasi ulang teks setiap kali. Bentuk normalisasi harus sama dengan normalisasi hasil STT (lihat ARCHITECTURE.md bagian alur tasmi').

## 3. Skema `muroqib.db` (data pengguna, Room)

### 3.1 Posisi bacaan dan penanda

```sql
CREATE TABLE posisi_bacaan (
    id         INTEGER PRIMARY KEY CHECK (id = 1),  -- satu baris saja
    halaman    INTEGER NOT NULL,
    ayat_id    INTEGER,
    diubah_pada INTEGER NOT NULL          -- epoch millis
);

CREATE TABLE penanda (
    id          INTEGER PRIMARY KEY AUTOINCREMENT,
    ayat_id     INTEGER NOT NULL,
    halaman     INTEGER NOT NULL,
    catatan     TEXT,
    dibuat_pada INTEGER NOT NULL
);
```

### 3.2 Sesi tasmi'/setoran dan kesalahan

```sql
CREATE TABLE sesi (
    id              INTEGER PRIMARY KEY AUTOINCREMENT,
    jenis           TEXT NOT NULL,        -- 'tasmi' | 'setoran' | 'murajaah'
    ayat_awal_id    INTEGER NOT NULL,
    ayat_akhir_id   INTEGER NOT NULL,
    mode_tampilan   TEXT NOT NULL,        -- 'terbuka' | 'tertutup'
    mulai_pada      INTEGER NOT NULL,     -- epoch millis
    selesai_pada    INTEGER,              -- NULL bila sesi terputus
    durasi_detik    INTEGER,
    jumlah_kata     INTEGER,              -- kata target dalam rentang
    kata_benar      INTEGER,
    kata_salah      INTEGER,
    kata_terlewat   INTEGER,
    jumlah_petunjuk INTEGER NOT NULL DEFAULT 0,
    skor            REAL                  -- 0..100, rumus di domain [usulan]
);
CREATE INDEX idx_sesi_mulai ON sesi(mulai_pada);
CREATE INDEX idx_sesi_jenis ON sesi(jenis, mulai_pada);

CREATE TABLE kesalahan (
    id           INTEGER PRIMARY KEY AUTOINCREMENT,
    sesi_id      INTEGER NOT NULL REFERENCES sesi(id) ON DELETE CASCADE,
    ayat_id      INTEGER NOT NULL,
    posisi_kata  INTEGER,                 -- indeks kata dalam ayat, mulai 0
    jenis        TEXT NOT NULL,           -- 'salah' | 'terlewat' | 'tertukar' | 'berhenti_lama' | 'petunjuk'
    kata_target  TEXT,                    -- kata yang seharusnya
    kata_terucap TEXT,                    -- hasil kenali STT, bila ada
    terjadi_pada INTEGER NOT NULL         -- epoch millis
);
CREATE INDEX idx_kesalahan_ayat ON kesalahan(ayat_id);
CREATE INDEX idx_kesalahan_sesi ON kesalahan(sesi_id);
```

### 3.3 Kekuatan hafalan per ayat

Tabel ringkasan yang diperbarui setiap sesi selesai, agar antrean muraja'ah tidak menghitung ulang seluruh riwayat:

```sql
CREATE TABLE kekuatan_hafalan (
    ayat_id          INTEGER PRIMARY KEY,
    skor_terakhir    REAL,                -- 0..100 dari sesi terakhir yang menyentuh ayat ini
    kekuatan         REAL NOT NULL DEFAULT 0,  -- 0..1, hasil perhitungan domain
    total_sesi       INTEGER NOT NULL DEFAULT 0,
    total_kesalahan  INTEGER NOT NULL DEFAULT 0,
    terakhir_disetor INTEGER,             -- epoch millis
    jatuh_tempo      INTEGER              -- epoch millis, jadwal muraja'ah berikutnya
);
CREATE INDEX idx_kekuatan_tempo ON kekuatan_hafalan(jatuh_tempo);
```

Rumus `kekuatan` dan `jatuh_tempo` adalah logika domain (pengulangan berjarak sederhana) **[usulan, perlu diuji]**; database hanya menyimpan hasilnya.

### 3.4 Target hafalan dan jadwal muraja'ah

```sql
CREATE TABLE target_hafalan (
    id            INTEGER PRIMARY KEY AUTOINCREMENT,
    nama          TEXT NOT NULL,          -- mis. 'Juz 30', 'Al-Kahfi'
    ayat_awal_id  INTEGER NOT NULL,
    ayat_akhir_id INTEGER NOT NULL,
    target_per_hari INTEGER,              -- jumlah ayat/halaman per hari [usulan satuan: ayat]
    mulai_pada    INTEGER NOT NULL,       -- epoch millis (tanggal)
    selesai_pada  INTEGER,                -- NULL bila masih berjalan
    aktif         INTEGER NOT NULL DEFAULT 1
);

CREATE TABLE jadwal_murajaah (
    id           INTEGER PRIMARY KEY AUTOINCREMENT,
    ayat_awal_id INTEGER NOT NULL,
    ayat_akhir_id INTEGER NOT NULL,
    dijadwalkan_pada INTEGER NOT NULL,    -- epoch millis (tanggal)
    alasan       TEXT NOT NULL,           -- 'sering_salah' | 'lama_tidak_diulang' | 'manual'
    status       TEXT NOT NULL DEFAULT 'menunggu',  -- 'menunggu' | 'selesai' | 'lewat'
    sesi_id      INTEGER REFERENCES sesi(id)  -- sesi yang menuntaskannya
);
CREATE INDEX idx_jadwal_tanggal ON jadwal_murajaah(dijadwalkan_pada, status);
```

Antrean muraja'ah harian dapat dibangkitkan dari `kekuatan_hafalan.jatuh_tempo` tanpa tabel jadwal terpisah; tabel `jadwal_murajaah` dipakai bila pengguna ingin melihat/mengatur rencana secara eksplisit **[usulan: mulai dari jatuh_tempo dulu, tabel jadwal bila terbukti perlu]**.

### 3.5 Pengaturan dan unduhan

```sql
CREATE TABLE pengaturan (
    kunci TEXT PRIMARY KEY,               -- mis. 'ukuran_font_arab', 'ambang_petunjuk_detik'
    nilai TEXT NOT NULL
);

CREATE TABLE unduhan (
    id           INTEGER PRIMARY KEY AUTOINCREMENT,
    jenis        TEXT NOT NULL,           -- 'audio' | 'tafsir' | 'model_stt'
    kunci        TEXT NOT NULL,           -- mis. 'audio:qari-x:juz-30'
    path         TEXT NOT NULL,
    ukuran_byte  INTEGER NOT NULL,
    checksum     TEXT,
    diunduh_pada INTEGER NOT NULL,
    UNIQUE (jenis, kunci)
);
```

Pengaturan sederhana juga bisa memakai DataStore/SharedPreferences **[usulan]**; tabel di atas hanya bila ingin semuanya satu tempat dan ikut ter-backup bersama data pengguna.

## 4. Relasi ringkas

```
surah 1───* ayat 1───* terjemahan / tafsir / audio_ayat        (quran.db)

sesi 1───* kesalahan *───1 ayat (logis, lintas database: simpan ayat_id)
sesi *───1 target_hafalan (logis, lewat rentang ayat)
jadwal_murajaah *───0..1 sesi
kekuatan_hafalan 1───1 ayat (logis, lintas database: simpan ayat_id)
penanda *───1 ayat (logis)
```

Relasi lintas database tidak memakai foreign key fisik; cukup `ayat_id` yang stabil. Karena itu `ayat_id` tidak boleh berubah antar versi data Quran.

## 5. Contoh query penting

Ayat paling sering salah (untuk muraja'ah dan statistik):

```sql
SELECT ayat_id, COUNT(*) AS jumlah_kesalahan
FROM kesalahan
WHERE jenis IN ('salah', 'terlewat', 'tertukar')
GROUP BY ayat_id
ORDER BY jumlah_kesalahan DESC
LIMIT 20;
```

Hafalan yang melemah / jatuh tempo muraja'ah hari ini:

```sql
SELECT ayat_id, kekuatan, terakhir_disetor
FROM kekuatan_hafalan
WHERE jatuh_tempo IS NOT NULL AND jatuh_tempo <= :sekarang
ORDER BY kekuatan ASC, jatuh_tempo ASC;
```

Ayat yang lama tidak disetor padahal pernah dihafal:

```sql
SELECT ayat_id, terakhir_disetor
FROM kekuatan_hafalan
WHERE total_sesi > 0
ORDER BY terakhir_disetor ASC
LIMIT 50;
```

Riwayat setoran sepekan terakhir:

```sql
SELECT id, ayat_awal_id, ayat_akhir_id, mulai_pada, skor, kata_salah, kata_terlewat
FROM sesi
WHERE jenis = 'setoran' AND mulai_pada >= :tujuh_hari_lalu
ORDER BY mulai_pada DESC;
```

Isi satu halaman mushaf beserta terjemahannya:

```sql
SELECT a.surah, a.nomor_ayat, a.teks_arab, t.teks AS terjemahan
FROM ayat a
LEFT JOIN terjemahan t ON t.ayat_id = a.ayat_id AND t.bahasa = 'id'
WHERE a.halaman = :halaman
ORDER BY a.ayat_id;
```

Progres target hafalan (berapa ayat dalam rentang yang sudah pernah disetor lancar):

```sql
SELECT COUNT(*) AS ayat_lancar
FROM kekuatan_hafalan
WHERE ayat_id BETWEEN :ayat_awal_id AND :ayat_akhir_id
  AND skor_terakhir >= 90;   -- ambang lancar [usulan]
```

## 6. Catatan migrasi dan backup

- Skema `muroqib.db` dikelola migrasi Room; setiap perubahan skema wajib disertai migrasi, tidak boleh menghapus data pengguna.
- `quran.db` boleh diganti utuh saat update data, selama `ayat_id` stabil.
- Ekspor data pengguna = salin `muroqib.db` (atau ekspor JSON) **[usulan fase berikutnya]**.
- Rekaman audio sesi tidak disimpan di database; bila kelak ada opsi simpan rekaman, simpan berkasnya di penyimpanan internal dan catat path-nya di tabel `sesi` **[usulan, butuh persetujuan pengguna]**.
