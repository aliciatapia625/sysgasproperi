const { validationResult } = require('express-validator');
const Pedido = require('../models/Pedido');

// HU-005 TA-018: Crear pedido | TA-019: marcar inventario como reservado
exports.crear = async (req, res) => {
  const err = validationResult(req);
  if (!err.isEmpty()) return res.status(400).json({ success: false, errores: err.array() });

  const { tipoCilindro, cantidad, direccion, horarioPreferido, metodoPago } = req.body;
  try {
    const pedido = await Pedido.create({
      cliente: req.usuario._id, tipoCilindro, cantidad,
      direccion, horarioPreferido, metodoPago, inventarioReservado: true,
    });
    res.status(201).json({ success: true, pedido });
  } catch {
    res.status(500).json({ success: false, mensaje: 'Error del servidor.' });
  }
};

// HU-008 TA-027: Historial del cliente con filtros de estado y rango de fechas
exports.historial = async (req, res) => {
  try {
    const { estado, desde, hasta } = req.query;
    const f = { cliente: req.usuario._id };
    if (estado && estado !== 'TODOS') f.estado = estado;
    if (desde || hasta) {
      f.createdAt = {};
      if (desde) f.createdAt.$gte = new Date(desde);
      if (hasta) f.createdAt.$lte = new Date(hasta);
    }
    const pedidos = await Pedido.find(f).sort({ createdAt: -1 })
      .populate('conductor', 'nombre apellido telefono');
    res.json({ success: true, pedidos });
  } catch {
    res.status(500).json({ success: false, mensaje: 'Error del servidor.' });
  }
};

// HU-010 TA-033: Pedidos sin asignar para el panel del despachador
exports.pendientes = async (req, res) => {
  try {
    const pedidos = await Pedido.find({ estado: { $in: ['PENDIENTE','CONFIRMADO'] } })
      .sort({ createdAt: 1 })
      .populate('cliente', 'nombre apellido telefono');
    res.json({ success: true, total: pedidos.length, pedidos });
  } catch {
    res.status(500).json({ success: false, mensaje: 'Error del servidor.' });
  }
};

// HU-006 TA-021/022: Modificar pedido solo si está en estado PENDIENTE
exports.actualizar = async (req, res) => {
  const err = validationResult(req);
  if (!err.isEmpty()) return res.status(400).json({ success: false, errores: err.array() });
  try {
    const pedido = await Pedido.findOne({ _id: req.params.id, cliente: req.usuario._id });
    if (!pedido)
      return res.status(404).json({ success: false, mensaje: 'Pedido no encontrado.' });
    if (pedido.estado !== 'PENDIENTE')
      return res.status(400).json({ success: false, mensaje: 'Solo se permiten cambios en pedidos pendientes.' });

    const { tipoCilindro, cantidad, direccion, horarioPreferido } = req.body;
    if (tipoCilindro) pedido.tipoCilindro = tipoCilindro;
    if (cantidad)     pedido.cantidad     = cantidad;
    if (direccion)    pedido.direccion    = direccion;
    if (horarioPreferido !== undefined) pedido.horarioPreferido = horarioPreferido;
    await pedido.save();
    res.json({ success: true, mensaje: 'Pedido actualizado.', pedido });
  } catch {
    res.status(500).json({ success: false, mensaje: 'Error del servidor.' });
  }
};

// HU-007 TA-024/025: Cancelar pedido y liberar inventario reservado
exports.cancelar = async (req, res) => {
  try {
    const pedido = await Pedido.findOne({ _id: req.params.id, cliente: req.usuario._id });
    if (!pedido)
      return res.status(404).json({ success: false, mensaje: 'Pedido no encontrado.' });
    if (!['PENDIENTE','CONFIRMADO'].includes(pedido.estado))
      return res.status(400).json({ success: false, mensaje: 'No se puede cancelar en este estado.' });

    pedido.estado              = 'CANCELADO';
    pedido.motivoCancelacion   = req.body.motivo ?? 'Sin motivo indicado';
    pedido.inventarioReservado = false;
    await pedido.save();
    res.json({ success: true, mensaje: 'Pedido cancelado.' });
  } catch {
    res.status(500).json({ success: false, mensaje: 'Error del servidor.' });
  }
};

// HU-009 TA-030: Detalle completo de un pedido
exports.detalle = async (req, res) => {
  try {
    const pedido = await Pedido.findById(req.params.id)
      .populate('cliente',   'nombre apellido telefono email')
      .populate('conductor', 'nombre apellido telefono');
    if (!pedido)
      return res.status(404).json({ success: false, mensaje: 'Pedido no encontrado.' });
    res.json({ success: true, pedido });
  } catch {
    res.status(500).json({ success: false, mensaje: 'Error del servidor.' });
  }
};

// HU-015 TA-051: Pedidos asignados al conductor autenticado ordenados por ruta
exports.misPedidos = async (req, res) => {
  try {
    const pedidos = await Pedido.find({
      conductor: req.usuario._id,
      estado: { $in: ['ASIGNADO','EN_RUTA'] },
    }).sort({ fechaAsignacion: 1 })
      .populate('cliente', 'nombre apellido telefono');
    res.json({ success: true, pedidos });
  } catch {
    res.status(500).json({ success: false, mensaje: 'Error del servidor.' });
  }
};

// HU-032 TA-103: Detalle del pedido con datos del cliente para el conductor
exports.detalleConductor = async (req, res) => {
  try {
    const pedido = await Pedido.findOne({ _id: req.params.id, conductor: req.usuario._id })
      .populate('cliente', 'nombre apellido telefono');
    if (!pedido)
      return res.status(404).json({ success: false, mensaje: 'No encontrado.' });
    res.json({ success: true, pedido });
  } catch {
    res.status(500).json({ success: false, mensaje: 'Error del servidor.' });
  }
};
