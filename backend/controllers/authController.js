const jwt = require('jsonwebtoken');
const crypto = require('crypto');
const { validationResult } = require('express-validator');
const Usuario = require('../models/Usuario');
const { enviarRecuperacion } = require('../utils/emailService');

const generarToken = (id) => jwt.sign({ id }, process.env.JWT_SECRET, { expiresIn: process.env.JWT_EXPIRES_IN });

// HU-004 TA-013: Iniciar sesión y retornar JWT
exports.login = async (req, res) => {
  const errores = validationResult(req);
  if (!errores.isEmpty()) return res.status(400).json({ success: false, errores: errores.array() });

  const { email, password } = req.body;
  try {
    const usuario = await Usuario.findOne({ email }).select('+password');
    if (!usuario || !usuario.activo)
      return res.status(401).json({ success: false, mensaje: 'Credenciales incorrectas.' });

    const ok = await usuario.compararPassword(password);
    if (!ok) return res.status(401).json({ success: false, mensaje: 'Credenciales incorrectas.' });

    // TA-014: incluir rol para redirección dinámica en el cliente
    res.json({ success: true, token: generarToken(usuario._id),
      usuario: { id: usuario._id, nombre: usuario.nombre, apellido: usuario.apellido, email: usuario.email, rol: usuario.rol } });
  } catch (e) {
    res.status(500).json({ success: false, mensaje: 'Error del servidor.' });
  }
};

// HU-004 TA-015: Solicitar código de recuperación (6 dígitos, expira en 30 min)
exports.solicitarRecuperacion = async (req, res) => {
  try {
    const usuario = await Usuario.findOne({ email: req.body.email });
    if (usuario) {
      const codigo = crypto.randomInt(100000, 999999).toString();
      usuario.resetToken = codigo;
      usuario.resetExpires = new Date(Date.now() + 30 * 60000);
      await usuario.save({ validateBeforeSave: false });
      await enviarRecuperacion(usuario.email, usuario.nombre, codigo).catch(() => {});
    }
    res.json({ success: true, mensaje: 'Si el email existe recibirás el código.' });
  } catch {
    res.status(500).json({ success: false, mensaje: 'Error del servidor.' });
  }
};

// HU-004 TA-015: Restablecer contraseña con el código recibido
exports.restablecerPassword = async (req, res) => {
  const { email, token, nuevaPassword } = req.body;
  try {
    const usuario = await Usuario.findOne({ email, resetToken: token, resetExpires: { $gt: Date.now() } });
    if (!usuario) return res.status(400).json({ success: false, mensaje: 'Código inválido o expirado.' });

    usuario.password = nuevaPassword;
    usuario.resetToken = null;
    usuario.resetExpires = null;
    await usuario.save();
    res.json({ success: true, mensaje: 'Contraseña restablecida correctamente.' });
  } catch {
    res.status(500).json({ success: false, mensaje: 'Error del servidor.' });
  }
};

// Obtener perfil del usuario autenticado
exports.perfil = (req, res) => {
  const { _id: id, nombre, apellido, email, rol, telefono } = req.usuario;
  res.json({ success: true, usuario: { id, nombre, apellido, email, rol, telefono } });
};
