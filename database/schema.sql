-- =====================================================================
-- LabTrack_Pro - Schema MySQL / MariaDB (XAMPP)
-- Cara pakai (pilih salah satu):
--   a) phpMyAdmin > tab "Import" > pilih file ini > klik "Import"
--   b) dari folder backend: npm.cmd run migrate
-- Kompatibel dengan MariaDB 10.4+ (XAMPP) dan MySQL 8.0.16+
-- =====================================================================

CREATE DATABASE IF NOT EXISTS labtrack_pro
  CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE labtrack_pro;

-- ---------------------------------------------------------------------
-- USERS
-- ---------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS users (
  id             INT UNSIGNED NOT NULL AUTO_INCREMENT,
  email          VARCHAR(150) NOT NULL,
  password_hash  VARCHAR(100) NOT NULL,          -- hash bcrypt, BUKAN password asli
  full_name      VARCHAR(100) NOT NULL,
  role           ENUM('admin','user','viewer') NOT NULL DEFAULT 'user',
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
