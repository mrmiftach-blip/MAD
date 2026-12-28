const jwt = require('jsonwebtoken');
const env = require('../config/env');
const HttpError = require('../utils/httpError');

/** Wajib login: membaca header Authorization: Bearer <token> */
function authenticate(req, _res, next) {
  const header = req.headers.authorization || '';
  const [scheme, token] = header.split(' ');
  if (scheme !== 'Bearer' || !token) {
    return next(new HttpError(401, 'Silakan login terlebih dahulu'));
  }
  try {
    const payload = jwt.verify(token, env.jwtSecret);
    req.user = { id: payload.sub, email: payload.email, role: payload.role, name: payload.name };
    return next();
  } catch {
    return next(new HttpError(401, 'Sesi tidak valid atau kedaluwarsa, silakan login ulang'));
  }
}

/**
 * Batasi akses berdasarkan role.
 *   admin  : lihat, input, edit, hapus
 *   user   : lihat, input
 *   viewer : lihat laporan
 */
function authorize(...roles) {
  return (req, _res, next) => {
    if (!req.user || !roles.includes(req.user.role)) {
      return next(new HttpError(403, 'Anda tidak memiliki akses untuk aksi ini'));
    }
    return next();
  };
}

module.exports = { authenticate, authorize };
