-- MySQL dump 10.13  Distrib 8.4.3, for Win64 (x86_64)
--
-- Host: localhost    Database: tepatsasar_utama
-- ------------------------------------------------------
-- Server version	8.4.3

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Current Database: `tepatsasar_utama`
--

CREATE DATABASE /*!32312 IF NOT EXISTS*/ `tepatsasar_utama` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci */ /*!80016 DEFAULT ENCRYPTION='N' */;

USE `tepatsasar_utama`;

--
-- Table structure for table `pengajuan_bantuan`
--

DROP TABLE IF EXISTS `pengajuan_bantuan`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `pengajuan_bantuan` (
  `id_pengajuan` int unsigned NOT NULL AUTO_INCREMENT,
  `id_warga` int unsigned NOT NULL,
  `jenis_bantuan` varchar(50) NOT NULL,
  `tanggal_pengajuan` date NOT NULL,
  `status_pengajuan` enum('diajukan','diverifikasi','disetujui','ditolak') NOT NULL DEFAULT 'diajukan',
  PRIMARY KEY (`id_pengajuan`),
  KEY `idx_pengajuan_warga` (`id_warga`),
  KEY `idx_pengajuan_tanggal` (`tanggal_pengajuan`),
  KEY `idx_pengajuan_status_tanggal` (`status_pengajuan`,`tanggal_pengajuan`),
  KEY `idx_pengajuan_jenis_status` (`jenis_bantuan`,`status_pengajuan`),
  CONSTRAINT `fk_pengajuan_warga` FOREIGN KEY (`id_warga`) REFERENCES `warga` (`id_warga`) ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=17 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `pengajuan_bantuan`
--

LOCK TABLES `pengajuan_bantuan` WRITE;
/*!40000 ALTER TABLE `pengajuan_bantuan` DISABLE KEYS */;
INSERT INTO `pengajuan_bantuan` VALUES (1,1,'PKH','2026-10-05','diajukan'),(2,1,'BPNT','2026-10-06','diverifikasi'),(3,2,'BLT','2026-10-06','diajukan'),(4,3,'PKH','2026-10-07','disetujui'),(5,3,'BPNT','2026-10-07','diajukan'),(6,3,'BLT','2026-10-08','diverifikasi'),(7,1,'BLT','2026-10-20','diajukan'),(8,1,'PKH','2026-10-21','diajukan'),(10,4,'PKH','2026-11-06','diajukan'),(11,5,'BLT','2025-06-06','diverifikasi'),(12,6,'PKH','2025-06-07','disetujui'),(13,7,'BPNT','2025-06-08','ditolak'),(14,8,'BLT','2025-06-09','diajukan'),(15,9,'PKH','2025-06-10','diverifikasi'),(16,10,'BPNT','2025-06-11','disetujui');
/*!40000 ALTER TABLE `pengajuan_bantuan` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `petugas`
--

DROP TABLE IF EXISTS `petugas`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `petugas` (
  `id_petugas` int unsigned NOT NULL AUTO_INCREMENT,
  `nama` varchar(100) NOT NULL,
  `username` varchar(50) NOT NULL,
  `password` varchar(255) NOT NULL,
  `peran` enum('kader_rt','staf_kelurahan') NOT NULL,
  `id_rt` int unsigned DEFAULT NULL,
  PRIMARY KEY (`id_petugas`),
  UNIQUE KEY `uk_petugas_username` (`username`),
  KEY `idx_petugas_rt` (`id_rt`),
  CONSTRAINT `fk_petugas_rt` FOREIGN KEY (`id_rt`) REFERENCES `rt` (`id_rt`) ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `petugas`
--

LOCK TABLES `petugas` WRITE;
/*!40000 ALTER TABLE `petugas` DISABLE KEYS */;
INSERT INTO `petugas` VALUES (1,'Kader Contoh','kader1','hash_contoh','kader_rt',1),(2,'Staf Kelurahan Contoh','staf1','hash_contoh','staf_kelurahan',NULL);
/*!40000 ALTER TABLE `petugas` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `riwayat_perubahan`
--

DROP TABLE IF EXISTS `riwayat_perubahan`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `riwayat_perubahan` (
  `id_riwayat` bigint unsigned NOT NULL AUTO_INCREMENT,
  `id_warga` int unsigned NOT NULL,
  `id_petugas` int unsigned NOT NULL,
  `waktu_perubahan` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `data_diubah` varchar(50) COLLATE utf8mb4_general_ci NOT NULL,
  `nilai_lama` varchar(255) COLLATE utf8mb4_general_ci DEFAULT NULL,
  `nilai_baru` varchar(255) COLLATE utf8mb4_general_ci DEFAULT NULL,
  PRIMARY KEY (`id_riwayat`),
  KEY `idx_riwayat_warga` (`id_warga`),
  KEY `idx_riwayat_petugas` (`id_petugas`),
  CONSTRAINT `fk_riwayat_petugas` FOREIGN KEY (`id_petugas`) REFERENCES `petugas` (`id_petugas`) ON UPDATE CASCADE,
  CONSTRAINT `fk_riwayat_warga` FOREIGN KEY (`id_warga`) REFERENCES `warga` (`id_warga`) ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `riwayat_perubahan`
--

LOCK TABLES `riwayat_perubahan` WRITE;
/*!40000 ALTER TABLE `riwayat_perubahan` DISABLE KEYS */;
INSERT INTO `riwayat_perubahan` VALUES (1,3,1,'2026-11-23 15:12:49','kondisi_ekonomi','pedagang kecil','penghasilan menurun');
/*!40000 ALTER TABLE `riwayat_perubahan` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `rt`
--

DROP TABLE IF EXISTS `rt`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `rt` (
  `id_rt` int unsigned NOT NULL AUTO_INCREMENT,
  `nomor_rt` char(3) COLLATE utf8mb4_general_ci NOT NULL,
  `nomor_rw` char(3) COLLATE utf8mb4_general_ci NOT NULL,
  `kelurahan` varchar(100) COLLATE utf8mb4_general_ci NOT NULL,
  `kecamatan` varchar(100) COLLATE utf8mb4_general_ci NOT NULL,
  `nama_ketua_rt` varchar(100) COLLATE utf8mb4_general_ci DEFAULT NULL,
  PRIMARY KEY (`id_rt`),
  UNIQUE KEY `uk_rt_wilayah` (`nomor_rt`,`nomor_rw`,`kelurahan`,`kecamatan`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `rt`
--

LOCK TABLES `rt` WRITE;
/*!40000 ALTER TABLE `rt` DISABLE KEYS */;
INSERT INTO `rt` VALUES (1,'01','01','Kelurahan Contoh','Kecamatan Contoh',NULL),(2,'01','02','Kelurahan Contoh','Kecamatan Contoh',NULL),(3,'02','01','Kelurahan Contoh','Kecamatan Contoh',NULL),(4,'02','02','Kelurahan Contoh','Kecamatan Contoh',NULL);
/*!40000 ALTER TABLE `rt` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `usulan_pengaduan`
--

DROP TABLE IF EXISTS `usulan_pengaduan`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `usulan_pengaduan` (
  `id_usulan` int unsigned NOT NULL AUTO_INCREMENT,
  `id_petugas` int unsigned NOT NULL,
  `id_rt` int unsigned NOT NULL,
  `nama_warga` varchar(100) COLLATE utf8mb4_general_ci NOT NULL,
  `alamat` varchar(255) COLLATE utf8mb4_general_ci NOT NULL,
  `uraian` text COLLATE utf8mb4_general_ci NOT NULL,
  `tanggal_usulan` date NOT NULL,
  `status_tindak_lanjut` enum('diterima','diproses','selesai','ditolak') COLLATE utf8mb4_general_ci NOT NULL DEFAULT 'diterima',
  PRIMARY KEY (`id_usulan`),
  KEY `idx_usulan_petugas` (`id_petugas`),
  KEY `idx_usulan_rt` (`id_rt`),
  CONSTRAINT `fk_usulan_petugas` FOREIGN KEY (`id_petugas`) REFERENCES `petugas` (`id_petugas`) ON UPDATE CASCADE,
  CONSTRAINT `fk_usulan_rt` FOREIGN KEY (`id_rt`) REFERENCES `rt` (`id_rt`) ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `usulan_pengaduan`
--

LOCK TABLES `usulan_pengaduan` WRITE;
/*!40000 ALTER TABLE `usulan_pengaduan` DISABLE KEYS */;
INSERT INTO `usulan_pengaduan` VALUES (1,1,1,'Pak Slamet','RT 01 RW 01','Lansia belum terdata dan belum menerima bantuan','2026-11-10','diterima');
/*!40000 ALTER TABLE `usulan_pengaduan` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `verifikasi_lapangan`
--

DROP TABLE IF EXISTS `verifikasi_lapangan`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `verifikasi_lapangan` (
  `id_verifikasi` int unsigned NOT NULL AUTO_INCREMENT,
  `id_warga` int unsigned NOT NULL,
  `id_petugas` int unsigned NOT NULL,
  `tanggal_verifikasi` date NOT NULL,
  `hasil_verifikasi` enum('layak','tidak_layak','perlu_tinjau') NOT NULL,
  `catatan` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id_verifikasi`),
  KEY `idx_verif_warga` (`id_warga`),
  KEY `idx_verif_petugas` (`id_petugas`),
  CONSTRAINT `fk_verif_petugas` FOREIGN KEY (`id_petugas`) REFERENCES `petugas` (`id_petugas`) ON UPDATE CASCADE,
  CONSTRAINT `fk_verif_warga` FOREIGN KEY (`id_warga`) REFERENCES `warga` (`id_warga`) ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `verifikasi_lapangan`
--

LOCK TABLES `verifikasi_lapangan` WRITE;
/*!40000 ALTER TABLE `verifikasi_lapangan` DISABLE KEYS */;
INSERT INTO `verifikasi_lapangan` VALUES (1,1,1,'2026-10-03','layak','Rumah semi permanen'),(2,2,1,'2026-10-03','layak','Penyandang disabilitas'),(3,3,2,'2026-10-04','perlu_tinjau','Penghasilan perlu dicek ulang'),(4,4,1,'2026-11-06','layak','Survei rumah Rina'),(5,6,1,'2026-08-20','layak','Data simulasi'),(6,9,2,'2026-08-17','layak','Data simulasi'),(7,12,1,'2025-01-12','layak','Data simulasi'),(8,15,2,'2025-01-09','layak','Data simulasi');
/*!40000 ALTER TABLE `verifikasi_lapangan` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `warga`
--

DROP TABLE IF EXISTS `warga`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `warga` (
  `id_warga` int unsigned NOT NULL AUTO_INCREMENT,
  `id_petugas` int unsigned NOT NULL,
  `id_rt` int unsigned DEFAULT NULL,
  `nik` char(16) NOT NULL,
  `nama` varchar(100) NOT NULL,
  `alamat` varchar(255) NOT NULL,
  `kategori_kerentanan` varchar(50) DEFAULT NULL,
  `kondisi_ekonomi` varchar(100) DEFAULT NULL,
  `tanggal_dicatat` date NOT NULL,
  `jumlah_pengajuan` int unsigned NOT NULL DEFAULT '0',
  PRIMARY KEY (`id_warga`),
  UNIQUE KEY `uk_warga_nik` (`nik`),
  KEY `idx_warga_petugas` (`id_petugas`),
  KEY `idx_warga_nama` (`nama`),
  KEY `idx_warga_rt` (`id_rt`),
  CONSTRAINT `fk_warga_petugas` FOREIGN KEY (`id_petugas`) REFERENCES `petugas` (`id_petugas`) ON UPDATE CASCADE,
  CONSTRAINT `fk_warga_rt` FOREIGN KEY (`id_rt`) REFERENCES `rt` (`id_rt`) ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=16 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `warga`
--

LOCK TABLES `warga` WRITE;
/*!40000 ALTER TABLE `warga` DISABLE KEYS */;
INSERT INTO `warga` VALUES (1,1,1,'3577010101010001','Budi','RT 01 RW 01','lansia','tidak berpenghasilan tetap','2026-10-01',4),(2,1,2,'3577010101010002','Siti','RT 01 RW 02','disabilitas','buruh harian','2026-10-01',1),(3,1,3,'3577010101010003','Joko','RT 02 RW 01','keluarga miskin','penghasilan menurun','2026-10-02',3),(4,1,4,'3577010101010004','Rina','RT 02 RW 02','keluarga miskin','tidak bekerja','2026-10-02',1),(5,2,NULL,'3577000000047915','Warga 47915','RT 16 RW 06','yatim piatu','pedagang kecil','2026-08-18',1),(6,1,NULL,'3577000000047914','Warga 47914','RT 15 RW 05','keluarga miskin','buruh harian','2026-08-17',1),(7,2,NULL,'3577000000047913','Warga 47913','RT 14 RW 04','disabilitas','tidak bekerja','2026-08-16',1),(8,1,NULL,'3577000000047912','Warga 47912','RT 13 RW 03','lansia','pedagang kecil','2026-08-15',1),(9,2,NULL,'3577000000047911','Warga 47911','RT 12 RW 02','yatim piatu','buruh harian','2026-08-14',1),(10,1,NULL,'3577000000047910','Warga 47910','RT 11 RW 01','keluarga miskin','tidak bekerja','2026-08-13',1),(11,2,NULL,'3577000000047929','Warga 47929','RT 10 RW 10','disabilitas','buruh harian','2025-01-10',0),(12,1,NULL,'3577000000047928','Warga 47928','RT 09 RW 09','lansia','tidak bekerja','2025-01-09',0),(13,2,NULL,'3577000000047927','Warga 47927','RT 08 RW 08','yatim piatu','pedagang kecil','2025-01-08',0),(14,1,NULL,'3577000000047926','Warga 47926','RT 07 RW 07','keluarga miskin','buruh harian','2025-01-07',0),(15,2,NULL,'3577000000047925','Warga 47925','RT 06 RW 06','disabilitas','tidak bekerja','2025-01-06',0);
/*!40000 ALTER TABLE `warga` ENABLE KEYS */;
UNLOCK TABLES;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-12-01 12:26:46
