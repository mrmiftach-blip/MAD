# Panduan memasang website WTP di DomaiNesia

Ikuti berurutan. Tidak ada yang perlu dijalankan di komputer Anda, semuanya lewat cPanel.

**Isi zip `Website_WTP_Tahap1.zip`:**

| Isi | Untuk apa |
|---|---|
| `aplikasi.zip` | Website, portal, dan LabTrack_Pro versi web. Ini yang diunggah ke hosting. |
| `database/hosting.sql` | Database lengkap: tabel, 31 akun, struktur organisasi |
| `database/portal.sql` | Hanya tabel portal, untuk yang membawa data lama (lihat Langkah 2B) |
| `frontend/` | Kode sumber Flutter terbaru. Tidak diunggah. |

---

## Langkah 0. Cek paket hosting

1. Masuk ke MyDomaiNesia, buka layanan hosting Anda, lalu klik **Login to cPanel**.
2. Ketik `node` di kolom pencarian cPanel.
3. Harus ada menu **Setup Node.js App**.

Menurut panduan DomaiNesia, Node.js tersedia di paket Nimbus Go dan Nimbus Plus (paket lama: Super ke atas).
Nimbus One belum mendukung. Jika menunya tidak ada, paket perlu di-upgrade dulu.

Buka menu itu, klik **Create Application**, dan lihat pilihan **Node.js version**. Website ini butuh **versi 20 atau lebih baru**.
Jangan klik Create dulu.

## Langkah 1. Cadangkan website lama

Jika domain sudah berisi website:

1. Buka **File Manager**, masuk ke folder domain (biasanya `public_html`).
2. Pilih semua isinya, klik **Compress**, lalu **Download** hasilnya ke komputer.
3. Ubah nama `index.html` atau `index.php` lama, misalnya menjadi `index-lama.html`. Jika tidak, halaman lama yang akan tetap tampil.

Jika isinya WordPress atau aplikasi lain yang masih dipakai, **berhenti di sini** dan tanyakan dulu.

## Langkah 2. Buat database

1. Di cPanel buka **MySQL Databases** (atau **Manage My Databases**).
2. Buat database, misalnya `wtp`. cPanel menambahkan awalan, jadi nama lengkapnya seperti `namacpanel_wtp`.
3. Buat user, misalnya `wtpuser`, dengan password dari **Password Generator**. Catat password itu.
4. Di bagian **Add User To Database**, pilih user dan database tadi, klik **Add**, centang **ALL PRIVILEGES**, lalu simpan.
5. Catat tiga hal: nama database lengkap, nama user lengkap, dan password.

Lalu pilih A atau B.

**A. Mulai dengan data kosong (disarankan)**

1. Buka **phpMyAdmin** di cPanel, lalu klik nama database Anda di panel kiri.
2. Tab **Import**, pilih `database/hosting.sql`, klik **Import**.

**B. Membawa data LabTrack_Pro dari komputer (XAMPP)**

1. Di komputer, buka http://localhost/phpmyadmin, klik database `labtrack_pro`, tab **Export**, klik **Export**.
2. Di phpMyAdmin hosting, klik database Anda, tab **Import**, pilih file hasil export itu.
3. Import lagi `database/portal.sql`.

Hasil akhirnya ada 5 tabel: `documents`, `lab_data`, `personnel`, `site_settings`, `users`.

## Langkah 3. Unggah aplikasi

1. Buka **File Manager**. Di folder utama (`/home/namacpanel`, **bukan** di dalam `public_html`), buat folder `website-wtp`.
2. Masuk ke folder itu, klik **Upload**, pilih `aplikasi.zip`.
3. Klik kanan `aplikasi.zip`, pilih **Extract**, lalu hapus zip-nya.
4. Pastikan `package.json` terlihat langsung di dalam `website-wtp`.

## Langkah 4. Isi pengaturan `.env`

1. Di File Manager klik **Settings** (kanan atas), centang **Show Hidden Files**, simpan.
2. Di folder `website-wtp`, salin `.env.example` menjadi `.env`.
3. Klik kanan `.env`, pilih **Edit**, lalu isi:

```
DB_HOST=localhost
DB_PORT=3306
DB_USER=namacpanel_wtpuser
DB_PASSWORD="password dari Langkah 2"
DB_NAME=namacpanel_wtp
JWT_SECRET=teks acak minimal 32 karakter
CORS_ORIGIN=
```

Untuk `JWT_SECRET`, pakai **Password Generator** di cPanel dengan panjang 40, hanya huruf dan angka.
Jangan pakai contoh dari panduan ini. File `.env` bersifat rahasia, jangan dikirim ke siapa pun.

## Langkah 5. Jalankan aplikasi

1. Buka **Setup Node.js App**, klik **Create Application**, lalu isi:

| Kolom | Isi |
|---|---|
| Node.js version | 20 atau lebih baru |
| Application mode | Production |
| Application root | `website-wtp` |
| Application URL | `wtp-bintan.web.id` (kolom di belakangnya dikosongkan) |
| Application startup file | `src/server.js` |

2. Klik **Create**.
3. Klik **Run NPM Install** dan tunggu sampai selesai.
4. Klik **Restart**.

## Langkah 6. Paksa HTTPS

Di cPanel buka **Domains**, lalu nyalakan **Force HTTPS Redirect** untuk `wtp-bintan.web.id`.
Ini wajib, karena password dikirim saat login.

## Langkah 7. Periksa

1. Buka https://wtp-bintan.web.id/health. Harus muncul `"status":"ok"`.
2. Buka https://wtp-bintan.web.id. Halaman depan harus tampil.
3. Klik **Masuk portal**, lalu masuk dengan akun Super User dari file Excel Anda.
4. Buka menu **LabTrack_Pro**. Harus langsung terbuka tanpa login lagi.
5. Buka **Kontak Halaman Depan** dan isi alamat, telepon, dan email.

**Foto halaman depan (opsional):** unggah foto dengan nama persis `foto-wtp.jpg` ke `website-wtp/public/assets`. Sebaiknya di bawah 500 KB.

---

## Aplikasi Android

Supaya aplikasi di HP memakai data yang sama dengan website, bangun ulang dengan alamat baru:

```powershell
flutter build apk --release --dart-define=API_BASE_URL=https://wtp-bintan.web.id/api
```

## Cadangan rutin

Seminggu sekali, simpan dua hal ini ke komputer:

- Database: phpMyAdmin, tab **Export**.
- Dokumen yang diunggah: folder `website-wtp/penyimpanan`.

Saat memperbarui aplikasi nanti, jangan hapus `.env` dan folder `penyimpanan`.

## Jika ada masalah

| Gejala | Penyebab dan solusi |
|---|---|
| Masih muncul website lama | `index.html` atau `index.php` lama masih ada di folder domain. Lihat Langkah 1. |
| "We're sorry, but something went wrong" atau error 503 | `.env` belum ada, `JWT_SECRET` masih contoh, atau NPM Install belum selesai. Perbaiki lalu **Restart**. |
| Login: "Database tidak terhubung" | `DB_USER`, `DB_PASSWORD`, atau `DB_NAME` salah. Ingat awalan nama cPanel. |
| Login: "Terjadi kesalahan pada server" | File SQL belum di-import, atau di-import ke database yang salah. |
| Error saat import SQL | Klik nama database dulu di panel kiri sebelum Import. |
| Perubahan `.env` tidak berpengaruh | Klik **Restart** di Setup Node.js App. |
