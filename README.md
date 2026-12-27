# Sistem Pakar Diagnosis Gangguan Gizi pada Balita

Aplikasi web **PHP (prosedural) + PostgreSQL** untuk mendeteksi dini gangguan gizi pada balita menggunakan metode **Forward Chaining** dengan **Certainty Factor (CF)**. Pengguna mencentang gejala yang terlihat, sistem mengevaluasi seluruh aturan `IF gejala THEN gangguan` pada basis pengetahuan, menghitung nilai keyakinan, lalu menampilkan kandidat gangguan berperingkat dari yang paling mungkin.

> Basis pengetahuan disusun dari jurnal JITET Vol. 13 No. 2 (2025), "Sistem Pakar Deteksi Dini Stunting, Wasting, Penyakit Infeksi, dan Cacat Fisik pada Balita Menggunakan Metode Forward Chaining", dan standar antropometri anak (Permenkes No. 2 Tahun 2020).

## Fitur

- **Form pilihan gejala** dikelompokkan per kategori: gejala pada tubuh, wajah & mata, kulit, dan gejala umum.
- **Forward chaining dengan jejak inferensi (trace)**: fakta awal, evaluasi setiap aturan (kondisi mana saja yang cocok), dan daftar aturan yang "menembak".
- **Kombinasi Certainty Factor** bila lebih dari satu aturan mengarah ke gangguan yang sama, dengan rumus `CF = CF1 + CF2 x (1 - CF1)`.
- **Kandidat berperingkat**: hasil diurutkan dari CF tertinggi disertai label keyakinan.
- **Riwayat konsultasi tersimpan**: snapshot jejak inferensi disimpan sebagai JSONB (`consultations.trace`) ditambah gejala terpilih dan hasil.
- **Admin panel CRUD** untuk gangguan, gejala, dan aturan. Perubahan data langsung memengaruhi hasil karena mesin inferensi membaca tabel basis pengetahuan secara langsung.

## Struktur Folder

```text
SPK_Gizi_Balita/
├── config.php             # Koneksi PDO PostgreSQL (dbname=spk_gizi)
├── database.sql           # Skema tabel + data awal basis pengetahuan
├── index.php              # Beranda aplikasi
├── diagnosis.php          # Form pilihan gejala per kategori
├── hasil.php              # Menjalankan inferensi, menyimpan riwayat, menampilkan hasil
├── riwayat.php            # Daftar riwayat konsultasi
├── riwayat_detail.php     # Detail jejak inferensi satu konsultasi
├── includes/
│   ├── header.php         # Navbar + pembuka layout
│   ├── footer.php         # Penutup layout + disclaimer
│   └── inference.php      # Mesin inferensi: jalankan_inferensi() (forward chaining + CF)
├── admin/
│   ├── index.php          # Kelola gangguan (CRUD)
│   ├── gejala.php         # Kelola gejala (CRUD)
│   ├── aturan.php         # Daftar aturan + hapus
│   ├── aturan_tambah.php  # Tambah aturan beserta kondisi gejala
│   └── aturan_edit.php    # Edit aturan beserta kondisi gejala
└── README.md              # Dokumentasi (berkas ini)
```

## Cara Install di XAMPP (Windows)

1. Letakkan folder proyek di `htdocs` XAMPP, lalu jalankan **Apache** dan **PostgreSQL** (port 5432).
2. Buat database:
   ```
   psql -U postgres -c "CREATE DATABASE spk_gizi;"
   ```
3. Impor skema beserta data awal (jalankan dari folder proyek):
   ```
   psql -U postgres -d spk_gizi -f database.sql
   ```
   Atau lewat **pgAdmin**: pilih database `spk_gizi`, buka **Query Tool**, tempel seluruh isi `database.sql`, lalu jalankan.
4. Sesuaikan kredensial database (`$db_user`, `$db_pass`) di `config.php` bila perlu.
5. Buka aplikasi di browser: `http://localhost/SPK_Gizi_Balita/` (sesuaikan dengan nama folder proyek).
6. Admin panel: `http://localhost/SPK_Gizi_Balita/admin/index.php`


## Basis Pengetahuan (Data Awal)

### Penyakit

| Kode | Klasifikasi | Kode di jurnal |
| --- | --- | --- |
| P01 | Sangat Pendek (Severely Stunted) | ST01 |
| P02 | Pendek (Stunted) | ST02 |
| P03 | Gizi Buruk Tanpa Komplikasi | GZ01 |
| P04 | Gizi Buruk dengan Komplikasi | GZ05 |
| P05 | Gizi Kurang | GZ02 |
| P06 | Gizi Lebih | GZ03 |
| P07 | Obesitas | GZ06 |
| P08 | Anemia | AN01 |
| P09 | Anemia Berat | AN02 |

### Gejala

| Kode | Gejala | Kategori |
| --- | --- | --- |
| G01 | Tubuh sangat kurus, tulang tampak menonjol | tubuh |
| G02 | Tubuh tampak kurus dibanding anak seusianya | tubuh |
| G03 | Tinggi badan jauh lebih pendek dari anak seusianya | tubuh |
| G04 | Tinggi badan lebih pendek dari anak seusianya | tubuh |
| G05 | Kedua punggung kaki bengkak | tubuh |
| G06 | Bengkak di seluruh tubuh | tubuh |
| G07 | Tubuh tampak gemuk, berat badan berlebih | tubuh |
| G08 | Tubuh sangat gemuk, lipatan lemak tebal | tubuh |
| G09 | Lengan atas tampak sangat kecil (kurang dari 11,5 cm bila diukur dengan pita LILA) | tubuh |
| G10 | Berat badan turun atau tidak naik | tubuh |
| G11 | Wajah dan kelopak mata bagian dalam pucat | wajah_mata |
| G12 | Wajah dan kelopak mata bagian dalam sangat pucat | wajah_mata |
| G13 | Telapak tangan dan kaki tampak pucat | kulit_rambut |
| G14 | Telapak tangan dan kaki tampak sangat pucat | kulit_rambut |
| G15 | Terlalu lemah untuk menyusu atau makan | umum |
| G16 | Ada tanda bahaya (tidak mau makan atau minum, muntah atau diare terus-menerus, sangat lemas dan sulit dibangunkan, demam tinggi, napas cepat atau sesak) | umum |

### Aturan

| Aturan | Penyakit | Gejala (semua harus ada) | CF |
| --- | --- | --- | --- |
| R1 | P01 Sangat Pendek (Severely Stunted) | G03 | 0,90 |
| R2 | P02 Pendek (Stunted) | G04 | 0,80 |
| R3 | P03 Gizi Buruk Tanpa Komplikasi | G01 | 0,80 |
| R4 | P03 Gizi Buruk Tanpa Komplikasi | G05 | 0,80 |
| R5 | P04 Gizi Buruk dengan Komplikasi | G01, G16 | 0,95 |
| R6 | P04 Gizi Buruk dengan Komplikasi | G06 | 0,90 |
| R7 | P04 Gizi Buruk dengan Komplikasi | G09 | 0,85 |
| R8 | P04 Gizi Buruk dengan Komplikasi | G10, G15 | 0,80 |
| R9 | P05 Gizi Kurang | G02 | 0,85 |
| R10 | P05 Gizi Kurang | G10 | 0,60 |
| R11 | P06 Gizi Lebih | G07 | 0,85 |
| R12 | P07 Obesitas | G08 | 0,90 |
| R13 | P08 Anemia | G11 | 0,75 |
| R14 | P08 Anemia | G13 | 0,70 |
| R15 | P09 Anemia Berat | G12 | 0,85 |
| R16 | P09 Anemia Berat | G14 | 0,80 |
| R17 | P04 Gizi Buruk dengan Komplikasi | G05, G16 | 0,90 |

Aturan dengan penyakit yang sama mewakili bagian "OR" pada aturan jurnal. Bila lebih dari satu menembak, CF digabung dengan rumus `CF_baru = CF1 + CF2 x (1 - CF1)`.

### Penyesuaian terhadap jurnal

Jurnal memakai indikator klinis (Z-score, hemoglobin, lingkar lengan atas). Agar bisa dikenali orang awam, indikator tersebut diterjemahkan menjadi tanda yang terlihat:

| Gejala di sistem | Indikator di jurnal |
| --- | --- |
| G01 Tubuh sangat kurus | G004, Z-score BB/PB atau BB/TB < -3 SD |
| G02 Tubuh tampak kurus | G005, Z-score BB/PB atau BB/TB -3 SD sampai < -2 SD |
| G03 Tinggi badan jauh lebih pendek | G001, Z-score PB/U atau TB/U < -3 SD |
| G04 Tinggi badan lebih pendek | G002 (dikoreksi ke PB/U atau TB/U), -3 SD sampai < -2 SD |
| G05 Kedua punggung kaki bengkak | G009 |
| G06 Bengkak di seluruh tubuh | G011 (anasarka) |
| G07 Tubuh tampak gemuk | G007, Z-score > +2 SD sampai +3 SD |
| G08 Tubuh sangat gemuk | G008, Z-score > +3 SD |
| G09 Lengan atas sangat kecil | Aturan R004, lingkar lengan atas < 11,5 cm |
| G10 Berat badan turun atau tidak naik | G013 |
| G11, G13 Pucat | G019 (pucat), Hb 7 sampai < 10 g/dL |
| G12, G14 Sangat pucat | G018 (sangat pucat), Hb < 7 g/dL |
| G15 Terlalu lemah untuk menyusu atau makan | G012 |
| G16 Ada tanda bahaya | G014 (tanda komplikasi medis) |

Catatan lain:

- G002 di jurnal tertulis BB/TB padahal dipakai untuk Pendek (Stunted), jadi dikoreksi ke PB/U atau TB/U.
- G004 pada jurnal dipakai untuk Gizi Buruk Tanpa Komplikasi dan Dengan Komplikasi sekaligus. Di sini G01 sendirian menghasilkan Tanpa Komplikasi, dan G01 bersama G16 menghasilkan Dengan Komplikasi.
- Telapak tangan pucat (G13, G14) memakai pucat dan sangat pucat dari jurnal, dilihat di bagian tubuh yang mudah diamati.
- Nilai CF dibuat sendiri karena jurnal tidak mencantumkannya, jadi bersifat ilustratif.
- Gejala pada kulit & rambut hanya berisi gejala kulit, karena jurnal tidak memuat gejala rambut.

## Contoh Uji

| No | Gejala Dipilih | Hasil yang Diharapkan |
| --- | --- | --- |
| a | G03 | Sangat Pendek, CF 90% |
| b | G04 | Pendek, CF 80% |
| c | G01 | Gizi Buruk Tanpa Komplikasi, CF 80% |
| d | G01 + G16 | Gizi Buruk dengan Komplikasi 95% dan Tanpa Komplikasi 80% |
| e | G06 | Gizi Buruk dengan Komplikasi, CF 90% |
| f | G02 | Gizi Kurang, CF 85% |
| g | G07 | Gizi Lebih, CF 85% |
| h | G08 | Obesitas, CF 90% |
| i | G11 + G13 | Anemia, CF 92,5% (75% digabung 70%) |
| j | G12 + G14 | Anemia Berat, CF 97% (85% digabung 80%) |
| k | G05 + G16 | Gizi Buruk dengan Komplikasi 90% dan Tanpa Komplikasi 80% |
| l | G15 saja | Tidak ada diagnosis, R8 butuh G10 dan G15 |

## Disclaimer

Nilai CF pada basis pengetahuan bersifat **ilustratif untuk pembelajaran**. Hasil sistem merupakan **kandidat** berdasarkan aturan, **bukan diagnosis medis**. Gangguan gizi pada balita memerlukan pemeriksaan dan penanganan oleh dokter, tenaga kesehatan, atau ahli gizi.
