const { Router } = require('express');
const { body }   = require('express-validator');
const { asignar } = require('../controllers/asignacionesController');
const { protegerRuta, autorizar } = require('../middleware/authMiddleware');

const r = Router();

// HU-012 TA-040
r.post('/', protegerRuta, autorizar('DESPACHADOR','ADMINISTRADOR'), [
  body('pedidoId').notEmpty(),
  body('conductorId').notEmpty(),
], asignar);

module.exports = r;
