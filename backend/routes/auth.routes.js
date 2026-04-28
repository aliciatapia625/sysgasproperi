const { Router } = require('express');
const { body } = require('express-validator');
const { login, solicitarRecuperacion, restablecerPassword, perfil } = require('../controllers/authController');
const { protegerRuta } = require('../middleware/authMiddleware');

const router = Router();

// HU-004 TA-013: Login
router.post('/login', [
  body('email').isEmail().normalizeEmail(),
  body('password').notEmpty(),
], login);

// HU-004 TA-015: Recuperar contraseña
router.post('/recuperar-password', [body('email').isEmail().normalizeEmail()], solicitarRecuperacion);

// HU-004 TA-015: Restablecer contraseña
router.post('/restablecer-password', [
  body('email').isEmail().normalizeEmail(),
  body('token').notEmpty(),
  body('nuevaPassword').isLength({ min: 6 }),
], restablecerPassword);

// Perfil del usuario autenticado
router.get('/perfil', protegerRuta, perfil);

module.exports = router;
