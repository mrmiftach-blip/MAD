/**
 * Membuat database + tabel dari database/schema.sql
 * (sama saja dengan Import file itu lewat phpMyAdmin).
 */
const fs = require('fs');
const path = require('path');
const mysql = require('mysql2/promise');
const env = require('../src/config/env');

(async () => {
  let sql = fs.readFileSync(path.join(__dirname, '../../database/schema.sql'), 'utf8');
  // Pakai nama database dari .env
  sql = sql.replace(/\blabtrack_pro\b/g, env.db.database);

  const { database, ...conn } = env.db;
  const c = await mysql.createConnection({ ...conn, multipleStatements: true });
  await c.query(sql);
  await c.end();
  console.log(`Database "${database}" dan tabel berhasil dibuat / sudah ada`);
})().catch((e) => {
  console.error('Gagal migrate:', e.code || '', e.message);
  if (e.code === 'ECONNREFUSED') console.error('-> MySQL belum jalan. Klik Start pada MySQL di XAMPP.');
  process.exit(1);
});
