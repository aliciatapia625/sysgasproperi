const Pedido  = require('../models/Pedido');
const Usuario = require('../models/Usuario');

// HU-012 TA-040/041: Asignar pedido a conductor validando estado y existencia
exports.asignar = async (req, res) => {
  const { pedidoId, conductorId } = req.body;
  try {
    const [pedido, conductor] = await Promise.all([
      Pedido.findById(pedidoId),
      Usuario.findOne({ _id: conductorId, rol: 'CONDUCTOR', activo: true }),
    ]);

    if (!pedido)
      return res.status(404).json({ success: false, mensaje: 'Pedido no encontrado.' });
    if (!conductor)
      return res.status(404).json({ success: false, mensaje: 'Conductor no válido.' });
    if (!['PENDIENTE','CONFIRMADO'].includes(pedido.estado))
      return res.status(400).json({ success: false, mensaje: 'El pedido ya fue asignado.' });

    pedido.conductor       = conductorId;
    pedido.estado          = 'ASIGNADO';
    pedido.fechaAsignacion = new Date();
    await pedido.save();

    // TA-042: notificación push al conductor — se integra en Sprint 4 con Firebase
    res.json({ success: true, mensaje: 'Pedido asignado correctamente.', pedido });
  } catch {
    res.status(500).json({ success: false, mensaje: 'Error del servidor.' });
  }
};
