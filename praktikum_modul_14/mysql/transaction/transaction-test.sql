-- transaction-test.sql | Modul 14 | tepatsasar_utama | MySQL 8.4.3
-- Skenario: pencatatan pengajuan bantuan untuk warga id 4 (Rina).
-- Tiga langkah harus atomik: INSERT pengajuan, UPDATE counter, INSERT log.
-- Jalankan tiap TEST sebagai satu blok. Jangan menekan Go/refresh dua kali.

-- ===== KONDISI AWAL =====
SELECT w.jumlah_pengajuan AS counter,
       (SELECT COUNT(*) FROM pengajuan_bantuan p WHERE p.id_warga = 4)  AS jml_pengajuan,
       (SELECT COUNT(*) FROM riwayat_perubahan r WHERE r.id_warga = 4) AS jml_riwayat
FROM warga w WHERE w.id_warga = 4;                        -- hasil: 1, 1, 0

-- ===== TEST A: COMMIT =====
START TRANSACTION;
INSERT INTO pengajuan_bantuan (id_warga, jenis_bantuan, tanggal_pengajuan, status_pengajuan)
VALUES (4, 'BLT', CURDATE(), 'diajukan');
UPDATE warga SET jumlah_pengajuan = jumlah_pengajuan + 1 WHERE id_warga = 4;
INSERT INTO riwayat_perubahan (id_warga, id_petugas, data_diubah, nilai_lama, nilai_baru)
VALUES (4, 1, 'jumlah_pengajuan', '1', '2');
COMMIT;
-- query cek -> hasil: 2, 2, 1

-- ===== TEST B: ROLLBACK manual =====
START TRANSACTION;
INSERT INTO pengajuan_bantuan (id_warga, jenis_bantuan, tanggal_pengajuan, status_pengajuan)
VALUES (4, 'PKH', CURDATE(), 'diajukan');
UPDATE warga SET jumlah_pengajuan = jumlah_pengajuan + 1 WHERE id_warga = 4;
SELECT 'DALAM TRANSAKSI' AS kondisi, w.jumlah_pengajuan AS counter,
       (SELECT COUNT(*) FROM pengajuan_bantuan p WHERE p.id_warga = 4) AS jml_pengajuan
FROM warga w WHERE w.id_warga = 4;                        -- hasil: 4, 4
ROLLBACK;
-- query cek -> hasil: 3, 3, 2 (kembali ke kondisi sebelum blok)

-- ===== TEST C: ROLLBACK otomatis (stored procedure) =====
DROP PROCEDURE IF EXISTS sp_ajukan_bantuan;
DELIMITER $$
CREATE PROCEDURE sp_ajukan_bantuan(
    IN p_id_warga   INT UNSIGNED,
    IN p_jenis      VARCHAR(50),
    IN p_id_petugas INT UNSIGNED)
BEGIN
    DECLARE v_lama INT UNSIGNED;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;
    START TRANSACTION;
    SELECT jumlah_pengajuan INTO v_lama FROM warga WHERE id_warga = p_id_warga FOR UPDATE;
    INSERT INTO pengajuan_bantuan (id_warga, jenis_bantuan, tanggal_pengajuan, status_pengajuan)
    VALUES (p_id_warga, p_jenis, CURDATE(), 'diajukan');
    UPDATE warga SET jumlah_pengajuan = jumlah_pengajuan + 1 WHERE id_warga = p_id_warga;
    INSERT INTO riwayat_perubahan (id_warga, id_petugas, data_diubah, nilai_lama, nilai_baru)
    VALUES (p_id_warga, p_id_petugas, 'jumlah_pengajuan', v_lama, v_lama + 1);
    COMMIT;
END$$
DELIMITER ;

CALL sp_ajukan_bantuan(4, 'BPNT', 1);                     -- C1: sukses -> 3, 3, 2
CALL sp_ajukan_bantuan(4, 'PKH', 99);                     -- C2: ERROR 1452 (fk_riwayat_petugas)
-- query cek -> hasil: 3, 3, 2 (tidak berubah dari C1)

SELECT w.id_warga, w.jumlah_pengajuan AS kolom_counter,
       (SELECT COUNT(*) FROM pengajuan_bantuan p WHERE p.id_warga = w.id_warga) AS hitung_nyata
FROM warga w WHERE w.id_warga = 4;                        -- hasil: 3 = 3

-- ===== TEST D: isolasi (dua sesi: terminal Laragon + phpMyAdmin) =====
-- Sesi 1 (terminal): START TRANSACTION;
--                    UPDATE warga SET kondisi_ekonomi = 'uji isolasi' WHERE id_warga = 1;
--                    SELECT kondisi_ekonomi FROM warga WHERE id_warga = 1;  -- 'uji isolasi'
-- Sesi 2 (phpMyAdmin): SELECT kondisi_ekonomi FROM warga WHERE id_warga = 1; -- nilai LAMA
-- Sesi 1:            ROLLBACK;
-- Sesi 2:            SELECT yang sama -> tetap nilai lama