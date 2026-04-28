const { Router } = require('express');
const { body }   = require('express-validator');
const c = require('../controllers/pedidosController');
const { protegerRuta, autorizar } = require('../middleware/authMiddleware');

const r = Router();
r.use(protegerRuta);

// HU-005 TA-018
r.post('/', autorizar('CLIENTE'), [
  body('tipoCilindro').isIn(['10kg','15kg','45kg']),
  body('cantidad').isInt({ min: 1 }),
  body('direccion.texto').notEmpty().trim(),
  body('metodoPago').optional().isIn(['EFECTIVO','TRANSFERENCIA']),
], c.crear);

// HU-008
r.get('/historial', autorizar('CLIENTE'), c.historial);

// HU-010
r.get('/pendientes', autorizar('DESPACHADOR','ADMINISTRADOR'), c.pendientes);

// HU-015
r.get('/mis-pedidos', autorizar('CONDUCTOR'), c.misPedidos);

// HU-009
r.get('/:id', c.detalle);

// HU-032
r.get('/:id/conductor', autorizar('CONDUCTOR'), c.detalleConductor);

// HU-006
r.put('/:id', autorizar('CLIENTE'), [
  body('cantidad').optional().isInt({ min: 1 }),
  body('tipoCilindro').optional().isIn(['10kg','15kg','45kg']),
], c.actualizar);

// HU-007
r.delete('/:id', autorizar('CLIENTE'), c.cancelar);

module.exports = r;
