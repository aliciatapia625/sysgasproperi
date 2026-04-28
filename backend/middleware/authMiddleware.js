const jwt = require('jsonwebtoken');
const Usuario = require('../models/Usuario');

// HU-004 TA-013: Verificar token JWT y estado activo de la cuenta
const protegerRuta = async (req, res, next) => {
  const header = req.headers.authorization;
  if (!header?.startsWith('Bearer '))
    return res.status(401).json({ success: false, mensaje: 'Token no proporcionado.' });

  try {
    const decoded = jwt.verify(header.split(' ')[1], process.env.JWT_SECRET);
    const usuario = await Usuario.findById(decoded.id);
    if (!usuario)
      return res.status(401).json({ success: false, mensaje: 'Token inválido.' });
    if (!usuario.activo)
      return res.status(401).json({ success: false, mensaje: 'Cuenta desactivada.' });
    req.usuario = usuario;
    next();
  } catch {
    res.status(401).json({ success: false, mensaje: 'Token expirado o inválido.' });
  }
};

// Verificar que el usuario tenga el rol requerido
const autorizar = (...roles) => (req, res, next) => {
  if (!roles.includes(req.usuario.rol))
    return res.status(403).json({ success: false, mensaje: 'Sin permiso para esta acción.' });
  next();
};

module.exports = { protegerRuta, autorizar };
