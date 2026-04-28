const { Router } = require('express');
const { disponibles } = require('../controllers/conductoresController');
const { protegerRuta, autorizar } = require('../middleware/authMiddleware');

const r = Router();

// HU-011 TA-037
r.get('/disponibles', protegerRuta, autorizar('DESPACHADOR','ADMINISTRADOR'), disponibles);

module.exports = r;
