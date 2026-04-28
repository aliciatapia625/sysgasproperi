const mongoose = require('mongoose');

// HU-005: Modelo de pedido de cilindros de gas
const PedidoSchema = new mongoose.Schema({
  cliente:  { type: mongoose.Schema.Types.ObjectId, ref: 'Usuario', required: true },
  tipoCilindro: { type: String, enum: ['10kg','15kg','45kg'], required: true },
  cantidad: { type: Number, required: true, min: 1 },
  direccion: {
    texto: { type: String, required: true },
    lat:   { type: Number, default: null },
    lng:   { type: Number, default: null },
  },
  horarioPreferido:    { type: String, default: null },
  metodoPago:          { type: String, enum: ['EFECTIVO','TRANSFERENCIA'], default: 'EFECTIVO' },
  estado: {
    type: String,
    enum: ['PENDIENTE','CONFIRMADO','ASIGNADO','EN_RUTA','ENTREGADO','CANCELADO','FALLIDO'],
    default: 'PENDIENTE',
  },
  conductor:           { type: mongoose.Schema.Types.ObjectId, ref: 'Usuario', default: null },
  motivoCancelacion:   { type: String, default: null },
  // TA-019: controla si el inventario fue reservado para este pedido
  inventarioReservado: { type: Boolean, default: false },
  fechaAsignacion:     { type: Date, default: null },
}, { timestamps: true });

module.exports = mongoose.model('Pedido', PedidoSchema);
