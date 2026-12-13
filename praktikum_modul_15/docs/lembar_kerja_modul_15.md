**LEMBAR KERJA PRAKTIKUM MODUL 15**

**PROYEK PERANCANGAN BASIS DATA**

Praktik Basis Data (RPL24108) – Pertemuan 15

# A. Identitas Proyek Kelompok

| **Komponen**                     | **Keterangan**                                                                                                                                   |
|----------------------------------|--------------------------------------------------------------------------------------------------------------------------------------------------|
| Nama kelompok                    | Kelompok SDG 1 / Kelas 1C                                                                                                                        |
| Anggota kelompok (NIM & Nama)    | Evan Bhagaskara (264311068); Ikhzaniero Ardyana Juniar (264311070); Muhammad Andy Dwi Subandi (264311076)                                        |
| Objek & proses bisnis organisasi | TepatSasar, sistem pendataan dan verifikasi bantuan sosial (SDG 1 Tanpa Kemiskinan): pendataan warga, pengajuan bantuan, dan verifikasi lapangan |
| DBMS sumber                      | MySQL 8.4.3 (InnoDB)                                                                                                                             |
| DBMS tujuan migrasi              | Apache Cassandra 5.0, keyspace tepatsasar_cassandra                                                                                              |
| Tautan repositori Git            | https://github.com/Ndyy423/Basdat_HulaHulik.git                                                                                                  |

# Pre-Test

1\. Mengapa perancangan struktur basis data harus berangkat dari
pemahaman proses bisnis organisasi?

Jawaban:

<table>
<colgroup>
<col style="width: 100%" />
</colgroup>
<tbody>
<tr class="odd">
<td><p>Basis data dibuat untuk mendukung kegiatan nyata organisasi,
sehingga strukturnya harus sesuai dengan alur kerja tersebut. Dengan
memahami proses bisnis, perancang dapat:</p>
<blockquote>
<p>• menentukan data yang benar-benar perlu disimpan;</p>
<p>• menetapkan entitas, atribut, dan relasi antardata dengan tepat;
dan</p>
<p>• mengurangi risiko data ganda, data yang terlewat, atau struktur
yang harus dirombak.</p>
</blockquote></td>
</tr>
</tbody>
</table>

2\. Bagaimana cara memastikan struktur data pada DBMS tujuan tetap
selaras dengan kebutuhan data organisasi?

Jawaban:

<table>
<colgroup>
<col style="width: 100%" />
</colgroup>
<tbody>
<tr class="odd">
<td><p>Keselarasan dipastikan dengan membandingkan struktur di DBMS
tujuan dengan proses bisnis dan data pada DBMS sumber. Langkahnya
sebagai berikut:</p>
<blockquote>
<p>• memetakan setiap proses bisnis ke tabel atau koleksi yang
sesuai;</p>
<p>• menyesuaikan rancangan dengan karakteristik DBMS tujuan, tanpa
menghilangkan data atau hubungan yang penting;</p>
<p>• memeriksa jumlah dan isi data setelah migrasi; dan</p>
<p>• menguji apakah kebutuhan data dalam proses bisnis dapat dipenuhi
melalui operasi pada DBMS tujuan.</p>
</blockquote></td>
</tr>
</tbody>
</table>

3\. Operasi dasar apa saja yang wajib dibuktikan saat unjuk kerja pada
DBMS tujuan migrasi?

Jawaban:

<table>
<colgroup>
<col style="width: 100%" />
</colgroup>
<tbody>
<tr class="odd">
<td><p>Operasi yang wajib dibuktikan adalah CRUD, yang terdiri atas:</p>
<blockquote>
<p>• INSERT, untuk menambahkan data baru;</p>
<p>• SELECT, untuk menampilkan dan menyaring data;</p>
<p>• UPDATE, untuk memperbarui data yang sudah ada; dan</p>
<p>• DELETE, untuk menghapus data tertentu.</p>
</blockquote>
<p>Pada Apache Cassandra, keempat operasi dijalankan dengan CQL melalui
cqlsh, yaitu INSERT, SELECT, UPDATE, dan DELETE.</p></td>
</tr>
</tbody>
</table>

# Rancangan Basis Data Berbasis Proses Bisnis

## 1. Alur Proses Bisnis Organisasi

|                                         |
|-----------------------------------------|
| ![Proses bisnis](../design/proses_bisnis.png)  |

## 2. Rancangan Struktur Database

|                                         |
|-----------------------------------------|
| ![Rancangan database](../design/rancangan_database.png)  |

# B. Pemetaan Proses Bisnis ke Struktur Database

| **No.** | **Proses Bisnis Utama**                    | **Tabel di MySQL (Jika Tetap)**                                     | **Struktur / Koleksi di DBMS Tujuan**                                                             |
|---------|--------------------------------------------|---------------------------------------------------------------------|---------------------------------------------------------------------------------------------------|
| 1       | Pendataan warga prasejahtera               | warga, rt, petugas                                                  | warga_by_rt: partisi per id_rt                                                                    |
| 2       | Pengajuan bantuan dan pemantauan statusnya | pengajuan_bantuan, warga (juga riwayat_perubahan sebagai log audit) | pengajuan_by_warga: partisi per id_warga, terbaru di urutan atas, identitas warga didenormalisasi |
| 3       | Verifikasi lapangan                        | verifikasi_lapangan, petugas                                        | verifikasi_by_warga: partisi per id_warga, terbaru di urutan atas                                 |

# Skrip Pembuatan Database

## 1. MySQL/MariaDB (DDL dan Data Uji)

Skrip: [tepatsasar_utama.sql](../mysql/tepatsasar_utama.sql) dan [index-optimization.sql](../mysql/index-optimization.sql)

## 2. DBMS Tujuan (Struktur dan Data Migrasi)

Skrip: [04_struktur_keyspace.cql](../target-db/04_struktur_keyspace.cql) dan [modul15_crud.cql](../target-db/modul15_crud.cql)

# C. Bukti Unjuk Kerja CRUD pada DBMS Tujuan

<table>
<colgroup>
<col style="width: 17%" />
<col style="width: 41%" />
<col style="width: 41%" />
</colgroup>
<thead>
<tr class="header">
<th><strong>Operasi</strong></th>
<th><strong>Perintah yang Dijalankan</strong></th>
<th><strong>Hasil / Kondisi Data Setelah Eksekusi</strong></th>
</tr>
<tr class="odd">
<th>SELECT</th>
<th>SELECT id_warga, nama_warga, tanggal_pengajuan, id_pengajuan,
jenis_bantuan, status_pengajuan<br />
FROM tepatsasar_cassandra.pengajuan_by_warga<br />
WHERE id_warga = 1;</th>
<th>4 baris milik Budi (id_pengajuan 8, 7, 2, 1), terurut dari tanggal
terbaru.</th>
</tr>
<tr class="header">
<th>INSERT</th>
<th>INSERT INTO tepatsasar_cassandra.pengajuan_by_warga (id_warga,
tanggal_pengajuan, id_pengajuan, nik, nama_warga, kategori_kerentanan,
jenis_bantuan, status_pengajuan)<br />
VALUES (1, '2026-11-28', 999001, '3577010101010001', 'Budi', 'lansia',
'BLT', 'diajukan');</th>
<th>Baris 999001 (BLT) bertambah dengan status diajukan.</th>
</tr>
<tr class="odd">
<th>UPDATE</th>
<th>UPDATE tepatsasar_cassandra.pengajuan_by_warga<br />
SET status_pengajuan = 'disetujui'<br />
WHERE id_warga = 1 AND tanggal_pengajuan = '2026-11-28' AND id_pengajuan
= 999001;</th>
<th>Diharapkan: status baris 999001 menjadi disetujui.</th>
</tr>
<tr class="header">
<th>DELETE</th>
<th>DELETE FROM tepatsasar_cassandra.pengajuan_by_warga<br />
WHERE id_warga = 1 AND tanggal_pengajuan = '2026-11-28' AND id_pengajuan
= 999001;</th>
<th>Baris 999001 hilang; SELECT menampilkan kembali 4 baris.</th>
</tr>
</thead>
<tbody>
</tbody>
</table>

## Screenshot Hasil Eksekusi

**1. SELECT**

![01_select](../evidence/01_select.png)

**2. INSERT**

![02_insert](../evidence/02_insert.png)

**3. UPDATE**

![03_update](../evidence/03_update.png)

**4. DELETE**

![04_delete](../evidence/04_delete.png)

**5. Verifikasi setelah DELETE (SELECT)**

![05_verifikasi](../evidence/05_verifikasi.png)

# Post-Test

1\. Jelaskan keterkaitan antara proses bisnis organisasi yang Anda pilih
dengan struktur database yang dibuat!

Jawaban:

|                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                |
|----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Proses bisnis TepatSasar terdiri atas pendataan warga, pengajuan bantuan, dan verifikasi lapangan. Setiap proses memiliki wadah data sendiri. Di MySQL, data warga disimpan pada tabel warga, pengajuan pada pengajuan_bantuan, dan hasil survei pada verifikasi_lapangan, yang dihubungkan dengan Foreign Key. Di Cassandra, tabel dirancang berdasarkan kebutuhan baca: warga_by_rt untuk daftar warga per RT, pengajuan_by_warga untuk riwayat pengajuan, dan verifikasi_by_warga untuk riwayat verifikasi. |

2\. Apa perbedaan cara menjalankan SELECT, INSERT, UPDATE, dan DELETE
antara MySQL dan DBMS tujuan kelompok Anda?

Jawaban:

<table>
<colgroup>
<col style="width: 100%" />
</colgroup>
<tbody>
<tr class="odd">
<td>Perintah dasarnya mirip karena CQL menyerupai SQL, tetapi aturannya
berbeda:<br />
• SELECT: MySQL mendukung JOIN dan penyaringan yang fleksibel. Cassandra
tidak mendukung JOIN, dan penyaringan sebaiknya mengikuti partition
key.<br />
• INSERT: MySQL menolak Primary Key yang sama, sedangkan Cassandra
menimpa baris lama (upsert).<br />
• UPDATE: MySQL dapat memakai berbagai kondisi WHERE. Cassandra
mewajibkan Primary Key lengkap untuk kolom biasa, dan baris baru dapat
terbentuk jika kunci belum ada.<br />
• DELETE: pada percobaan kelompok, Cassandra menghapus satu baris dengan
Primary Key lengkap. MySQL dapat menghapus berdasarkan kondisi lain dan
tetap memeriksa Foreign Key.</td>
</tr>
</tbody>
</table>

3\. Kendala apa yang muncul saat mengimplementasikan rancangan ke DBMS
tujuan dan bagaimana kelompok menyelesaikannya?

Jawaban:

<table>
<colgroup>
<col style="width: 100%" />
</colgroup>
<tbody>
<tr class="odd">
<td>Kendala saat implementasi pada Modul 13 dan penyelesaiannya:<br />
• cassandra-driver gagal dijalankan pada Python 3.13 karena modul
asyncore sudah dihapus. Solusinya memasang pyasyncore.<br />
• Ekstensi Database Client di VS Code gagal terhubung karena driver JDBC
tidak terunduh. Solusinya membuat skrip jalankan_cql.py untuk
mengeksekusi CQL.<br />
• Sebagian id_rt bernilai NULL, padahal kolom Primary Key di Cassandra
tidak boleh NULL. Solusinya mengubah NULL menjadi 0 pada tahap
transformasi.</td>
</tr>
</tbody>
</table>
