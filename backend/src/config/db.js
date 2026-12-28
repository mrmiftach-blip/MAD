const mysql = require('mysql2/promise');
const env = require('./env');

const pool = mysql.createPool({
  ...env.db,
  connectionLimit: 10,
  decimalNumbers: true, // DECIMAL -> number JS (7.25, bukan "7.25")
  dateStrings: true,    // DATE/DATETIME -> string apa adanya (hindari geser timezone)
  timezone: 'Z',
  charset: 'utf8mb4',
});

/** Jalankan query dengan placeholder "?" dan kembalikan hasilnya. */
async function query(sql, params = []) {
  const [result] = await pool.query(sql, params);
  return result;
}

module.exports = { pool, query };
