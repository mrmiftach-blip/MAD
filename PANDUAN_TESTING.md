# Panduan Testing LabTrack_Pro (untuk Pemula)

Panduan ini menjelaskan cara menguji aplikasi LabTrack_Pro di 3 tingkat pengujian V-Model:
**Unit Testing → Integration Testing → System Testing**. Semua file test sudah disiapkan dan
**sudah dicoba berjalan dan lolos semua** (Flutter: 71 test, backend: 31 test).

Anda cukup menyalin file, menjalankan perintah, lalu membaca hasilnya. Tidak perlu menulis test dari nol.

---

## Daftar Isi

0. [Gambaran besar: V-Model di aplikasi ini](#0-gambaran-besar-v-model-di-aplikasi-ini)
1. [Persiapan (sekali saja)](#1-persiapan-sekali-saja)
2. [Dasar-dasar: apa itu file test?](#2-dasar-dasar-apa-itu-file-test)
3. [Level 1: Unit Testing](#3-level-1-unit-testing)
4. [Level 2: Integration Testing](#4-level-2-integration-testing)
5. [Level 3: System Testing (manual)](#5-level-3-system-testing-manual)
6. [Error yang sering muncul & solusinya](#6-error-yang-sering-muncul--solusinya)
7. [Contekan perintah](#7-contekan-perintah)
8. [Tips untuk laporan tugas](#8-tips-untuk-laporan-tugas)

---

## 0. Gambaran besar: V-Model di aplikasi ini

Di diagram V-Model, sisi kiri adalah tahap membuat (kebutuhan → desain → kode) dan sisi kanan adalah
tahap menguji. Setiap level test mengecek hasil dari satu tahap di sisi kiri.

| Level V-Model | Pertanyaan yang dijawab | Apa yang diuji di LabTrack_Pro | Cara | Butuh server/DB/emulator? |
|---|---|---|---|---|
| **Unit Testing** (cek *coding / desain detail*) | "Apakah satu potong kode bekerja benar?" | Fungsi shift, validasi range pH, model data, ViewModel login & input, 1 halaman (Login) dan 1 kolom angka | Otomatis (`flutter test`, `node --test`) | Tidak |
| **Integration Testing** (cek *desain arsitektur*) | "Apakah beberapa bagian bisa bekerja sama?" | ViewModel + Repository + ApiClient + penyimpanan token; Express + middleware role + validasi; API + MySQL; aplikasi di emulator + backend | Otomatis | Sebagian ya (lihat bagian 4) |
| **System Testing** (cek *kebutuhan sistem*) | "Apakah aplikasi utuh memenuhi kebutuhan user?" | Login 3 role, input tiap ±2 jam, shift otomatis, laporan per jam/shift/hari/bulan | Manual, pakai checklist | Ya, semua menyala |

> **Catatan istilah:** di Flutter ada 3 jenis test resmi: *unit test*, *widget test*, dan *integration test*.
> Widget test menguji **satu halaman/komponen** tanpa emulator, jadi di V-Model kita masukkan ke **Unit Testing**
> (sebagian dosen menyebutnya *component testing*, itu juga benar).

---

## 1. Persiapan (sekali saja)

### 1.1 Lokasi folder

Panduan ini memakai lokasi yang sama dengan `PANDUAN_XAMPP_WINDOWS.md`:

| Bagian | Lokasi di komputer Anda |
|---|---|
| Backend (Node/Express) | `D:\LabTrack_Pro\backend` |
| Frontend (Flutter) | `D:\Flutter\labtrack_pro` (atau `D:\LabTrack_Pro\frontend` jika memakai yang dari zip) |

Kalau lokasi Anda berbeda, ganti saja path di perintah-perintah di bawah.

### 1.2 Salin file test dari zip

Ekstrak `LabTrack_Pro_dengan_test.zip` ke folder sementara, misalnya `D:\temp\LabTrack_Pro`.
Lalu salin bagian-bagian ini:

**Ke proyek Flutter (`D:\Flutter\labtrack_pro`):**

| Salin dari zip | Ke | Isi |
|---|---|---|
| `frontend\test\` (seluruh folder) | `D:\Flutter\labtrack_pro\test\` | unit, widget, integration test (tanpa emulator) |
| `frontend\integration_test\` (seluruh folder) | `D:\Flutter\labtrack_pro\integration_test\` | test yang berjalan di emulator |
| `frontend\pubspec.yaml` | timpa `D:\Flutter\labtrack_pro\pubspec.yaml` | menambah `integration_test` |

Jika tidak ingin menimpa `pubspec.yaml`, cukup buka file itu dan tambahkan 2 baris di bawah `flutter_test`:

```yaml
dev_dependencies:
  flutter_test:
    sdk: flutter
  integration_test:       # <-- tambahkan baris ini
    sdk: flutter          # <-- dan baris ini (spasi harus sama persis)
  flutter_lints: ^6.0.0
```

> ⚠️ YAML sangat peka spasi. Pakai **spasi** (bukan Tab), dan `integration_test:` harus sejajar dengan `flutter_test:`.

**Ke backend (`D:\LabTrack_Pro\backend`):**

| Salin dari zip | Ke |
|---|---|
| `backend\test\` (seluruh folder) | `D:\LabTrack_Pro\backend\test\` |
| `backend\package.json` | timpa `D:\LabTrack_Pro\backend\package.json` (hanya menambah perintah `test`) |

Hasil akhirnya kira-kira seperti ini:

```
D:\Flutter\labtrack_pro
├── lib\                      (kode aplikasi, tidak diubah)
├── test\
│   ├── logic_test.dart       (sudah ada sebelumnya)
│   ├── helpers\fakes.dart    (bukan test, "pemeran pengganti" repository)
│   ├── unit\                 (LEVEL 1)
│   │   ├── shift_helper_test.dart
│   │   ├── validators_test.dart
│   │   ├── lab_data_model_test.dart
│   │   ├── decimal_input_formatter_test.dart
│   │   ├── auth_viewmodel_test.dart
│   │   └── lab_input_viewmodel_test.dart
│   ├── widget\               (LEVEL 1, komponen tampilan)
│   │   ├── login_view_test.dart
│   │   └── decimal_field_test.dart
│   └── integration\          (LEVEL 2, tanpa server)
│       ├── auth_flow_integration_test.dart
│       └── lab_data_integration_test.dart
├── integration_test\
│   └── app_test.dart         (LEVEL 2, di emulator + server asli)
└── pubspec.yaml

D:\LabTrack_Pro\backend
├── src\                      (tidak diubah)
├── test\
│   ├── unit\                 (LEVEL 1)
│   │   ├── shift.test.js
│   │   └── validation.test.js
│   └── integration\          (LEVEL 2)
│       ├── helpers.js        (bukan test)
│       ├── api.test.js       (tanpa database)
│       └── api-db.test.js    (dengan MySQL XAMPP)
└── package.json
```

### 1.3 Unduh dependency

Buka VS Code → menu **Terminal → New Terminal**. Lalu ketik:

```powershell
cd D:\Flutter\labtrack_pro
flutter pub get
```

Tunggu sampai muncul `Got dependencies!`.

Untuk backend (jika `node_modules` belum ada):

```powershell
cd D:\LabTrack_Pro\backend
npm.cmd install
```

> Ingat: di komputer Anda PowerShell memblokir `npm`, jadi **selalu ketik `npm.cmd`**, bukan `npm`.

### 1.4 Ekstensi VS Code (opsional tapi sangat membantu)

Pastikan ekstensi **Flutter** dan **Dart** (dari Dart Code) sudah terpasang. Dengan ekstensi ini,
di atas setiap test akan muncul tulisan kecil **`Run | Debug`** yang bisa diklik, dan ada ikon
**tabung kimia (Testing)** di bilah kiri VS Code untuk menjalankan test dengan tombol ▶.

---

## 2. Dasar-dasar: apa itu file test?

### 2.1 File test hanyalah file Dart/JS biasa

- Flutter: file di folder `test/` yang **namanya berakhiran `_test.dart`**. Kalau tidak berakhiran `_test.dart`,
  file itu tidak dijalankan sebagai test (contoh: `helpers/fakes.dart` sengaja bukan test).
- Backend: file di folder `test/` yang **namanya berakhiran `.test.js`**.

### 2.2 Anatomi satu test (Flutter)

Contoh dari `test/unit/shift_helper_test.dart`:

```dart
import 'package:flutter_test/flutter_test.dart';            // (1) alat test
import 'package:labtrack_pro/core/utils/shift_helper.dart';  // (2) kode yang mau diuji

void main() {                                   // (3) semua test ada di dalam main()
  group('WorkShift.fromDateTime', () {          // (4) group = map / kelompok test
    test('07:59 masih malam, 08:00 sudah pagi', () {   // (5) satu test + nama yang jelas
      expect(                                   // (6) expect(HASIL_SEBENARNYA, HASIL_YANG_DIHARAPKAN)
        WorkShift.fromDateTime(DateTime(2026, 12, 5, 7, 59)),
        WorkShift.malam,
      );
    });
  });
}
```

Cara membacanya: *"Saya harapkan (`expect`) jam 07:59 menghasilkan shift malam."*
Jika hasilnya bukan malam, test **gagal (merah)**.

Pola yang dipakai di semua test ada 3 langkah, disebut **Arrange – Act – Assert**:

1. **Arrange** (siapkan): buat objek, isi data palsu.
2. **Act** (lakukan): panggil fungsi / tekan tombol.
3. **Assert** (periksa): `expect(...)`.

Beberapa `expect` yang sering dipakai:

| Tulisan | Artinya |
|---|---|
| `expect(a, 5)` | a harus sama dengan 5 |
| `expect(a, isNull)` / `isNotNull` | a harus null / tidak null |
| `expect(a, isTrue)` / `isFalse` | a harus true / false |
| `expect(list, hasLength(2))` | list harus berisi 2 item |
| `expect(teks, contains('5.00'))` | teks harus mengandung "5.00" |
| `expect(find.text('Masuk'), findsOneWidget)` | di layar ada tepat 1 tulisan "Masuk" |
| `expect(find.text('Input'), findsNothing)` | di layar tidak ada tulisan "Input" |

Di backend (JavaScript) idenya sama, hanya namanya berbeda: `assert.equal(a, b)` sama dengan `expect(a, b)`.

### 2.3 Apa itu "fake" / "mock"?

Unit test harus cepat dan tidak bergantung pada internet/database. Karena itu bagian yang menghubungi server
**diganti pemeran pengganti**:

- `FakeAuthRepository` (di `test/helpers/fakes.dart`): pura-pura jadi server login. Hanya
  `sarah@gmail.com / abcdef` yang dianggap benar.
- `FakeLabDataRepository`: pura-pura menyimpan data, sebenarnya cuma menaruh ke List.
- `MockClient` (bawaan package `http`): pura-pura jadi internet, membalas JSON yang kita tentukan.

Ini bisa dilakukan karena aplikasi memakai MVVM: ViewModel menerima Repository dari luar
(contoh: `AuthViewModel(repo)`), jadi saat test kita berikan repository palsu.

### 2.4 Cara membaca hasil test

Jalankan:

```powershell
cd D:\Flutter\labtrack_pro
flutter test test/unit/shift_helper_test.dart
```

**Jika LOLOS**, baris terakhir:

```
00:01 +8: All tests passed!
```

`+8` artinya 8 test lolos.

**Jika GAGAL**, contohnya:

```
00:01 +3 -1: WorkShift.fromDateTime 07:59 masih malam, 08:00 sudah pagi [E]
  Expected: WorkShift:<WorkShift.malam>
    Actual: WorkShift:<WorkShift.pagi>

  package:matcher                    expect
  test\unit\shift_helper_test.dart 29:7  main.<fn>.<fn>
00:01 +7 -1: Some tests failed.
```

Cara membacanya:

| Bagian | Arti |
|---|---|
| `+3 -1` | 3 lolos, 1 gagal |
| `07:59 masih malam, ...` | nama test yang gagal |
| `Expected:` | yang diharapkan |
| `Actual:` | yang benar-benar terjadi |
| `shift_helper_test.dart 29:7` | baris 29 di file test (bisa Ctrl+klik di VS Code) |

Backend (`node --test`) menampilkan `✔` untuk lolos dan `✖` untuk gagal, dengan ringkasan di akhir:

```
ℹ tests 14
ℹ pass 14
ℹ fail 0
```

### 2.5 Latihan: sengaja membuat test gagal (5 menit, sangat disarankan)

Supaya Anda yakin test benar-benar "menjaga" kode:

1. Buka `lib/core/utils/shift_helper.dart`.
2. Ubah `if (hour < 8) return WorkShift.malam;` menjadi `if (hour < 9) return WorkShift.malam;`
3. Jalankan `flutter test test/unit/shift_helper_test.dart` → akan ada test **merah**.
4. Kembalikan angka menjadi `8`, jalankan lagi → **hijau** semua.

Screenshot merah dan hijau ini bagus untuk laporan tugas, karena menunjukkan test mampu menemukan bug.

---

## 3. Level 1: Unit Testing

**Tujuan:** menguji potongan kode terkecil satu per satu, terpisah dari server, database, dan emulator.

### 3.1 Unit test Flutter

Jalankan semua unit test sekaligus:

```powershell
cd D:\Flutter\labtrack_pro
flutter test test/unit
```

Hasil yang diharapkan: `All tests passed!`

Atau satu file saja, misalnya: `flutter test test/unit/validators_test.dart`

Isi tiap file dan apa yang dicek:

| File | Kode yang diuji | Contoh kasus yang dicek |
|---|---|---|
| `shift_helper_test.dart` | `WorkShift` (`lib/core/utils/shift_helper.dart`) | jam 0–7 malam, 8–15 pagi, 16–23 sore; batas 07:59 vs 08:00 dan 15:59 vs 16:00; `fromApi('siang')` = null |
| `validators_test.dart` | `Validators` (`lib/core/utils/validators.dart`) | email kosong/salah format; pH 4.99 & 10.01 ditolak, 5.00 & 10.00 diterima; turbidity minimal 0.01; maksimal 2 desimal; koma `7,25` diterima; kolom kosong boleh |
| `lab_data_model_test.dart` | `LabDataModel`, `UserModel`, `UserRole`, `ReportPoint` | jam HP → tanggal/jam/shift; angka dikirim sebagai `"7.20"`; JSON server dibaca benar; role tidak dikenal dianggap viewer; hak akses admin/user/viewer |
| `decimal_input_formatter_test.dart` | `DecimalInputFormatter` | koma jadi titik, digit desimal ke-3 ditolak, huruf ditolak |
| `auth_viewmodel_test.dart` | `AuthViewModel` (pakai `FakeAuthRepository`) | login benar/salah, pemulihan sesi, logout karena token kedaluwarsa, `notifyListeners` terpanggil 2x |
| `lab_input_viewmodel_test.dart` | `LabInputViewModel` (pakai `FakeLabDataRepository` dan jam palsu) | form kosong ditolak; data tersimpan dengan shift otomatis; nilai dibulatkan 2 desimal; error server per kolom; mode edit admin tidak mengubah shift |

> **Trik jam palsu:** `LabInputViewModel` punya parameter `clock`. Di test kita beri
> `clock: () => DateTime(2026, 12, 5, 6, 30)`, sehingga shift malam bisa diuji kapan pun test dijalankan.

### 3.2 Widget test Flutter (komponen tampilan)

Widget test "menggambar" halaman di memori komputer (tanpa emulator), lalu mengetik dan menekan tombol
seperti user.

```powershell
flutter test test/widget
```

| File | Yang diuji | Kasus |
|---|---|---|
| `login_view_test.dart` | `LoginView` | tampil judul, 2 kolom, tombol Masuk; tekan Masuk saat kosong → "Email wajib diisi" & "Password wajib diisi"; email salah format; password salah → pesan server tampil; login benar → status authenticated; ikon mata menampilkan password |
| `decimal_field_test.dart` | `DecimalField` | label pH & helper "5.00 - 10.00"; satuan m³; ketik 11 → error merah; ketik `7,25` → jadi `7.25`; error dari server tampil |

Perintah penting di widget test:

| Perintah | Arti |
|---|---|
| `tester.pumpWidget(...)` | tampilkan widget ke layar test |
| `tester.enterText(finder, 'teks')` | ketik teks ke kolom |
| `tester.tap(finder)` | tekan tombol |
| `tester.pump()` | gambar ulang layar 1 kali (setelah tap/ketik) |
| `tester.pumpAndSettle()` | gambar ulang terus sampai semua proses & animasi selesai |
| `find.text('Masuk')` | cari widget bertuliskan "Masuk" |
| `find.widgetWithText(TextFormField, 'Email')` | cari kolom isian yang labelnya "Email" |

### 3.3 Unit test backend (Node.js)

```powershell
cd D:\LabTrack_Pro\backend
npm.cmd run test:unit
```

Hasil yang diharapkan: `pass 14`, `fail 0`.

| File | Yang diuji | Kasus |
|---|---|---|
| `shift.test.js` | `src/utils/shift.js` | jam → shift; teks `"16:00:00"` → sore |
| `validation.test.js` | `src/utils/validation.js` | tanggal 30 Februari ditolak; pH di luar range ditolak; 3 desimal ditolak; parameter tidak dikenal (`suhu`) ditolak; **shift palsu dari HP ditolak**; jam `25:00` ditolak |

> Kenapa backend juga diuji? Karena server **tidak boleh percaya** pada HP. Walaupun Flutter sudah
> memvalidasi, orang bisa mengirim request langsung ke API. Test ini membuktikan server tetap menolaknya.

---

## 4. Level 2: Integration Testing

**Tujuan:** memastikan bagian-bagian yang sudah lolos unit test **bisa bekerja sama**. Ada 4 tahap,
dari yang paling ringan (tanpa apa-apa) sampai yang paling lengkap (emulator + server + database).

| Tahap | Yang digabung | Butuh |
|---|---|---|
| 4.1 | Flutter: ViewModel + Repository + ApiClient + TokenStorage + Model | tidak butuh apa-apa |
| 4.2 | Backend: Express + routes + middleware login/role + validasi + error handler | tidak butuh MySQL |
| 4.3 | Backend: API + MySQL sungguhan | XAMPP MySQL **Start** |
| 4.4 | Aplikasi Flutter utuh di emulator + backend + MySQL | XAMPP, backend jalan, emulator nyala |

### 4.1 Integrasi Flutter (tanpa server)

```powershell
cd D:\Flutter\labtrack_pro
flutter test test/integration
```

Di sini **semua kode asli dipakai** (tidak ada fake repository). Yang dipalsukan hanya "internet"-nya
dengan `MockClient`, sehingga kita bisa mengatur server membalas apa.

`auth_flow_integration_test.dart`:

- login sukses → token tersimpan di SharedPreferences dan email dirapikan jadi huruf kecil sebelum dikirim
- aplikasi ditutup lalu dibuka lagi → sesi dipulihkan otomatis lewat `/auth/me` dengan header `Bearer`
- login gagal → pesan "Email atau password salah" sampai ke ViewModel dan tidak ada token disimpan
- logout → token terhapus dari HP
- server mati → pesan "Tidak dapat terhubung ke server"

`lab_data_integration_test.dart`:

- simpan data → request `POST /api/lab-data` berisi tanggal, jam, shift, dan angka `"7.20"`
- server membalas 400 → error per kolom tampil di ViewModel
- viewer mencoba input (403) → pesan "Anda tidak memiliki akses untuk aksi ini"
- token kedaluwarsa (401) → `onUnauthorized` dipanggil (aplikasi otomatis kembali ke login)
- laporan per shift → query `group_by=shift&shift=pagi&params=raw_ph,final_ph` dan hasil dibaca benar

### 4.2 Integrasi backend tanpa database

```powershell
cd D:\LabTrack_Pro\backend
npm.cmd test
```

> `npm.cmd test` menjalankan **semua** test backend (unit + integration). Jika MySQL mati,
> 3 test database otomatis **di-skip**, bukan gagal. Jadi hasil normalnya: `pass 28`, `skipped 3`.

File `test/integration/api.test.js` menyalakan server Express di port acak lalu mengirim request sungguhan:

| Request | Hasil yang diharapkan |
|---|---|
| `GET /health` | 200 |
| `GET /api/tidak-ada` | 404 |
| `GET /api/lab-data` tanpa token | 401 "Silakan login terlebih dahulu" |
| token rusak | 401 |
| viewer `POST /api/lab-data` | **403** |
| user `PUT` / `DELETE /api/lab-data/1` | **403** (hanya admin boleh) |
| user input pH 11 | 400 + `errors.raw_ph` |
| jam 06:30 tapi shift dikirim "pagi" | 400 "Shift tidak sesuai jam" |
| semua kolom kosong | 400 "Isi minimal satu parameter" |
| laporan `group_by=minggu` / `from > to` | 400 |
| laporan `params=raw_ph,1;DROP TABLE users` | 400 (aman dari SQL injection) |
| body JSON rusak | 400 |

### 4.3 Integrasi backend + MySQL (XAMPP)

1. Buka **XAMPP Control Panel** → klik **Start** pada **MySQL** (jadi hijau).
2. Pastikan database sudah di-import dan akun sudah dibuat (lihat `PANDUAN_XAMPP_WINDOWS.md`).
3. Jalankan:

```powershell
cd D:\LabTrack_Pro\backend
npm.cmd run test:integration
```

Hasil yang diharapkan: `pass 16`, `skipped 0`.

File `api-db.test.js` melakukan:

1. Login sebagai admin (`sarah@gmail.com`), user (`orang1@gmail.com`), viewer (`view1@gmail.com`) → masing-masing dapat token & role benar.
2. Password salah → 401.
3. **Alur lengkap:** user menyimpan data tanggal `2099-01-01` jam `23:30` → server menghitung shift **sore** →
   viewer bisa melihat data itu di list → muncul di laporan **per jam, per shift, per hari, per bulan** →
   user tidak boleh menghapus (403) → admin menghapus (bersih-bersih).

> Tanggal 2099 sengaja dipakai supaya tidak tercampur dengan data asli Anda, dan datanya dihapus lagi di akhir.
> Jika muncul `[SKIP] Database tidak siap (ECONNREFUSED)`, artinya MySQL di XAMPP belum Start.

### 4.4 Integration test di emulator (aplikasi utuh)

Ini yang paling mirip pemakaian nyata: test akan **membuka aplikasi di emulator dan mengetik sendiri**.

Siapkan 3 hal:

1. XAMPP → MySQL **Start**.
2. Terminal 1, nyalakan backend dan biarkan terbuka:
   ```powershell
   cd D:\LabTrack_Pro\backend
   npm.cmd run dev
   ```
   Tunggu tulisan server berjalan di port 3000.
3. Nyalakan emulator Android (VS Code: `Ctrl+Shift+P` → **Flutter: Launch Emulator**).

Lalu di **Terminal 2** (klik ikon `+` di panel terminal):

```powershell
cd D:\Flutter\labtrack_pro
flutter devices
flutter test integration_test/app_test.dart
```

`flutter devices` hanya untuk memastikan emulator terdeteksi (contoh: `emulator-5554`). Jika ada lebih
dari satu perangkat, tambahkan `-d emulator-5554` di akhir perintah test.

Proses pertama kali bisa 2–5 menit karena aplikasi di-build. Anda akan melihat aplikasi bergerak sendiri
di emulator. Isi test (`integration_test/app_test.dart`):

| Test | Yang terjadi |
|---|---|
| password salah | ketik `sarah@gmail.com` + password salah → tetap di halaman login + pesan error |
| role USER | login `orang1@gmail.com` → menu Input ada, menu Data tidak ada → isi pH 7.25 → Simpan Data → muncul "Data tersimpan" → Keluar |
| role VIEWER | login `view1@gmail.com` → hanya Laporan, tidak ada Input → Keluar |

> ⚠️ Test role USER **menambah 1 data sungguhan** dengan catatan "integration test otomatis".
> Hapus lewat akun admin (menu Data) jika tidak ingin data itu masuk laporan.

> Catatan jujur: tahap 4.1–4.3 sudah saya jalankan dan lolos. Tahap 4.4 butuh emulator Android,
> jadi belum bisa saya jalankan sendiri. Kodenya sudah dicek tanpa error oleh `flutter analyze`.
> Jika ada yang gagal di komputer Anda, kirimkan isi terminalnya.

---

## 5. Level 3: System Testing (manual)

**Tujuan:** menguji aplikasi **utuh** dari sudut pandang pengguna, dibandingkan dengan **kebutuhan**
(requirement). Dilakukan dengan tangan, mengikuti checklist, dan mencatat hasilnya.

### 5.1 Persiapan

1. XAMPP: MySQL Start.
2. Backend: `npm.cmd run dev` (biarkan jalan).
3. Aplikasi: `flutter run` di emulator (atau `flutter run -d chrome` untuk versi web).
4. (Disarankan) isi data contoh log WTP 5 Desember 2026, 12 baris tiap 2 jam:
   ```powershell
   cd D:\LabTrack_Pro\backend
   npm.cmd run seed:sample
   ```
5. Cetak/salin tabel di bawah ke Word/Excel, lalu isi kolom **Hasil Aktual** dan **Status (Lulus/Gagal)**.

### 5.2 Mengatur jam emulator (untuk menguji shift)

Shift diambil dari **jam HP**. Untuk menguji shift malam/pagi/sore tanpa menunggu berjam-jam:

1. Di emulator buka **Settings → System → Date & time**.
2. Matikan **Set time automatically**.
3. Pilih **Time**, atur misalnya ke 06:30, lalu kembali ke aplikasi.
4. Setelah selesai menguji, nyalakan lagi **Set time automatically**.

> Backend memakai jam dari HP, jadi Anda tidak perlu mengubah jam komputer.

### 5.3 Akun untuk pengujian

| Role | Email | Password | Boleh |
|---|---|---|---|
| admin | sarah@gmail.com | abcdef | Laporan, Input, Data (edit/hapus) |
| user | orang1@gmail.com | 111111 | Input, Laporan |
| viewer | view1@gmail.com | 111111 | Laporan saja |

### 5.4 Checklist System Test

**A. Login & hak akses (role)**

| ID | Langkah | Hasil yang diharapkan | Hasil aktual | Status |
|---|---|---|---|---|
| ST-01 | Buka aplikasi pertama kali | Halaman login tampil (logo, "LabTrack_Pro", kolom Email & Password, tombol Masuk) | | |
| ST-02 | Tekan **Masuk** dengan kolom kosong | Muncul "Email wajib diisi" dan "Password wajib diisi" | | |
| ST-03 | Email `sarah` (tanpa @) | Muncul "Format email tidak valid" | | |
| ST-04 | `sarah@gmail.com` + password salah | Muncul "Email atau password salah", tetap di halaman login | | |
| ST-05 | Login **admin** `sarah@gmail.com / abcdef` | Masuk; menu: **Laporan, Input, Data** | | |
| ST-06 | Login **user** `orang1@gmail.com / 111111` | Masuk; menu: **Input, Laporan** (tanpa Data) | | |
| ST-07 | Login **viewer** `view1@gmail.com / 111111` | Masuk; menu hanya **Laporan** | | |
| ST-08 | Login, tutup aplikasi, buka lagi | Langsung masuk tanpa login ulang (sesi tersimpan) | | |
| ST-09 | Tekan ikon **Keluar** → konfirmasi **Keluar** | Kembali ke halaman login | | |
| ST-10 | Ketik email dengan huruf besar `SARAH@GMAIL.COM` | Tetap bisa login | | |

**B. Input data (role user / admin)**

| ID | Langkah | Hasil yang diharapkan | Hasil aktual | Status |
|---|---|---|---|---|
| ST-11 | Buka menu Input pada jam 06:30 (atur jam emulator) | Header menampilkan **Shift Malam (00:00 - 08:00)** dan tanggal hari ini | | |
| ST-12 | Ubah jam emulator ke 10:30 | Header berubah menjadi **Shift Pagi** (maks. 10 detik) | | |
| ST-13 | Ubah jam emulator ke 18:30 | Header **Shift Sore** | | |
| ST-14 | Tekan **Simpan Data** tanpa mengisi apa pun | Ditolak: "Isi minimal satu parameter" | | |
| ST-15 | Isi Raw Water pH `7,25` (pakai koma) | Otomatis menjadi `7.25` | | |
| ST-16 | Coba ketik `7.256` | Digit ke-3 tidak bisa diketik | | |
| ST-17 | Isi Raw Water pH `11` | Error merah "Di luar range 5.00 - 10.00" | | |
| ST-18 | Isi Final Water Turbidity `0` | Error merah (minimal 0.01) | | |
| ST-19 | Isi pH `11` lalu tekan Simpan | Snackbar "Periksa kembali nilai yang berwarna merah", data tidak tersimpan | | |
| ST-20 | Isi hanya Final pH `7.10` dan Final Free Chlorine `1.20`, Simpan | Snackbar hijau "Data tersimpan · Shift ... · jam", form kosong lagi | | |
| ST-21 | Isi Volume Raw Water `1520.5` lalu pindah kolom | Menjadi `1520.50`, helper "≥ 0.00" | | |
| ST-22 | **Input tiap ±2 jam:** ulangi ST-20 pada jam 00:30, 02:30, 04:30, …, 22:30 (atur jam emulator tiap kali, boleh isi parameter berbeda-beda) | 12 data tersimpan, masing-masing dengan shift yang sesuai jam | | |
| ST-23 | Matikan backend (Ctrl+C di terminal backend) lalu Simpan | Pesan "Tidak dapat terhubung ke server", isian tidak hilang | | |
| ST-24 | Login viewer | Menu Input tidak ada sama sekali | | |

**C. Kelola data (role admin)**

| ID | Langkah | Hasil yang diharapkan | Hasil aktual | Status |
|---|---|---|---|---|
| ST-25 | Admin buka menu **Data** | Daftar data tampil, terbaru di atas, ada nama penginput | | |
| ST-26 | Admin edit satu data, ubah pH, simpan | Nilai berubah; **jam & shift tetap** seperti data asli | | |
| ST-27 | Admin hapus satu data | Data hilang dari daftar dan dari laporan | | |
| ST-28 | Login user | Menu Data tidak ada (tidak bisa edit/hapus) | | |

**D. Laporan (semua role).** Gunakan data contoh `npm.cmd run seed:sample` (tanggal **5 Desember 2026**).
Angka yang diharapkan di bawah ini sudah saya hitung dan cocokkan dengan output API.

| ID | Langkah | Hasil yang diharapkan | Hasil aktual | Status |
|---|---|---|---|---|
| ST-29 | Laporan, periode 5 Des 2026, kelompok **per Jam**, parameter Final pH | 12 titik (00:00, 02:00, … 22:00); titik 00:00 = **7.98**, 02:00 = **7.42** | | |
| ST-30 | Kelompok **per Shift**, Final pH | Malam **7.47**, Pagi **6.87**, Sore **7.24** (rata-rata 4 sampel per shift) | | |
| ST-31 | Kelompok **per Shift**, Final Free Chlorine | Malam **1.32**, Pagi **0.97**, Sore **1.11** (kolom kosong tidak ikut dirata-rata) | | |
| ST-32 | Kelompok **per Hari**, Final pH dan Final Free Chlorine | 1 titik: pH **7.19**, Free Cl **1.13** | | |
| ST-33 | Kelompok **per Bulan** | 1 titik "2026-12" (jika hanya ada data contoh) | | |
| ST-34 | Filter shift = **Pagi** saja | Hanya data jam 08:00–15:59 yang dihitung | | |
| ST-35 | Pilih beberapa parameter sekaligus | Garis grafik tampil dengan warna berbeda + legenda | | |
| ST-36 | Pilih periode tanpa data | Tampil pesan kosong, aplikasi tidak error | | |
| ST-37 | Login viewer → Laporan | Laporan bisa dilihat sama seperti admin | | |

**E. Lain-lain (non-fungsional)**

| ID | Langkah | Hasil yang diharapkan | Hasil aktual | Status |
|---|---|---|---|---|
| ST-38 | Jalankan versi web `flutter run -d chrome`, login | Berjalan sama seperti di Android | | |
| ST-39 | Putar emulator ke mode landscape | Tampilan menyesuaikan, tidak ada garis kuning-hitam (overflow) | | |
| ST-40 | Simulasi token kedaluwarsa: ganti isi `JWT_SECRET` di `.env`, restart backend, lalu buka menu Laporan/Input di aplikasi | Otomatis kembali ke login dengan pesan "Sesi berakhir, silakan login kembali" | | |

> Jika suatu langkah hasilnya berbeda dari yang diharapkan, tulis **Gagal**, catat apa yang terjadi,
> dan ambil screenshot. Itu justru temuan yang bagus untuk laporan.

---

## 6. Error yang sering muncul & solusinya

| Pesan error | Penyebab | Solusi |
|---|---|---|
| `'flutter' is not recognized` | Flutter belum ada di PATH | Tutup & buka ulang VS Code. Cek `flutter --version`. |
| `npm.ps1 cannot be loaded because running scripts is disabled` | PowerShell memblokir `npm` | Ketik **`npm.cmd`**, bukan `npm` |
| `Target of URI doesn't exist: 'package:labtrack_pro/...'` | Nama proyek di `pubspec.yaml` bukan `labtrack_pro`, atau belum `flutter pub get` | Pastikan baris pertama `name: labtrack_pro`, lalu `flutter pub get` |
| `Target of URI doesn't exist: 'package:integration_test/...'` | `integration_test` belum ditambah ke `pubspec.yaml` | Lihat bagian 1.2, lalu `flutter pub get` |
| `Error on line X ... pubspec.yaml` | Spasi/Tab salah di YAML | Pakai spasi, sejajarkan dengan `flutter_test:` |
| `Test directory "test/unit" not found` | Terminal tidak berada di folder proyek | `cd D:\Flutter\labtrack_pro` dulu |
| `No tests ran` / file test tidak terbaca | Nama file tidak berakhiran `_test.dart` | Ganti nama file |
| `Expected: exactly one matching candidate, Actual: _TextWidgetFinder:<Found 0 widgets>` | Tulisan di layar berbeda dari yang dicari test (misal tombol diganti nama) | Samakan teks di test dengan teks di aplikasi |
| `A Timer is still pending even after the widget tree was disposed` | Ada timer yang belum dimatikan | Pastikan `vm.dispose()` dipanggil (sudah ada di `tearDown`) |
| `No connected devices` / `No supported devices connected` (integration_test) | Emulator belum nyala | Nyalakan emulator, cek `flutter devices` |
| integration_test: `Halaman login harus tampil` gagal | Masih ada sesi login dari sebelumnya, atau backend mati | Pastikan backend jalan; test sudah menghapus sesi otomatis |
| integration_test: "Tidak dapat terhubung ke server" | Backend tidak jalan / bukan port 3000 | Jalankan `npm.cmd run dev` di terminal lain |
| Backend: `[config] DB_NAME belum di-set` | File `.env` belum ada | Salin `.env.example` menjadi `.env` (test otomatis tetap jalan tanpa `.env`) |
| Backend: `[SKIP] Database tidak siap (ECONNREFUSED)` | MySQL XAMPP mati | Start MySQL di XAMPP |
| Backend: `ER_BAD_DB_ERROR` | Database `labtrack_pro` belum dibuat | Import `database/schema.sql` di phpMyAdmin |
| Backend: login test gagal status 401 | Akun seed belum dibuat | `npm.cmd run seed` |
| Backend: status 429 | Terlalu sering login (lebih dari 20x / 15 menit) | Tunggu 15 menit atau restart backend |

---

## 7. Contekan perintah

**Flutter** (di `D:\Flutter\labtrack_pro`):

```powershell
flutter pub get                                   # sekali, setelah ubah pubspec.yaml
flutter test                                      # SEMUA test di folder test/ (unit + widget + integrasi tanpa server)
flutter test test/unit                            # Level 1: unit
flutter test test/widget                          # Level 1: widget/komponen
flutter test test/integration                     # Level 2: integrasi tanpa server
flutter test test/unit/validators_test.dart       # satu file saja
flutter test --name "pH"                          # hanya test yang namanya mengandung "pH"
flutter test integration_test/app_test.dart       # Level 2: di emulator + backend (lihat 4.4)
flutter test --coverage                           # + laporan coverage di coverage/lcov.info
```

**Backend** (di `D:\LabTrack_Pro\backend`):

```powershell
npm.cmd test                       # semua test backend
npm.cmd run test:unit              # Level 1: unit
npm.cmd run test:integration       # Level 2: API (+ MySQL jika XAMPP menyala)
```

Hasil di komputer saya saat panduan ini dibuat:

| Perintah | Hasil |
|---|---|
| `flutter test` | **71 test lolos** (`All tests passed!`) |
| `npm.cmd test` dengan MySQL menyala | **31 lolos**, 0 gagal |
| `npm.cmd test` dengan MySQL mati | 28 lolos, 3 di-skip |

---

## 8. Tips untuk laporan tugas

1. **Tabel pemetaan V-Model** (bagian 0) bisa langsung dipakai di bab metodologi.
2. Untuk setiap level, tampilkan:
   - potongan kode 1 test (misalnya test batas shift 07:59 / 08:00),
   - screenshot terminal hasil `All tests passed!`,
   - (bagus) screenshot test merah dari latihan 2.5, lalu hijau setelah diperbaiki.
3. Untuk System Testing, lampirkan tabel checklist bagian 5.4 yang sudah diisi + screenshot aplikasi
   (login tiap role, form input dengan error merah, laporan per jam/shift/hari/bulan).
4. Jelaskan perbedaan: **unit** = satu bagian dengan pemeran pengganti; **integrasi** = beberapa bagian asli
   digabung; **sistem** = aplikasi utuh dicek terhadap kebutuhan user.
5. Teknik yang dipakai di test bisa disebut di laporan: **boundary value analysis** (07:59/08:00, pH 4.99/5.00/10.00/10.01),
   **equivalence partitioning** (angka valid / di luar range / bukan angka / kosong), dan **role-based access testing** (admin/user/viewer).
