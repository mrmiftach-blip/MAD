-- =====================================================================
-- Website WTP - database lengkap untuk hosting (cPanel)
-- 1. Buat database dan user lewat menu "MySQL Databases" di cPanel.
-- 2. Buka phpMyAdmin, KLIK nama database itu di panel kiri.
-- 3. Tab Import, pilih file ini, klik Import.
-- Isi: tabel LabTrack_Pro, 31 akun, dan tabel portal. Aman diulang.
-- =====================================================================


-- ---------------------------------------------------------------------
-- USERS
-- ---------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS users (
  id             INT UNSIGNED NOT NULL AUTO_INCREMENT,
  email          VARCHAR(150) NOT NULL,
  password_hash  VARCHAR(100) NOT NULL,          -- hash bcrypt, BUKAN password asli
  full_name      VARCHAR(100) NOT NULL,
  role           ENUM('admin','user','viewer','superuser') NOT NULL DEFAULT 'user',
  is_active      TINYINT(1)   NOT NULL DEFAULT 1,
  created_at     DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at     DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY users_email_uq (email)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ---------------------------------------------------------------------
-- LAB DATA (satu baris = satu waktu sampling, mis. 06:30)
-- Semua parameter DECIMAL(10,2) = 2 desimal dan boleh NULL
-- (di log kertas tidak semua kolom diisi setiap jam).
-- ---------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS lab_data (
  id                 BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,

  -- Waktu dari HP user
  recorded_at        DATETIME NOT NULL,                 -- waktu absolut (UTC)
  local_date         DATE     NOT NULL,                 -- tanggal lokal HP
  local_time         TIME     NOT NULL,                 -- jam lokal HP
  tz_offset_minutes  SMALLINT NOT NULL DEFAULT 420,     -- WIB = +07:00 = 420
  shift              ENUM('malam','pagi','sore') NOT NULL,

  -- Raw Water
  raw_m3             DECIMAL(10,2) NULL CHECK (raw_m3 >= 0),
  raw_ph             DECIMAL(10,2) NULL CHECK (raw_ph BETWEEN 5 AND 10),
  raw_turbidity      DECIMAL(10,2) NULL CHECK (raw_turbidity BETWEEN 0.01 AND 5),
  raw_color          DECIMAL(10,2) NULL CHECK (raw_color BETWEEN 0 AND 100),

  -- Transfer Water
  transfer_m3        DECIMAL(10,2) NULL CHECK (transfer_m3 >= 0),
  transfer_ph        DECIMAL(10,2) NULL CHECK (transfer_ph BETWEEN 5 AND 10),

  -- Supply Water
  supply_m3          DECIMAL(10,2) NULL CHECK (supply_m3 >= 0),
  supply_ph          DECIMAL(10,2) NULL CHECK (supply_ph BETWEEN 5 AND 10),
  supply_turbidity   DECIMAL(10,2) NULL CHECK (supply_turbidity BETWEEN 0.01 AND 5),

  -- Dosed Water (kg)
  dosed_alum_kg      DECIMAL(10,2) NULL CHECK (dosed_alum_kg >= 0),
  dosed_lime_kg      DECIMAL(10,2) NULL CHECK (dosed_lime_kg >= 0),
  dosed_chlorine_kg  DECIMAL(10,2) NULL CHECK (dosed_chlorine_kg >= 0),

  -- Filter Water
  filter_ph          DECIMAL(10,2) NULL CHECK (filter_ph BETWEEN 5 AND 10),
  filter_turbidity   DECIMAL(10,2) NULL CHECK (filter_turbidity BETWEEN 0.01 AND 5),
  filter_color       DECIMAL(10,2) NULL CHECK (filter_color BETWEEN 0 AND 100),
  filter_free_cl     DECIMAL(10,2) NULL CHECK (filter_free_cl BETWEEN 0 AND 3),
  filter_al          DECIMAL(10,2) NULL CHECK (filter_al BETWEEN 0 AND 3),

  -- Treated Water
  treated_ph         DECIMAL(10,2) NULL CHECK (treated_ph BETWEEN 5 AND 10),
  treated_turbidity  DECIMAL(10,2) NULL CHECK (treated_turbidity BETWEEN 0.01 AND 5),
  treated_color      DECIMAL(10,2) NULL CHECK (treated_color BETWEEN 0 AND 100),
  treated_free_cl    DECIMAL(10,2) NULL CHECK (treated_free_cl BETWEEN 0 AND 3),

  -- Final Water
  final_ph           DECIMAL(10,2) NULL CHECK (final_ph BETWEEN 5 AND 10),
  final_turbidity    DECIMAL(10,2) NULL CHECK (final_turbidity BETWEEN 0.01 AND 5),
  final_color        DECIMAL(10,2) NULL CHECK (final_color BETWEEN 0 AND 100),
  final_free_cl      DECIMAL(10,2) NULL CHECK (final_free_cl BETWEEN 0 AND 3),
  final_al           DECIMAL(10,2) NULL CHECK (final_al BETWEEN 0 AND 3),
  final_iron         DECIMAL(10,2) NULL CHECK (final_iron BETWEEN 0 AND 3),

  notes              TEXT NULL,
  created_by         INT UNSIGNED NOT NULL,
  updated_by         INT UNSIGNED NULL,
  created_at         DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at         DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

  PRIMARY KEY (id),
  KEY lab_data_local_idx (local_date, local_time),
  KEY lab_data_shift_idx (local_date, shift),
  KEY lab_data_recorded_idx (recorded_at),
  CONSTRAINT lab_data_created_by_fk FOREIGN KEY (created_by) REFERENCES users (id),
  CONSTRAINT lab_data_updated_by_fk FOREIGN KEY (updated_by) REFERENCES users (id),
  -- Shift harus konsisten dengan jam lokal
  CONSTRAINT lab_data_shift_matches_time CHECK (
    shift = CASE
              WHEN local_time < '08:00:00' THEN 'malam'
              WHEN local_time < '16:00:00' THEN 'pagi'
              ELSE 'sore'
            END
  )
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


-- ===== AKUN =====
-- Tambah role superuser untuk database yang dibuat dengan schema lama
ALTER TABLE users
  MODIFY role ENUM('admin','user','viewer','superuser') NOT NULL DEFAULT 'user';

INSERT INTO users (email, password_hash, full_name, role, is_active) VALUES
  ('alfiandi573@gmail.com', '$2b$12$rlPPr3Vq52ycAReT1pxDfOs71WAjTYVq7NpIdZ8WMnwb9kXpdPoqa', 'Muhammad Alfiandi Bima P', 'user', 1),
  ('resti455@gmail.com', '$2b$12$DJ8HBzBw3kE00VcVqTYXWOK4xSBLsiWspHttUe0mB1grVs8kHmXju', 'Resti Apriliani Putri', 'user', 1),
  ('firman460@gmail.com', '$2b$12$CA8pp7vgN4z.xSP29PVeNeomlcjXkev4LVw1AfIjn60LvzJ/uiXVO', 'Abdul Firman Kurniawan', 'user', 1),
  ('fernanda571@gmail.com', '$2b$12$OsI9QGesC8yCV9c2bCutLeDXsJnFFyCmGugWev/sgAKopMYST8JD2', 'Fernanda Rizky Pratama', 'user', 1),
  ('diki574@gmail.com', '$2b$12$M3bb6ObfWp7EG17Bw.9nkOvmSgzIp/P7vu//NoL2Xw9cjFS3M9qOi', 'Muhamad Diki Saputro', 'user', 1),
  ('hafidz452@gmail.com', '$2b$12$9U1Fq7VBw3/KA6Z0HeqD0OTCLMZ8LhVLMJqQ6ZUwL7UXTPEcxGzPu', 'Hafidz Eka Cahya', 'user', 1),
  ('heri482@gmail.com', '$2b$12$nNajLxOwhQ6rQDcnO2AYYujt.AuUNTz/x82MKH1.ShN6pGe4ASJq.', 'Heri Warsito', 'user', 1),
  ('subiantoro609@gmail.com', '$2b$12$V3g3K6QByfggns54Aj.OweeNs6hDhLW3whxDY71nNVCK7o3FajkR.', 'Subiantoro', 'user', 1),
  ('herlan572@gmail.com', '$2b$12$6XBIOmidBETqSawuuQdV3O/XXlE6A9jy0Qzdm4mSUNaupxr0veK.q', 'Herlan Yosepo Urat Sagala', 'user', 1),
  ('ajura380@gmail.com', '$2b$12$NmSIF.ezRWMTkN7zlVfJ1O1zyUAOdxK7xT1bD8VckjoACzW/53Sdq', 'Ajura Erokim', 'user', 1),
  ('irwandi508@gmail.com', '$2b$12$mrwrEwmCJu9NlNHcr42Am.ookdhB2s12fNCEUq7oowrnh4mZ/6i3W', 'Irwandi', 'user', 1),
  ('dodi479@gmail.com', '$2b$12$Jg/5MnxUkTgSxb12CvSnReQHA/eZ6hiRAsRwA2TdKzG/QpGok7ISW', 'Dodi Umbara', 'user', 1),
  ('degki492@gmail.com', '$2b$12$pmjoagOZFZKXX6K4.U.f2OIkIwDeK.whdwoo5VgdHsG3rxW0nimY6', 'Degki S. Yoseda', 'user', 1),
  ('bustami189@gmail.com', '$2b$12$h1fLtbbvQHsu.LUyelBJTOC4U0TPR3b7mg9BL5nYIEoQQRZV5dvou', 'Bustami', 'user', 1),
  ('talip472@gmail.com', '$2b$12$ucLToZWMPnbCZN4DcEeiNuSyfO9GgWqC/t9jXOPi4QFqy..jFzHMu', 'Talip Sembiring', 'user', 1),
  ('sari509@gmail.com', '$2b$12$a6zl73DnNGx8hx3tjDmjS.CtrUmm/tVT3HbH9OXfbldqooYvSSUd.', 'Sari Indrajaya', 'user', 1),
  ('hery828@gmail.com', '$2b$12$z/t0gzfD/Caui4oT0WMrr.YArfH5h6.ulQ2GE.OatbhlDepeCEw2y', 'Hery Kristanto', 'user', 1),
  ('hendra460@gmail.com', '$2b$12$6JPv70s6C9ErAL6Ws0GKf.zu.myJtFrAR686faL9kT/3.PRQ2suzK', 'Hendra Wahyudi', 'user', 1),
  ('andri478@gmail.com', '$2b$12$E1ZLdJzgB20lZhKL7/EZHuHQPD.wvgDzYh62x42fjYFKrQwRSv8..', 'Andri Wijaya', 'user', 1),
  ('sarah499@gmail.com', '$2b$12$nFjPJ94phzWzLaHmcCQ4n.VLlRM98kOeM.8xsx1.SAI.Mh7yNbKr6', 'Sarah Ayatillah', 'admin', 1),
  ('heryadi952@gmail.com', '$2b$12$.6FhiuBf/1bTOQg7KT8TcO7zWGZpR944di6rsUaVQz8I4ibHuiq5.', 'M. Heryadi', 'admin', 1),
  ('miftach819@gmail.com', '$2b$12$BotNjO.z8wdwCbA0hphLrOH8daULYNkw3nuig1W.3pRSmfZb6opjK', 'Miftach Hydayat', 'superuser', 1),
  ('user70001@gmail.com', '$2b$12$v3wvag6uljQJyRly2UkCWuc3PU0PMCZAA2rA2z9FeHYewo9aHk136', 'User1', 'user', 1),
  ('user70002@gmail.com', '$2b$12$N0pD7.6mKWFP6wvqvDLtKe8hmiWEO1s0RxpudLvZx.20RoaNcQ53y', 'User2', 'user', 1),
  ('user70003@gmail.com', '$2b$12$aJ/FtiQwusNyS9nWvCEHxu69W63jcAIVQzKFD5VVtxBScCiQDVN/O', 'User3', 'user', 1),
  ('user70004@gmail.com', '$2b$12$0QgbtLsx4JwCUgeiCmFrP.ztUerK22oDud0CGXsoMXUzQjljDWgXO', 'User4', 'user', 1),
  ('user70005@gmail.com', '$2b$12$BejDGU8iGRsYpb1kdYJteOaqnNEoua26SFb2hkF.MIA9V3r5SAYxC', 'User5', 'user', 1),
  ('user70006@gmail.com', '$2b$12$cvSQgbIESEoJRaEuoChpJesAfpxs6PfUnaGyuxVv3JTU12u8JM.S.', 'User6', 'user', 1),
  ('user70007@gmail.com', '$2b$12$QSoTjEqcWTDVB63vLUvgYOIH0ZcG8sPOaAclFZnEAtGxS1SL/nfFq', 'User7', 'user', 1),
  ('user70008@gmail.com', '$2b$12$CM8xzaJncX0rAHyc8vzc.uGGSd1A8LHrgrDdHNADl7/gCCd8Jj3vK', 'User8', 'viewer', 1),
  ('user70009@gmail.com', '$2b$12$umbweK4Ln5Enb3USyVkg5enFZnZWRo3/t04SRcMr.nEAWsNtWPh6G', 'User9', 'viewer', 1)
ON DUPLICATE KEY UPDATE email = users.email;

-- Akun demo lama dinonaktifkan (tidak dihapus, karena data lab lama
-- masih mencatat akun ini sebagai pembuatnya)
UPDATE users SET is_active = 0 WHERE email IN (
  'sarah@gmail.com',
  'orang1@gmail.com', 'orang2@gmail.com', 'orang3@gmail.com', 'orang4@gmail.com',
  'view1@gmail.com', 'view2@gmail.com'
);


-- =====================================================================
-- Website WTP tahap 1 - tabel portal (struktur, dokumen, kontak, unit kerja akun)
-- Jalankan SETELAH tabel users berisi akun. Aman diulang: data yang sudah ada
-- tidak ditimpa. Cocok untuk MySQL 5.7/8 dan MariaDB.
-- =====================================================================

-- Unit kerja setiap akun, dipakai untuk hak akses menu portal
-- (dicek dulu ke information_schema supaya cocok untuk MySQL dan MariaDB, dan boleh diulang)
SET @tambah_unit = IF(
  (SELECT COUNT(*) FROM information_schema.COLUMNS
   WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'users' AND COLUMN_NAME = 'unit') = 0,
  'ALTER TABLE users ADD COLUMN unit ENUM(''pimpinan'',''admin'',''head_production'',''qc_rnd'',''operator'',''maintenance'') NULL AFTER role',
  'DO 0');
PREPARE perintah FROM @tambah_unit;
EXECUTE perintah;
DEALLOCATE PREPARE perintah;

UPDATE users SET unit = 'pimpinan' WHERE unit IS NULL AND email IN
  ('miftach819@gmail.com','heryadi952@gmail.com');
UPDATE users SET unit = 'admin' WHERE unit IS NULL AND email = 'resti455@gmail.com';
UPDATE users SET unit = 'head_production' WHERE unit IS NULL AND email = 'sarah499@gmail.com';
UPDATE users SET unit = 'qc_rnd' WHERE unit IS NULL AND email = 'fernanda571@gmail.com';
UPDATE users SET unit = 'operator' WHERE unit IS NULL AND email IN
  ('hendra460@gmail.com','diki574@gmail.com','heri482@gmail.com',
   'sari509@gmail.com','herlan572@gmail.com','degki492@gmail.com',
   'talip472@gmail.com','alfiandi573@gmail.com','irwandi508@gmail.com',
   'andri478@gmail.com','ajura380@gmail.com','hafidz452@gmail.com');
UPDATE users SET unit = 'maintenance' WHERE unit IS NULL AND email IN
  ('hery828@gmail.com','bustami189@gmail.com','dodi479@gmail.com',
   'subiantoro609@gmail.com','firman460@gmail.com');

-- ---------------------------------------------------------------------
-- STRUKTUR DAN PERSONEL (satu baris = satu posisi, name NULL = kosong)
-- ---------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS personnel (
  id          INT UNSIGNED NOT NULL,
  section     ENUM('pimpinan','administrasi','produksi','maintenance') NOT NULL,
  team        VARCHAR(60)  NOT NULL DEFAULT '',
  position    VARCHAR(80)  NOT NULL,
  name        VARCHAR(100) NULL,
  sort_order  INT          NOT NULL DEFAULT 0,
  updated_at  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY personnel_sort_idx (section, sort_order)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Isi awal hanya jika tabel masih kosong, jadi perubahan lewat portal tidak hilang
INSERT INTO personnel (id, section, team, position, name, sort_order)
SELECT * FROM (
  SELECT 1 AS id, 'pimpinan' AS section, '' AS team, 'Head of Department' AS position, 'Miftach Hydayat' AS name, 10 AS sort_order UNION ALL
  SELECT 2, 'pimpinan', '', 'Deputy Head of Department', 'Muhammad Heryadi', 20 UNION ALL
  SELECT 3, 'administrasi', '', 'Admin', 'Resty Apriliani P.', 30 UNION ALL
  SELECT 4, 'administrasi', '', 'Admin', NULL, 40 UNION ALL
  SELECT 5, 'produksi', '', 'Head of Production', 'Sarah Ayatillah', 50 UNION ALL
  SELECT 6, 'produksi', 'Quality Control', 'QC', NULL, 60 UNION ALL
  SELECT 7, 'produksi', 'Research and Development', 'R&D', 'Fernanda', 70 UNION ALL
  SELECT 8, 'produksi', 'Group A', 'Supervisor', 'Hendra W', 80 UNION ALL
  SELECT 9, 'produksi', 'Group A', 'Operator', 'Dicky', 90 UNION ALL
  SELECT 10, 'produksi', 'Group A', 'Operator', 'Hery W', 100 UNION ALL
  SELECT 11, 'produksi', 'Group A', 'Operator', NULL, 110 UNION ALL
  SELECT 12, 'produksi', 'Group B', 'Supervisor', 'Sari Indra', 120 UNION ALL
  SELECT 13, 'produksi', 'Group B', 'Operator', 'Herland', 130 UNION ALL
  SELECT 14, 'produksi', 'Group B', 'Operator', 'Deqky Y.', 140 UNION ALL
  SELECT 15, 'produksi', 'Group B', 'Operator', NULL, 150 UNION ALL
  SELECT 16, 'produksi', 'Group C', 'Supervisor', 'Talip S', 160 UNION ALL
  SELECT 17, 'produksi', 'Group C', 'Operator', 'Alfiandi', 170 UNION ALL
  SELECT 18, 'produksi', 'Group C', 'Operator', 'Irwandi', 180 UNION ALL
  SELECT 19, 'produksi', 'Group C', 'Operator', NULL, 190 UNION ALL
  SELECT 20, 'produksi', 'Group D', 'Supervisor', 'Andri W', 200 UNION ALL
  SELECT 21, 'produksi', 'Group D', 'Operator', 'Ajura E.', 210 UNION ALL
  SELECT 22, 'produksi', 'Group D', 'Operator', 'Hafidz', 220 UNION ALL
  SELECT 23, 'produksi', 'Group D', 'Operator', NULL, 230 UNION ALL
  SELECT 24, 'maintenance', '', 'Head of Maintenance', 'Hery Kristanto', 240 UNION ALL
  SELECT 25, 'maintenance', 'Electrical-Civil', 'Teknisi', 'Bustami', 250 UNION ALL
  SELECT 26, 'maintenance', 'Electrical-Civil', 'Teknisi', 'Dodi U', 260 UNION ALL
  SELECT 27, 'maintenance', 'Mechanical-Plumbing', 'Teknisi', 'Subiantoro', 270 UNION ALL
  SELECT 28, 'maintenance', 'Mechanical-Plumbing', 'Teknisi', 'Abdul Firman', 280 UNION ALL
  SELECT 29, 'maintenance', 'Reservoir Reticulation', 'Teknisi', NULL, 290 UNION ALL
  SELECT 30, 'maintenance', 'Reservoir Reticulation', 'Teknisi', NULL, 300 UNION ALL
  SELECT 31, 'maintenance', 'Reservoir Reticulation', 'Teknisi', NULL, 310
) AS awal
WHERE NOT EXISTS (SELECT 1 FROM personnel);
ALTER TABLE personnel MODIFY id INT UNSIGNED NOT NULL AUTO_INCREMENT;

-- ---------------------------------------------------------------------
-- DOKUMEN DAN SOP (isi file disimpan di folder, bukan di database)
-- ---------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS documents (
  id              INT UNSIGNED NOT NULL AUTO_INCREMENT,
  title           VARCHAR(150) NOT NULL,
  doc_number      VARCHAR(50)  NOT NULL DEFAULT '',
  category        ENUM('sop','formulir','msds','laporan','lainnya') NOT NULL DEFAULT 'sop',
  revision        VARCHAR(20)  NOT NULL DEFAULT '',
  effective_date  DATE NULL,
  file_name       VARCHAR(200) NOT NULL,
  stored_name     VARCHAR(80)  NOT NULL,
  size_bytes      INT UNSIGNED NOT NULL,
  uploaded_by     INT UNSIGNED NOT NULL,
  created_at      DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at      DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  CONSTRAINT documents_uploaded_by_fk FOREIGN KEY (uploaded_by) REFERENCES users (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ---------------------------------------------------------------------
-- KONTAK DI HALAMAN DEPAN
-- ---------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS site_settings (
  setting_key    VARCHAR(40)  NOT NULL,
  setting_value  VARCHAR(255) NOT NULL DEFAULT '',
  PRIMARY KEY (setting_key)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ---------------------------------------------------------------------
-- PERCOBAAN LOGIN GAGAL (untuk membatasi tebak password, versi PHP)
-- ---------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS login_attempts (
  id            INT UNSIGNED NOT NULL AUTO_INCREMENT,
  ip            VARCHAR(45) NOT NULL,
  attempted_at  DATETIME    NOT NULL,
  PRIMARY KEY (id),
  KEY login_attempts_ip_idx (ip, attempted_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
