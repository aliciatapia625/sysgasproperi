const Usuario = require('../models/Usuario');
const Pedido  = require('../models/Pedido');

// HU-011 TA-037: Conductores activos con cantidad de pedidos activos en curso
exports.disponibles = async (req, res) => {
  try {
    const conductores = await Usuario.find({ rol: 'CONDUCTOR', activo: true })
      .select('nombre apellido telefono');

    const resultado = await Promise.all(conductores.map(async (c) => {
      const pedidosActivos = await Pedido.countDocuments({
        conductor: c._id, estado: { $in: ['ASIGNADO','EN_RUTA'] },
      });
      return { ...c.toObject(), pedidosActivos };
    }));

    res.json({ success: true, conductores: resultado });
  } catch {
    res.status(500).json({ success: false, mensaje: 'Error del servidor.' });
  }
};
