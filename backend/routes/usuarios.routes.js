const { Router } = require('express');
const { body } = require('express-validator');
const { crear, listar, actualizar, cambiarEstado } = require('../controllers/usuariosController');
const { protegerRuta, autorizar } = require('../middleware/authMiddleware');

const router = Router();
router.use(protegerRuta, autorizar('ADMINISTRADOR'));

// HU-001 TA-002: Crear usuario
router.post('/', [
  body('nombre').notEmpty().trim(),
  body('apellido').notEmpty().trim(),
  body('email').isEmail().normalizeEmail(),
  body('rol').optional().isIn(['ADMINISTRADOR','DESPACHADOR','CONDUCTOR','CLIENTE']),
], crear);

// HU-001: Listar usuarios
router.get('/', listar);

// HU-002 TA-007: Actualizar usuario
router.put('/:id', [
  body('nombre').optional().notEmpty().trim(),
  body('apellido').optional().notEmpty().trim(),
  body('rol').optional().isIn(['ADMINISTRADOR','DESPACHADOR','CONDUCTOR','CLIENTE']),
], actualizar);

// HU-003 TA-010: Activar / Desactivar cuenta
router.patch('/:id/estado', cambiarEstado);

module.exports = router;
