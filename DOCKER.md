# Menjalankan QLS Moodle dengan Docker

Setup ini membungkus Moodle (Apache + PHP 8.2), PostgreSQL, dan Redis (session/cache)
ke dalam tiga container yang bisa dijalankan dengan satu perintah, tanpa perlu
XAMPP.

## Struktur

- `Dockerfile` — image PHP 8.2 + Apache dengan seluruh ekstensi yang disyaratkan
  Moodle 5.1 (`public/admin/environment.xml`), Apache diarahkan ke `public/`
  sesuai struktur webroot baru Moodle 5.x.
- `docker/config.docker.php` — config Moodle khusus Docker, seluruh nilai
  (DB, wwwroot, Redis) diambil dari environment variable. Terpisah dari
  `config.php` lokal (XAMPP) agar tidak saling menimpa.
- `docker/entrypoint.sh` — menunggu database siap, lalu menjalankan installer
  CLI Moodle otomatis pada boot pertama (idempotent — dilewati jika sudah
  terinstal).
- `docker-compose.yml` — orkestrasi service `moodle`, `db` (PostgreSQL 16),
  `redis`.

## Cara menjalankan

1. Pastikan Docker Desktop sudah berjalan.
2. Salin `.env.example` menjadi `.env`, lalu isi password DB dan admin dengan
   nilai yang aman (`MOODLE_ADMIN_PASS` minimal 8 karakter, kombinasi huruf
   besar/kecil, angka, dan simbol).
3. Build & jalankan:

   ```
   docker compose up -d --build
   ```

4. Tunggu sampai container `moodle` selesai menjalankan installer (cek log):

   ```
   docker compose logs -f moodle
   ```

5. Buka `http://localhost:8080` (atau sesuai `MOODLE_HTTP_PORT`), login dengan
   `MOODLE_ADMIN_USER` / `MOODLE_ADMIN_PASS` dari `.env`.

## Perintah berguna

```
docker compose ps                  # status semua service
docker compose logs -f moodle      # log aplikasi
docker compose exec moodle bash    # masuk ke container Moodle
docker compose down                # stop (data tetap ada di volume)
docker compose down -v             # stop + hapus semua data (DB, moodledata)
```

## Catatan

- Data database dan `moodledata` disimpan di named volume (`db_data`,
  `moodledata`), jadi tetap ada meski container dihapus dan dibuat ulang —
  hanya hilang kalau eksplisit `docker compose down -v`.
- Setup ini terpisah total dari instalasi XAMPP lokal (`config.php` lokal,
  `moodledata` lokal tidak disentuh oleh Docker).
