# Analisis Performa dan Trade-Off (Modul 14)

Studi kasus: TepatSasar, sistem pendataan dan verifikasi bantuan sosial (SDG 1)
Kelompok SDG 1 / Kelas 1C, Politeknik Negeri Madiun

## 1. Lingkungan Uji

| Komponen | Keterangan |
|---|---|
| DBMS | MySQL 8.4.3 (InnoDB) |
| Alat | Laragon, phpMyAdmin, terminal MySQL (Cmder) |
| Basis data | `tepatsasar_utama` ditambah data sintetis |
| Data uji (perkiraan) | warga ± 5.015, pengajuan_bantuan ± 15.015, verifikasi_lapangan ± 5.008 |
| Pengukuran waktu | Rata-rata 3 percobaan `EXPLAIN ANALYZE` (angka kedua pada `actual time` di baris paling atas) |

Dump asli hanya berisi 15 warga, 15 pengajuan, dan 8 verifikasi. Pada tabel sekecil itu optimizer cenderung memilih membaca seluruh tabel, sehingga data sintetis ditambahkan (`mysql/seed/seed-large-data.sql`). Yang terkonfirmasi langsung dari EXPLAIN hanya 5.008 baris pada `verifikasi_lapangan`; angka total lainnya adalah perkiraan dari seed.

## 2. Query yang Dioptimisasi

| Kode | Kebutuhan | Strategi |
|---|---|---|
| Q1 | Rekap pengajuan `diajukan` Oktober 2026 per jenis bantuan dan kategori kerentanan (JOIN `warga`) | Tulis ulang query (filter tanggal sargable), tanpa indeks baru |
| Q2 | Rekap hasil verifikasi periode Oktober–November 2026 | Covering index `idx_verif_tanggal_hasil (tanggal_verifikasi, hasil_verifikasi)` |
| Q3 | 5 riwayat pengajuan terbaru warga id 1 (riwayat panjang, ± 3.000 baris) | Indeks komposit `idx_pengajuan_warga_tanggal (id_warga, tanggal_pengajuan)` |
| Q3b | 5 riwayat pengajuan terbaru warga id 2500 (riwayat pendek) | Indeks komposit yang sama |

Indeks lama `idx_pengajuan_warga (id_warga)` dihapus setelah indeks komposit terbentuk, karena `id_warga` sudah menjadi awalan indeks baru.

## 3. Hasil EXPLAIN

### 3.1 Sebelum optimisasi

| Query | type | key | rows (est.) | Extra | Waktu (ms) P1 / P2 / P3 | Rata-rata |
|---|---|---|---|---|---|---|
| Q1 (`p`) | ref | `idx_pengajuan_status_tanggal` (key_len 1) | 3.757 | Using index condition; Using temporary; Using filesort | 4,6 / 5,15 / 4,6 | 4,78 |
| Q1 (`w`) | eq_ref | PRIMARY | 1 | - | - | - |
| Q2 | ALL | NULL | 5.008 | Using where; Using temporary | 6,9 / 8,92 / 7,22 | 7,68 |
| Q3 (id 1) | index | `idx_pengajuan_tanggal` | 24 | Using where; Backward index scan | 0,335 / 0,287 / 0,325 | 0,316 |
| Q3b (id 2500) | ref | `idx_pengajuan_warga` | 2 | Using filesort | 0,154 / 0,101 / 0,112 | 0,122 |

### 3.2 Sesudah optimisasi

| Query | type | key | rows (est.) | Extra | Waktu (ms) P1 / P2 / P3 | Rata-rata |
|---|---|---|---|---|---|---|
| Q1 (`p`) | range | `idx_pengajuan_status_tanggal` (key_len 4) | 173 | Using index condition; Using temporary; Using filesort | 2,02 / 2,04 / 2,35 | 2,14 |
| Q1 (`w`) | eq_ref | PRIMARY | 1 | - | - | - |
| Q2 | range | `idx_verif_tanggal_hasil` (key_len 3) | 431 | Using where; Using index; Using temporary | 1,18 / 1,36 / 1,12 | 1,22 |
| Q3 (id 1) | ref | `idx_pengajuan_warga_tanggal` | 3.004 | Backward index scan | 1,02 / 1,27 / 1,00 | 1,10 |
| Q3b (id 2500) | ref | `idx_pengajuan_warga_tanggal` | 2 | Backward index scan | 0,086 / 0,196 / 0,091 | 0,124 |

Catatan: pada Q3 sesudah optimisasi, `rows` estimasi naik menjadi 3.004 karena optimizer memperkirakan seluruh pengajuan warga id 1 sebelum `LIMIT`. Pada `EXPLAIN ANALYZE`, baris yang benar-benar dibaca hanya 5.

## 4. Tabel Perbandingan

| Query | Baris dibaca sebelum → sesudah | Waktu sebelum | Waktu sesudah | Perubahan |
|---|---|---|---|---|
| Q1 | 3.757 → 173 (estimasi) | 4,78 ms | 2,14 ms | Lebih cepat ± 55% |
| Q2 | 5.008 → 431 | 7,68 ms | 1,22 ms | Lebih cepat ± 84% |
| Q3 (id 1) | 22 → 5 (aktual) | 0,316 ms | 1,10 ms | **Lebih lambat ± 3,5 kali** |
| Q3b (id 2500) | 2 → 2 | 0,122 ms | 0,124 ms | Tidak berubah |

### Pengukuran kontrol untuk Q3

| Kondisi | Rencana | Baris indeks dibaca | Waktu rata-rata |
|---|---|---|---|
| Sebelum (indeks lama) | `idx_pengajuan_tanggal` (reverse) | 22 | 0,316 ms (3 percobaan) |
| Kontrol: `USE INDEX (idx_pengajuan_tanggal)` saat indeks baru ada | `idx_pengajuan_tanggal` (reverse) | 22 | 0,299 ms (2 percobaan) |
| Sesudah (indeks baru) | `idx_pengajuan_warga_tanggal` (reverse) | 5 | 1,10 ms (3 percobaan); pengulangan 1,27 ms |

Kontrol hampir sama dengan pengukuran sebelum optimisasi, dan pengulangan indeks baru tetap sekitar 1 ms. Jadi kenaikan waktu Q3 berasal dari rencana eksekusi baru, bukan dari kondisi mesin atau cache sesaat.

## 5. Hipotesis dan Hasil

| Query | Hipotesis awal | Hasil | Sesuai? |
|---|---|---|---|
| Q1 | type `ref` menjadi `range`; rows turun | `ref` → `range`; rows 3.757 → 173 | Ya |
| Q2 | `ALL` menjadi `range`; Extra memuat `Using index` | `ALL` → `range`; `Using index` muncul | Ya |
| Q3 | Sebelum: `Using filesort`; sesudah: filesort hilang | Sebelum tidak ada filesort (memakai indeks tanggal); sesudah waktu justru naik | **Tidak** |
| Q3b | Tidak diprediksi | Filesort hilang, waktu tidak berubah | Temuan tambahan |

Penjelasan Q3: warga id 1 memegang sekitar 20% isi tabel pengajuan, sehingga menelusuri `idx_pengajuan_tanggal` dari tanggal terbaru menemukan lima baris setelah membaca hanya 22 entri. Indeks komposit membaca lebih sedikit baris, tetapi total waktunya lebih besar. Penyebab pastinya tidak diverifikasi; dugaan kelompok adalah biaya menjangkau ujung rentang `id_warga = 1` yang berisi ± 3.000 entri.

## 6. Pengujian Transaksi

Skenario: pencatatan pengajuan bantuan untuk warga id 4. Tiga langkah harus atomik: `INSERT` pengajuan, `UPDATE warga.jumlah_pengajuan`, dan `INSERT` log pada `riwayat_perubahan`.

| Test | Perlakuan | Hasil (counter, jml_pengajuan, jml_riwayat) |
|---|---|---|
| Awal | Kondisi warga id 4 | 1, 1, 0 |
| A | Tiga operasi lalu `COMMIT` | 2, 2, 1; satu baris riwayat baru (1 → 2) |
| C1 | `CALL sp_ajukan_bantuan(4, 'BPNT', 1)` | 3, 3, 2 |
| B | `ROLLBACK` manual, dijalankan pada kondisi 3, 3, 2 | Di dalam transaksi 4, 4; setelah `ROLLBACK` kembali 3, 3, 2 |
| C2 | `CALL sp_ajukan_bantuan(4, 'PKH', 99)`, petugas tidak ada | ERROR 1452 (`fk_riwayat_petugas`); tetap 3, 3, 2 |
| Konsistensi | Kolom counter vs `COUNT(*)` aktual | 3 = 3 |
| D | Dua sesi (terminal Laragon dan phpMyAdmin) | Sesi 2 tetap melihat nilai lama sebelum dan sesudah `ROLLBACK` sesi 1 |

Pada C2, langkah 1 dan 2 sudah berjalan sebelum langkah 3 gagal. Angka yang tidak berubah sesudah error membuktikan keduanya ikut dibatalkan (atomicity).

### Temuan

- Test A sempat terjalankan dua kali secara tidak sengaja. Tabel `riwayat_perubahan` mencatat dua baris sama (nilai lama 1, nilai baru 2) padahal counter naik dua kali, karena nilai pada Test A ditulis manual. Stored procedure membaca nilai lama dari tabel sehingga tidak punya kelemahan ini. Data uji dibersihkan, lalu Test A diulang dari kondisi bersih.
- Test B dijalankan dua kali; bukti yang dipakai berasal dari pengulangan pada kondisi 3, 3, 2.
- `ROLLBACK` tidak mengembalikan `AUTO_INCREMENT`. Id 20501 terpakai oleh percobaan Test B yang dibatalkan dan tidak ada di tabel. Celah id seperti ini wajar.
- Test D memakai terminal Laragon sebagai sesi 1 dan phpMyAdmin sebagai sesi 2, karena hanya satu terminal yang dapat dibuka.

## 7. Trade-Off Indeks pada MySQL

- Q2 menunjukkan manfaat indeks yang jelas (7,68 ms → 1,22 ms), sedangkan Q3 menunjukkan bahwa indeks tambahan tidak selalu membantu (0,316 ms → 1,10 ms).
- Q1 diperbaiki tanpa indeks baru. Penulisan ulang query tidak menambah biaya tulis maupun ruang penyimpanan.
- Setiap indeks menambah biaya `INSERT/UPDATE/DELETE` dan ruang penyimpanan. **Biaya tulis dua indeks baru tidak diukur pada modul ini.**
- `idx_pengajuan_warga` dihapus karena redundan dengan awalan indeks komposit. Indeks komposit dipertahankan karena dibutuhkan oleh Foreign Key `fk_pengajuan_warga` dan menghilangkan filesort pada Q3b.
- `idx_pengajuan_tanggal` dan `idx_pengajuan_jenis_status` tidak dipakai oleh empat pengujian ini, tetapi tidak dihapus karena query lain yang mungkin membutuhkannya belum diperiksa.

## 8. Trade-Off DBMS Tambahan (MySQL dan Apache Cassandra)

Modul ini hanya mengukur MySQL. Cassandra tidak diukur ulang, sehingga analisis hanya menilai alasan yang dapat diuji dari hasil MySQL dan tidak menyimpulkan mana yang lebih cepat.

| Aspek | Temuan pada MySQL (modul ini) | Implikasi terhadap DBMS tambahan |
|---|---|---|
| Riwayat per warga, terbaru dahulu (Q3, Q3b) | Query selesai ≤ 1,3 ms pada ± 15.000 baris dengan indeks lama maupun komposit; indeks komposit tidak memberi keuntungan terukur | Alasan beban pengurutan kronologis tidak didukung pengukuran pada skala ini; keunggulan Cassandra perlu dibuktikan pada volume yang jauh lebih besar |
| Laporan periode dan agregasi (Q1, Q2) | Membaik dengan penulisan ulang query dan covering index; JOIN dan GROUP BY tersedia langsung | Pola ini kurang cocok dengan model Cassandra yang tidak mendukung JOIN, sehingga tetap di MySQL |
| Konsistensi tiga langkah | ACID terbukti pada Test A, B, dan C2 | Menurut Modul 13, Cassandra tidak memiliki transaksi ACID lintas partisi dan tabel, sehingga jalur transaksi tetap di MySQL |
| Biaya indeks | Dua indeks baru menambah biaya tulis (tidak diukur) | Penulisan append pada Cassandra relevan untuk beban tulis tinggi menurut Modul 13, tetapi belum diuji |
| Redundansi | `jumlah_pengajuan` terjaga lewat transaksi | Denormalisasi pada Cassandra menuntut sinkronisasi oleh aplikasi |

**Kesimpulan:** pada skala data yang diuji, MySQL melayani semua pola query yang diuji di bawah 10 ms, dan hanya MySQL yang dapat menjamin atomicity pada alur pencatatan pengajuan. Pembenaran Cassandra karena itu perlu bertumpu pada skalabilitas penulisan horizontal dan pertumbuhan data di masa depan, bukan pada kecepatan satu query. Pengukuran Cassandra dengan volume yang setara atau lebih besar diperlukan sebelum kesimpulan perbandingan dapat ditarik.

## 9. Batasan

- Pengukuran memakai data sintetis ± 15.000 baris pada satu komputer dan satu node MySQL; selisih waktu hanya dalam milidetik dan tidak dapat diekstrapolasi ke sistem produksi.
- Biaya tulis indeks dan kinerja Cassandra tidak diukur.
- Total baris data uji adalah perkiraan; yang terkonfirmasi langsung adalah 5.008 baris pada `verifikasi_lapangan`.
- Test D memakai terminal Laragon dan phpMyAdmin sebagai dua sesi.
- Tidak dilakukan benchmark tujuh jenis DBMS maupun distributed transaction, sesuai batasan modul.
