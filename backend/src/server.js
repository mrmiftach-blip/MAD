const app = require('./app');
const env = require('./config/env');
const { pool } = require('./config/db');

app.listen(env.port, async () => {
  console.log(`LabTrack_Pro API berjalan di http://localhost:${env.port}`);
  try {
    await pool.query('SELECT 1 FROM users LIMIT 1');
    console.log(`Database "${env.db.database}" terhubung`);
  } catch (e) {
    console.error(`\n[PERINGATAN] Database belum siap: ${e.code || e.message}`);
    console.error('  - Pastikan Apache & MySQL sudah Start di XAMPP Control Panel');
    console.error('  - Pastikan database & tabel sudah dibuat (npm.cmd run migrate)');
    console.error('  - Cek DB_HOST, DB_USER, DB_PASSWORD, DB_NAME di file .env\n');
  }
});
