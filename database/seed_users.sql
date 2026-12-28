-- =====================================================================
-- LabTrack_Pro - Akun awal (alternatif dari: npm.cmd run seed)
-- Import lewat phpMyAdmin SETELAH schema.sql.
-- Password disimpan sebagai hash bcrypt. Password login:
--   admin  sarah@gmail.com    / abcdef
--   user   orang1@gmail.com   / 111111
--   user   orang2@gmail.com   / 222222
--   user   orang3@gmail.com   / 333333
--   user   orang4@gmail.com   / 444444
--   viewer view1@gmail.com    / 111111
--   viewer view2@gmail.com    / 222222
-- PERINGATAN: password demo ini lemah, ganti sebelum dipakai sungguhan.
-- =====================================================================

USE labtrack_pro;

INSERT INTO users (email, password_hash, full_name, role) VALUES
  ('sarah@gmail.com', '$2b$12$NoZIut73tQlt8ivA/3Ls8.KkYnf2svop2uQNKa7ou.CtzzNlK5ih6', 'Sarah', 'admin'),
  ('orang1@gmail.com', '$2b$12$jjy3SLTKlctQFX5Wf5F41OfOwLHXruDmmt/WsnS0i0tFTM4xeJ08G', 'Orang 1', 'user'),
  ('orang2@gmail.com', '$2b$12$Qt3HhiZmBcAkFn3bYdjYwuLBeJEVCWZpWvgFJejgJzRnfsDnj8KQK', 'Orang 2', 'user'),
  ('orang3@gmail.com', '$2b$12$fcjXpGhsCogmZbctQFl81e8/M96f1tn02hSzA43maQyq7Ytcif0aq', 'Orang 3', 'user'),
  ('orang4@gmail.com', '$2b$12$P02EZhKpbxHv99zE86FvkO/d27knedZWj.UGEXTe9VuJ/jvjHtzeq', 'Orang 4', 'user'),
  ('view1@gmail.com', '$2b$12$KFQBmFiJqzphXuz4t44ueeAkyPvOSp.Bd2BEVNdmvmo7m8ERIhBEG', 'Viewer 1', 'viewer'),
  ('view2@gmail.com', '$2b$12$gqh1ZERxhCKux18sUswbc.K8wLQA47LKh66tY8CU5/5Vtt.riEZ6q', 'Viewer 2', 'viewer')
ON DUPLICATE KEY UPDATE
  password_hash = VALUES(password_hash),
  full_name = VALUES(full_name),
  role = VALUES(role);
