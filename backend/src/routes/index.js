const { Router } = require('express');
const rateLimit = require('express-rate-limit');
const { authenticate, authorize } = require('../middleware/auth');
const auth = require('../controllers/authController');
const lab = require('../controllers/labDataController');
const report = require('../controllers/reportController');

const router = Router();

// Batasi percobaan login: 20x per 15 menit per IP
const loginLimiter = rateLimit({
  windowMs: 15 * 60 * 1000,
  limit: 20,
  standardHeaders: 'draft-8',
  legacyHeaders: false,
  message: { message: 'Terlalu banyak percobaan login, coba lagi nanti' },
});

const ALL = ['admin', 'user', 'viewer'];

// Auth
router.post('/auth/login', loginLimiter, auth.login);
router.get('/auth/me', authenticate, auth.me);

// Parameter (untuk referensi client)
router.get('/parameters', authenticate, lab.listParameters);

// Lab data
router.get('/lab-data', authenticate, authorize(...ALL), lab.list);
router.get('/lab-data/:id', authenticate, authorize(...ALL), lab.getById);
router.post('/lab-data', authenticate, authorize('admin', 'user'), lab.create);
router.put('/lab-data/:id', authenticate, authorize('admin'), lab.update);
router.delete('/lab-data/:id', authenticate, authorize('admin'), lab.remove);

// Laporan
router.get('/reports', authenticate, authorize(...ALL), report.getReport);

module.exports = router;
