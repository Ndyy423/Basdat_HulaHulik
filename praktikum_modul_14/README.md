# Praktikum Basis Data - Modul 14

**Optimisasi Query, Transaksi, dan Evaluasi Jenis Basis Data**

Studi kasus: **TepatSasar**, sistem pendataan dan verifikasi bantuan sosial (SDG 1 Tanpa Kemiskinan)
Kelompok SDG 1 / Kelas 1C, Politeknik Negeri Madiun

## Anggota

| Nama | NIM |
|---|---|
| Evan Bhagaskara | 264311068 |
| Ikhzaniero Ardyana Juniar | 264311070 |
| Muhammad Andy Dwi Subandi | 264311076 |

## Lingkungan

| Komponen | Keterangan |
|---|---|
| DBMS | MySQL 8.4.3 (InnoDB) |
| Alat | Laragon, phpMyAdmin, terminal MySQL |
| Basis data | `tepatsasar_utama` ditambah data sintetis (dummy) |
| DBMS tambahan (Modul 13) | Apache Cassandra 5.0, hanya dianalisis, tidak diukur pada modul ini |

## Struktur Repository

```
praktikum-basis-data/
├── mysql/
│   ├── seed/
│   │   └── seed-large-data.sql
│   ├── query/
│   │   ├── query-before.sql
│   │   └── query-after.sql
│   ├── index/
│   │   └── index-optimization.sql
│   └── transaction/
│       └── transaction-test.sql
├── evidence/
│   ├── explain-before/
│   ├── explain-after/
│   └── transaction/
├── analysis/
│   └── performance-and-tradeoff.md
└── README.md
```

| Berkas | Isi |
|---|---|
| `mysql/seed/seed-large-data.sql` | Data sintetis ukuran sedang agar perbedaan EXPLAIN terlihat |
| `mysql/query/query-before.sql` | Query Q1, Q2, Q3, Q3b sebelum optimisasi |
| `mysql/query/query-after.sql` | Query setelah optimisasi (Q1 ditulis ulang) |
| `mysql/index/index-optimization.sql` | Pembuatan indeks dan penghapusan indeks redundan |
| `mysql/transaction/transaction-test.sql` | Test A (COMMIT), B (ROLLBACK), C (procedure), D (isolasi) |
| `evidence/explain-before/` | Screenshot EXPLAIN dan EXPLAIN ANALYZE sebelum optimisasi |
| `evidence/explain-after/` | Screenshot EXPLAIN dan EXPLAIN ANALYZE sesudah optimisasi |
| `evidence/transaction/` | 15 screenshot pengujian transaksi |
| `analysis/performance-and-tradeoff.md` | Tabel perbandingan, analisis, dan trade-off |

## Cara Menjalankan

1. **Siapkan data.** Impor `tepatsasar_utama.sql`, lalu jalankan `mysql/seed/seed-large-data.sql` (disarankan lewat terminal, bukan phpMyAdmin).
2. **Ukur kondisi sebelum.** Jalankan `mysql/query/query-before.sql`. Ambil screenshot `EXPLAIN` dan jalankan `EXPLAIN ANALYZE` 3 kali per query. Simpan di `evidence/explain-before/`.
3. **Optimisasi.** Jalankan `mysql/index/index-optimization.sql`.
4. **Ukur kondisi sesudah.** Jalankan `mysql/query/query-after.sql` dengan cara yang sama. Simpan di `evidence/explain-after/`.
5. **Uji transaksi.** Jalankan `mysql/transaction/transaction-test.sql` per test, satu kali tekan Go untuk tiap blok. Simpan di `evidence/transaction/`.

Catatan: pengujian mengubah data warga id 4 (Rina) dan menambah baris pada `pengajuan_bantuan` serta `riwayat_perubahan`. Disarankan memakai salinan database, atau mencadangkan data lebih dulu.

## Query yang Dioptimisasi

| Kode | Kebutuhan | Strategi |
|---|---|---|
| Q1 | Rekap pengajuan `diajukan` Oktober 2026 per jenis bantuan dan kategori kerentanan | Tulis ulang filter tanggal (tanpa `YEAR()` dan `MONTH()`) |
| Q2 | Rekap hasil verifikasi periode Oktober-November 2026 | Covering index `(tanggal_verifikasi, hasil_verifikasi)` |
| Q3 | 5 riwayat pengajuan terbaru warga id 1 | Indeks komposit `(id_warga, tanggal_pengajuan)` |
| Q3b | 5 riwayat pengajuan terbaru warga id 2500 | Indeks komposit yang sama |

## Ringkasan Hasil

Waktu adalah rata-rata 3 percobaan `EXPLAIN ANALYZE`.

| Query | Sebelum | Sesudah | Perubahan |
|---|---|---|---|
| Q1 | 4,78 ms | 2,14 ms | Lebih cepat ± 55% |
| Q2 | 7,68 ms | 1,22 ms | Lebih cepat ± 84% |
| Q3 (id 1) | 0,316 ms | 1,10 ms | **Lebih lambat ± 3,5 kali** |
| Q3b (id 2500) | 0,122 ms | 0,124 ms | Tidak berubah |

Q3 lebih lambat setelah optimisasi. Pengukuran kontrol dengan `USE INDEX (idx_pengajuan_tanggal)` menghasilkan 0,299 ms, sehingga kenaikan waktu berasal dari rencana eksekusi yang baru, bukan dari kondisi mesin. Penjelasan lengkap ada di `analysis/performance-and-tradeoff.md`.

## Ringkasan Pengujian Transaksi

Skenario: pencatatan pengajuan bantuan untuk warga id 4. Tiga langkah harus atomik: `INSERT` pengajuan, `UPDATE warga.jumlah_pengajuan`, dan `INSERT` log pada `riwayat_perubahan`.

| Test | Hasil |
|---|---|
| A: `COMMIT` | Counter 1 menjadi 2; satu baris riwayat baru |
| B: `ROLLBACK` manual | 4 di dalam transaksi, kembali ke 3 setelah `ROLLBACK` |
| C1: procedure berhasil | Counter naik, transaksi tersimpan |
| C2: procedure dengan petugas tidak valid | ERROR 1452; seluruh perubahan dibatalkan |
| Konsistensi | Kolom `jumlah_pengajuan` sama dengan jumlah baris aktual (3 = 3) |
| D: isolasi | Sesi lain tetap melihat nilai lama sebelum `COMMIT` |

## Batasan

- Data uji sintetis sekitar 15.000 baris pada satu laptop dan satu node MySQL; selisih waktu hanya dalam milidetik dan tidak dapat diekstrapolasi ke sistem produksi.
- Biaya tulis indeks dan kinerja Cassandra tidak diukur.
- Test D memakai terminal Laragon dan phpMyAdmin sebagai dua sesi karena Laragon tidak bisa membuka 2 terminal.
- Tidak dilakukan benchmark tujuh jenis DBMS maupun distributed transaction, sesuai batasan modul.