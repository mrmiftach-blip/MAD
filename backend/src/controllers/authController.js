const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const db = require('../config/db');
const env = require('../config/env');
const HttpError = require('../utils/httpError');

// Hash dummy agar waktu respon sama ketika email tidak ditemukan
const DUMMY_HASH = bcrypt.hashSync('dummy-password-for-timing', 10);

async function login(req, res) {
  const email = String(req.body?.email || '').trim().toLowerCase();
  const password = String(req.body?.password || '');
  if (!email || !password) throw new HttpError(400, 'Email dan password wajib diisi');

  const rows = await db.query(
    'SELECT id, email, password_hash, full_name, role, is_active FROM users WHERE email = ?',
    [email],
  );
  const user = rows[0];
  const ok = await bcrypt.compare(password, user ? user.password_hash : DUMMY_HASH);
  if (!user || !ok || !user.is_active) throw new HttpError(401, 'Email atau password salah');

  const token = jwt.sign(
    { sub: user.id, email: user.email, role: user.role, name: user.full_name },
    env.jwtSecret,
    { expiresIn: env.jwtExpiresIn },
  );

  res.json({
    token,
    user: { id: user.id, email: user.email, name: user.full_name, role: user.role },
  });
}

async function me(req, res) {
  const rows = await db.query(
    'SELECT id, email, full_name AS name, role FROM users WHERE id = ? AND is_active = 1',
    [req.user.id],
  );
  if (!rows[0]) throw new HttpError(401, 'User tidak ditemukan');
  res.json({ user: rows[0] });
}

module.exports = { login, me };
