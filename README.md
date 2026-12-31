### Akun aplikasi android & websites

| Role   | Email              | Password |
|--------|--------------------|----------|
| Admin  | sarah499@gmail.com  | Sarah499!   |
| User   | talip472@gmail.com  | Talip472!   |
| Viewer | user70008@gmail.com | User70008   |
| Viewer | user70008@gmail.com | User70009!   |

link websites
https://wtp-bintan.web.id/

# LabTrack_Pro

Aplikasi pencatatan & laporan **Water Quality Analysis (WTP)** untuk Mobile (Android/iOS) dan Web.

| Bagian    | Teknologi                                   | Folder       |
|-----------|---------------------------------------------|--------------|
| Database  | PostgreSQL 14+                              | `database/`  |
| Backend   | Node.js 20+ · Express 5 · JWT · bcrypt      | `backend/`   |
| Frontend  | Flutter 3.32+ · MVVM (provider) · fl_chart  | `frontend/`  |

---

## 1. Database

```bash
createdb labtrack_pro
psql -d labtrack_pro -f database/schema.sql
```

Tabel:
- **users**: `email`, `password_hash` (bcrypt), `full_name`, `role` (`admin` / `user` / `viewer`), `is_active`.
- **lab_data**: satu baris = satu waktu sampling. Berisi `local_date`, `local_time`, `tz_offset_minutes`,
  `shift` (dari jam HP), `recorded_at` (UTC), dan 27 kolom parameter `NUMERIC(10,2)`.
  Semua parameter boleh kosong (seperti log kertas, tidak semua kolom diisi tiap jam).
  Range divalidasi 3 lapis: Flutter, API, dan `CHECK` constraint di database.
  Constraint `lab_data_shift_matches_time` memastikan shift selalu cocok dengan jam.

## 2. Backend

```bash
cd backend
cp .env.example .env          # isi DATABASE_URL & JWT_SECRET (openssl rand -hex 32)
npm install
npm run migrate               # = menjalankan database/schema.sql
npm run seed                  # membuat 7 akun (password di-hash bcrypt)
npm run seed:sample           # (opsional) data contoh dari log WTP 1, 5 Des 2026
npm start                     # http://localhost:3000
```

### Endpoint

| Method | Path                 | Role                | Keterangan |
|--------|----------------------|---------------------|------------|
| POST   | `/api/auth/login`    | publik              | `{email, password}` → `{token, user}` (rate limit 20x/15 menit) |
| GET    | `/api/auth/me`       | semua               | cek token |
| GET    | `/api/parameters`    | semua               | daftar parameter + range |
| POST   | `/api/lab-data`      | admin, user         | input data |
| GET    | `/api/lab-data`      | semua               | `?from=&to=&shift=&page=&limit=` |
| GET    | `/api/lab-data/:id`  | semua               | detail |
| PUT    | `/api/lab-data/:id`  | **admin**           | edit nilai parameter / catatan |
| DELETE | `/api/lab-data/:id`  | **admin**           | hapus |
| GET    | `/api/reports`       | semua               | `?group_by=hour\|shift\|day\|month&from=&to=&shift=&params=raw_ph,final_ph` → rata-rata per bucket |

Contoh body `POST /api/lab-data`:

```json
{
  "local_date": "2026-12-05",
  "local_time": "06:30",
  "tz_offset_minutes": 420,
  "shift": "malam",
  "values": { "raw_ph": "6.07", "raw_turbidity": "1.85", "final_ph": "7.98" },
  "notes": "opsional"
}
```

Server menghitung ulang shift dari `local_time` dan menolak jika berbeda, menolak nilai di luar range
atau lebih dari 2 desimal, dan menolak key parameter yang tidak dikenal.

### Akun awal

| Role   | Email              | Password |
|--------|--------------------|----------|
| Admin  | sarah@gmail.com    | abcdef   |
| User   | orang1..4@gmail.com| 111111 / 222222 / 333333 / 444444 |
| Viewer | view1@gmail.com    | 111111   |
| Viewer | view2@gmail.com    | 222222   |

> ⚠️ Password demo ini sangat lemah. Sebelum dipakai sungguhan, ganti password di `scripts/seed.js`
> (lalu `npm run seed` lagi) atau buat fitur ganti password.

Hak akses dicek di **server** (middleware `authorize`), bukan hanya disembunyikan di UI:
- **Admin**: lihat laporan, input, edit, hapus
- **User**: input & lihat laporan
- **Viewer**: hanya lihat laporan

## 3. Frontend (Flutter)

```bash
cd frontend
flutter pub get
# Android emulator (default API http://10.0.2.2:3000/api)
flutter run
# Web
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:3000/api
# Build web untuk hosting
flutter build web --dart-define=API_BASE_URL=https://api-anda.com/api
```

Folder `android/`, `ios/`, `web/` sudah dibuat (`flutter create`). Untuk Android release yang memanggil
API **http** (bukan https), tambahkan `android:usesCleartextTraffic="true"` di `AndroidManifest.xml`,
atau lebih baik pakai https.

### Struktur MVVM

```
lib/
├── main.dart                     # entry point
├── app.dart                      # Provider (DI), MaterialApp, AuthGate
├── core/
│   ├── config/app_config.dart    # URL API (--dart-define)
│   ├── constants/parameters.dart # 27 parameter + range validasi
│   ├── network/                  # ApiClient (http + JWT), ApiException
│   ├── theme/app_theme.dart
│   └── utils/                    # shift_helper, validators, decimal formatter, format tanggal
├── data/                         # ── MODEL ──
│   ├── models/                   # UserModel, LabDataModel, ReportModel
│   ├── local/token_storage.dart  # simpan token (SharedPreferences / localStorage)
│   └── repositories/             # AuthRepository, LabDataRepository, ReportRepository
├── viewmodels/                   # ── VIEWMODEL ── (ChangeNotifier)
│   ├── auth_viewmodel.dart
│   ├── lab_input_viewmodel.dart
│   ├── report_viewmodel.dart
│   └── data_list_viewmodel.dart
└── views/                        # ── VIEW ──
    ├── login/login_view.dart
    ├── home/home_view.dart       # menu sesuai role
    ├── input/lab_input_view.dart # form input + mode edit admin
    ├── report/
    │   ├── report_view.dart      # dashboard laporan
    │   └── widgets/              # filter, checkbox parameter, combined line chart
    ├── data_list/data_list_view.dart  # daftar data (admin: edit/hapus)
    └── widgets/decimal_field.dart
```

### Fitur utama
- **Shift otomatis**: tanggal & jam diambil dari jam HP saat tombol Simpan ditekan
  (Malam 00:00–08:00, Pagi 08:00–16:00, Sore 16:00–24:00). Header form menampilkan shift aktif dan
  diperbarui tiap 10 detik.
- **Validasi**: input hanya angka dengan maks. 2 desimal (koma otomatis jadi titik), error merah langsung
  jika di luar range, nilai dirapikan jadi 2 desimal (7.2 → 7.20).
- **Laporan**: pilih Jam / Shift / Hari / Bulan, rentang tanggal, filter shift; centang parameter
  untuk grafik gabungan (mis. pH Raw vs pH Final), tooltip interaktif, tabel ringkasan rata-rata.

### Catatan
- Di Flutter ≥ 3.47 `package:flutter/material.dart` ditandai *deprecated* (diganti `package:material_ui`).
  Kode ini sengaja tetap memakai `flutter/material.dart` agar jalan di Flutter versi lama maupun baru;
  `flutter analyze` hanya memberi info, bukan error.
- Grafik menampilkan rata-rata per bucket. Parameter berbeda skala (mis. Color 0–100 vs pH) tetap bisa
  digabung, tapi garis kecil akan terlihat datar; bandingkan parameter dengan skala mirip.

## Deploy ke cloud (ringkas)
1. Database: PostgreSQL terkelola (Supabase / Neon / Railway / RDS). Set `DATABASE_SSL=true`.
2. Backend: Railway / Render / VPS. Set env `DATABASE_URL`, `JWT_SECRET`, `CORS_ORIGIN=https://domain-web-anda`.
3. Web: `flutter build web` lalu upload `build/web` ke Firebase Hosting / Netlify / Vercel.
4. Mobile: `flutter build apk --dart-define=API_BASE_URL=https://api-anda.com/api`.
