const crypto = require('crypto');
const { validationResult } = require('express-validator');
const Usuario = require('../models/Usuario');
const { enviarCredenciales } = require('../utils/emailService');

const genPassword = () => crypto.randomBytes(5).toString('hex').toUpperCase();

// HU-001 TA-002: Registrar nuevo usuario con contraseña temporal y envío de email
exports.crear = async (req, res) => {
  const errores = validationResult(req);
  if (!errores.isEmpty()) return res.status(400).json({ success: false, errores: errores.array() });

  const { nombre, apellido, email, telefono, rol } = req.body;
  try {
    // TA-003: validar email único
    if (await Usuario.findOne({ email }))
      return res.status(400).json({ success: false, mensaje: 'El email ya está registrado.' });

    // TA-004: generar contraseña temporal automática
    const passwordTemporal = genPassword();
    const usuario = await Usuario.create({ nombre, apellido, email, telefono, rol: rol || 'CLIENTE',
      password: passwordTemporal, modificadoPor: req.usuario._id, modificadoFecha: new Date() });

    // TA-005: enviar email con credenciales
    enviarCredenciales(email, nombre, passwordTemporal).catch(() => {});

    res.status(201).json({ success: true, mensaje: `Usuario creado. Credenciales enviadas a ${email}.`,
      usuario: { id: usuario._id, nombre, apellido, email, rol: usuario.rol, activo: true } });
  } catch {
    res.status(500).json({ success: false, mensaje: 'Error del servidor.' });
  }
};

// HU-001: Listar usuarios con filtros por nombre, rol y estado
exports.listar = async (req, res) => {
  try {
    const { nombre, rol, activo, page = 1, limit = 20 } = req.query;
    const filtro = {};
    if (nombre) filtro.$or = [{ nombre: { $regex: nombre, $options: 'i' } }, { email: { $regex: nombre, $options: 'i' } }];
    if (rol) filtro.rol = rol;
    if (activo !== undefined) filtro.activo = activo === 'true';

    const total = await Usuario.countDocuments(filtro);
    const usuarios = await Usuario.find(filtro).sort({ createdAt: -1 })
      .skip((page - 1) * limit).limit(Number(limit));
    res.json({ success: true, total, usuarios });
  } catch {
    res.status(500).json({ success: false, mensaje: 'Error del servidor.' });
  }
};

// HU-002 TA-007: Actualizar nombre, apellido, teléfono y rol
// HU-002 TA-008: Registrar fecha y responsable de la modificación
exports.actualizar = async (req, res) => {
  const errores = validationResult(req);
  if (!errores.isEmpty()) return res.status(400).json({ success: false, errores: errores.array() });

  try {
    const usuario = await Usuario.findById(req.params.id);
    if (!usuario) return res.status(404).json({ success: false, mensaje: 'Usuario no encontrado.' });

    const { nombre, apellido, telefono, rol } = req.body;
    if (nombre) usuario.nombre = nombre;
    if (apellido) usuario.apellido = apellido;
    if (telefono !== undefined) usuario.telefono = telefono;
    if (rol) usuario.rol = rol;
    usuario.modificadoPor = req.usuario._id;
    usuario.modificadoFecha = new Date();
    await usuario.save();

    res.json({ success: true, mensaje: 'Usuario actualizado.', usuario });
  } catch {
    res.status(500).json({ success: false, mensaje: 'Error del servidor.' });
  }
};

// HU-003 TA-010: Activar o desactivar cuenta sin borrar historial
exports.cambiarEstado = async (req, res) => {
  try {
    const usuario = await Usuario.findById(req.params.id);
    if (!usuario) return res.status(404).json({ success: false, mensaje: 'Usuario no encontrado.' });
    if (usuario._id.equals(req.usuario._id))
      return res.status(400).json({ success: false, mensaje: 'No puedes desactivar tu propia cuenta.' });

    usuario.activo = !usuario.activo;
    usuario.modificadoPor = req.usuario._id;
    usuario.modificadoFecha = new Date();
    await usuario.save();
    res.json({ success: true, mensaje: `Usuario ${usuario.activo ? 'activado' : 'desactivado'}.`, activo: usuario.activo });
  } catch {
    res.status(500).json({ success: false, mensaje: 'Error del servidor.' });
  }
};
