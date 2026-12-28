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
