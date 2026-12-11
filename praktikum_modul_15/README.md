# Praktikum Modul 15: TepatSasar

Sistem pendataan dan verifikasi bantuan sosial (SDG 1 Tanpa Kemiskinan).

## Proses Bisnis
Pendataan warga, pengajuan bantuan, verifikasi lapangan, pembaruan status, dan penelusuran riwayat.

## Rancangan
| Proses | MySQL | Cassandra |
|---|---|---|
| Pendataan warga | warga, rt, petugas | warga_by_rt |
| Pengajuan bantuan | pengajuan_bantuan | pengajuan_by_warga |
| Verifikasi lapangan | verifikasi_lapangan | verifikasi_by_warga |

![Proses bisnis](design/proses_bisnis.png)
![Rancangan database](design/rancangan_database.png)

## Cara Menjalankan
Dari folder `target-db`, dengan container `cassandra-db` aktif:

```powershell
Get-Content 04_struktur_keyspace.cql | docker exec -i cassandra-db cqlsh
pip install cassandra-driver pyasyncore
python migration\transformation\02_transform_cassandra.py
python migration\loading\03_load_cassandra.py
Get-Content modul15_crud.cql | docker exec -i cassandra-db cqlsh
```
