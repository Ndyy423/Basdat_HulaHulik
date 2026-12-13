-- query-before.sql | Modul 14 | tepatsasar_utama | MySQL 8.4.3
-- Kondisi: SEBELUM optimisasi

-- Q1: Rekap pengajuan 'diajukan' Oktober 2026
EXPLAIN
SELECT p.jenis_bantuan, w.kategori_kerentanan, COUNT(*) AS jumlah
FROM pengajuan_bantuan p
JOIN warga w ON w.id_warga = p.id_warga
WHERE p.status_pengajuan = 'diajukan'
  AND YEAR(p.tanggal_pengajuan) = 2026
  AND MONTH(p.tanggal_pengajuan) = 10
GROUP BY p.jenis_bantuan, w.kategori_kerentanan
ORDER BY jumlah DESC, p.jenis_bantuan, w.kategori_kerentanan;

-- Q2: Rekap verifikasi periode Okt-Nov 2026
EXPLAIN
SELECT hasil_verifikasi, COUNT(*) AS jumlah
FROM verifikasi_lapangan
WHERE tanggal_verifikasi BETWEEN '2026-10-01' AND '2026-11-30'
GROUP BY hasil_verifikasi;

-- Q3: 5 riwayat pengajuan terbaru warga id 1
EXPLAIN
SELECT id_pengajuan, jenis_bantuan, tanggal_pengajuan, status_pengajuan
FROM pengajuan_bantuan
WHERE id_warga = 1
ORDER BY tanggal_pengajuan DESC, id_pengajuan DESC
LIMIT 5;

-- Q3b: 5 riwayat pengajuan terbaru warga biasa (id 2500)
EXPLAIN
SELECT id_pengajuan, jenis_bantuan, tanggal_pengajuan, status_pengajuan
FROM pengajuan_bantuan
WHERE id_warga = 2500
ORDER BY tanggal_pengajuan DESC, id_pengajuan DESC
LIMIT 5;

-- Untuk waktu aktual: ganti EXPLAIN menjadi EXPLAIN ANALYZE, jalankan 3x.