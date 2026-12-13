-- index-optimization.sql | Modul 14 | tepatsasar_utama | MySQL 8.4.3

-- Q1: tanpa indeks baru (hanya penulisan ulang query)

-- Q2: covering index
CREATE INDEX idx_verif_tanggal_hasil
  ON verifikasi_lapangan (tanggal_verifikasi, hasil_verifikasi);

-- Q3 / Q3b: indeks komposit
CREATE INDEX idx_pengajuan_warga_tanggal
  ON pengajuan_bantuan (id_warga, tanggal_pengajuan);

-- Hapus indeks redundan (awalan dari indeks baru)
ALTER TABLE pengajuan_bantuan DROP INDEX idx_pengajuan_warga;

ANALYZE TABLE verifikasi_lapangan, pengajuan_bantuan;
SHOW INDEX FROM verifikasi_lapangan;
SHOW INDEX FROM pengajuan_bantuan;

-- Reset ke kondisi "sebelum" (bila perlu mengulang uji):
-- DROP INDEX idx_verif_tanggal_hasil ON verifikasi_lapangan;
-- CREATE INDEX idx_pengajuan_warga ON pengajuan_bantuan (id_warga);
-- DROP INDEX idx_pengajuan_warga_tanggal ON pengajuan_bantuan;