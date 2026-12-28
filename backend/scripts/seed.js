/**
 * Membuat akun awal. Password di-hash dengan bcrypt (tidak disimpan plaintext).
 * PERINGATAN: password demo ini lemah. Ganti setelah aplikasi dipakai sungguhan.
 */
const bcrypt = require('bcryptjs');
const { pool } = require('../src/config/db');

const USERS = [
  { email: 'sarah@gmail.com',  password: 'abcdef', name: 'Sarah',   role: 'admin' },
  { email: 'orang1@gmail.com', password: '111111', name: 'Orang 1', role: 'user' },
  { email: 'orang2@gmail.com', password: '222222', name: 'Orang 2', role: 'user' },
  { email: 'orang3@gmail.com', password: '333333', name: 'Orang 3', role: 'user' },
  { email: 'orang4@gmail.com', password: '444444', name: 'Orang 4', role: 'user' },
  { email: 'view1@gmail.com',  password: '111111', name: 'Viewer 1', role: 'viewer' },
  { email: 'view2@gmail.com',  password: '222222', name: 'Viewer 2', role: 'viewer' },
];

(async () => {
  for (const u of USERS) {
    const hash = await bcrypt.hash(u.password, 12);
    await pool.query(
      `INSERT INTO users (email, password_hash, full_name, role)
       VALUES (?, ?, ?, ?)
       ON DUPLICATE KEY UPDATE
         password_hash = VALUES(password_hash),
         full_name = VALUES(full_name),
         role = VALUES(role)`,
      [u.email, hash, u.name, u.role],
    );
    console.log(`  OK ${u.role.padEnd(6)} ${u.email}`);
  }
  console.log('Seed user selesai');
  await pool.end();
})().catch((e) => { console.error('Gagal seed:', e.code || '', e.message); process.exit(1); });
