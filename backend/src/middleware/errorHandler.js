const HttpError = require('../utils/httpError');

// eslint-disable-next-line no-unused-vars
function errorHandler(err, _req, res, _next) {
  if (err instanceof HttpError) {
    return res.status(err.status).json({ message: err.message, errors: err.details });
  }
  if (err.type === 'entity.parse.failed') {
    return res.status(400).json({ message: 'Body JSON tidak valid' });
  }
  // Pelanggaran CHECK constraint (MySQL 3819, MariaDB 4025)
  if (err.errno === 3819 || err.errno === 4025) {
    return res.status(400).json({ message: 'Nilai di luar range yang diizinkan' });
  }
  if (err.code === 'ECONNREFUSED' || err.code === 'ER_ACCESS_DENIED_ERROR' || err.code === 'ER_BAD_DB_ERROR') {
    console.error(`[db] ${err.code}: ${err.message}`);
    return res.status(503).json({ message: 'Database tidak terhubung. Pastikan MySQL di XAMPP sudah Start.' });
  }
  console.error(err);
  return res.status(500).json({ message: 'Terjadi kesalahan pada server' });
}

module.exports = errorHandler;
