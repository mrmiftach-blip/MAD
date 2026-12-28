# Panduan memasang website WTP versi PHP di DomaiNesia

Versi ini **tidak memerlukan Node.js**. Yang dibutuhkan hanya PHP 8.1 atau lebih baru dan MySQL.
Semua langkah dilakukan lewat cPanel.

**Isi zip `Website_WTP_PHP.zip`:**

| Isi | Untuk apa |
|---|---|
| `website.zip` | Website, portal, dan LabTrack_Pro versi web. Ini yang diunggah. |
| `database/hosting.sql` | Database lengkap: tabel, 31 akun, struktur organisasi |
| `database/portal.sql` | Hanya tabel portal, untuk yang membawa data lama (Langkah 2B) |

---

## Langkah 1. Cadangkan isi website sekarang

1. Masuk ke MyDomaiNesia, buka layanan hosting, lalu klik **Login to cPanel**.
2. **Cari folder domain Anda.** Buka menu **Domains**, cari baris `wtp-bintan.web.id`, lalu catat isi kolom
   **Document Root**. Folder inilah yang dimaksud "folder domain" di seluruh panduan ini.
   Satu akun hosting bisa berisi beberapa website. Jika folder `public_html` dipakai website lain, **jangan** mengunggah ke sana.
   Buka **File Manager**, lalu masuk ke folder domain tersebut.
3. Klik **Settings** di kanan atas, centang **Show Hidden Files**, lalu simpan.
4. Jika folder itu sudah berisi file, pilih semuanya, klik **Compress**, lalu **Download** hasilnya ke komputer.

Jika isinya WordPress atau website lain yang masih dipakai, **berhenti di sini** dan tanyakan dulu.
Memasang website ini akan menggantikan halaman depannya.

## Langkah 2. Buat database

1. Di cPanel buka **MySQL Databases** (atau **Manage My Databases**).
2. Buat database, misalnya `wtp`. cPanel menambahkan awalan, jadi nama lengkapnya seperti `namacpanel_wtp`.
3. Buat user, misalnya `wtpuser`, dengan password dari **Password Generator**.
   Pakai huruf dan angka saja supaya mudah disalin.
4. Di **Add User To Database**, pilih user dan database tadi, klik **Add**, centang **ALL PRIVILEGES**, lalu simpan.
5. Catat nama database lengkap, nama user lengkap, dan password.

Lalu pilih A atau B.

**A. Mulai dengan data kosong (disarankan)**

1. Buka **phpMyAdmin** di cPanel, lalu klik nama database Anda di panel kiri.
2. Tab **Import**, pilih `database/hosting.sql`, klik **Import**.

**B. Membawa data LabTrack_Pro dari komputer (XAMPP)**

1. Di komputer, buka http://localhost/phpmyadmin, klik database `labtrack_pro`, tab **Export**, klik **Export**.
2. Di phpMyAdmin hosting, klik database Anda, tab **Import**, pilih file hasil export itu.
3. Import lagi `database/portal.sql`.

Bekerja hanya di database WTP ini. Jangan mengubah database lain di akun yang sama.

**Jika import pernah berhenti di tengah** (misalnya error #1064), tidak perlu menghapus apa pun.
Import ulang `hosting.sql` yang terbaru ke database yang sama. Isi yang sudah masuk tidak akan dobel.

Hasil akhirnya ada 6 tabel: `documents`, `lab_data`, `login_attempts`, `personnel`, `site_settings`, `users`.

## Langkah 3. Unggah website

1. Di **File Manager**, masuk ke folder domain (Document Root dari Langkah 1).
2. Klik **Upload**, pilih `website.zip`.
3. Klik kanan `website.zip`, pilih **Extract**, lalu hapus `website.zip`.
4. Pastikan `index.html`, `.htaccess`, dan folder `api`, `assets`, `labtrack`, `portal` terlihat langsung di folder domain.

## Langkah 4. Isi data database

1. Masuk ke folder `api`.
2. Klik kanan `konfigurasi.contoh.php`, pilih **Copy**, dan simpan salinannya dengan nama `konfigurasi.php`.
3. Klik kanan `konfigurasi.php`, pilih **Edit**, isi tiga baris ini, lalu simpan:

```php
    'db_nama' => 'namacpanel_wtp',
    'db_user' => 'namacpanel_wtpuser',
    'db_password' => 'password dari Langkah 2',
```

Jangan hapus tanda kutip dan koma. File ini rahasia, jangan dikirim ke siapa pun.

## Langkah 5. Pilih versi PHP

1. Di cPanel buka **Select PHP Version** (atau **MultiPHP Manager**).
2. Pilih **8.1 atau lebih baru**, lalu simpan.
3. Jika ada daftar **Extensions**, pastikan `pdo_mysql` (atau `nd_pdo_mysql`) tercentang.

## Langkah 6. Periksa pemasangan

Buka https://wtp-bintan.web.id/api/health

- `"status":"ok"` berarti semuanya siap.
- `"status":"ada masalah"` akan menyebutkan apa yang salah. Lihat tabel di bawah.

## Langkah 7. Paksa HTTPS

Di cPanel buka **Domains**, lalu nyalakan **Force HTTPS Redirect** untuk `wtp-bintan.web.id`.
Ini wajib, karena password dikirim saat login.

## Langkah 8. Coba website

1. Buka https://wtp-bintan.web.id. Halaman depan harus tampil.
2. Klik **Masuk portal**, lalu masuk dengan akun Super User dari file Excel Anda.
3. Buka **LabTrack_Pro**. Harus langsung terbuka tanpa login lagi.
4. Coba **input satu data**, lalu **ubah** dan **hapus** lewat menu Data.
5. Coba unggah satu file di **Dokumen dan SOP**.
6. Isi alamat, telepon, dan email di **Kontak Halaman Depan**.

**Foto halaman depan (opsional):** unggah foto dengan nama persis `foto-wtp.jpg` ke folder `assets`. Sebaiknya di bawah 500 KB.

---

## Aplikasi Android

Supaya aplikasi di HP memakai data yang sama dengan website, bangun ulang dengan alamat baru:

```powershell
flutter build apk --release --dart-define=API_BASE_URL=https://wtp-bintan.web.id/api
```

## Cadangan rutin

Seminggu sekali, simpan dua hal ini ke komputer:

- Database: phpMyAdmin, tab **Export**.
- Folder `api/_data`, isinya dokumen yang diunggah.

Saat memperbarui website nanti, jangan hapus `api/konfigurasi.php` dan folder `api/_data`.

## Jika ada masalah

| Gejala | Penyebab dan solusi |
|---|---|
| Masih muncul website lama | Tekan Ctrl+F5. Jika tetap, file belum diekstrak langsung di folder domain. |
| Error 500 di semua halaman | Ada baris `.htaccess` yang tidak didukung hosting. Kirim screenshot-nya ke saya. |
| `/api/health` tampil 404 | File `.htaccess` di folder `api` tidak ikut. Nyalakan Show Hidden Files, lalu ekstrak ulang. |
| "membutuhkan PHP 8.1" | Ulangi Langkah 5. |
| "File api/konfigurasi.php belum dibuat" | Ulangi Langkah 4. |
| "User atau password database salah" | Periksa `db_user` dan `db_password`. Ingat awalan nama cPanel. |
| "Nama database salah, atau user belum ditambahkan" | Periksa `db_nama`, lalu ulangi Langkah 2 nomor 4. |
| "Tabel database belum lengkap" | Import file SQL di Langkah 2. |
| "Folder api/_data tidak bisa ditulis" | Di File Manager, atur Permissions folder `api/_data` menjadi 755. |
| Bisa input data, tetapi ubah atau hapus gagal (error 403 atau 405) | Hosting memblokir metode PUT dan DELETE. Minta support DomaiNesia mengizinkannya, atau beri tahu saya. |
| "File melebihi batas unggah hosting" | Di **MultiPHP INI Editor** atau **Options** PHP, ubah `post_max_size` menjadi 20M. |
