const mongoose = require('mongoose');
const bcrypt = require('bcryptjs');

// HU-001: Modelo base de usuarios con roles ADMINISTRADOR, DESPACHADOR, CONDUCTOR, CLIENTE
const UsuarioSchema = new mongoose.Schema({
  nombre:    { type: String, required: true, trim: true },
  apellido:  { type: String, required: true, trim: true },
  email:     { type: String, required: true, unique: true, lowercase: true, trim: true },
  password:  { type: String, required: true, minlength: 6, select: false },
  telefono:  { type: String, default: null },
  rol:       { type: String, enum: ['ADMINISTRADOR','DESPACHADOR','CONDUCTOR','CLIENTE'], default: 'CLIENTE' },
  activo:    { type: Boolean, default: true },
  // TA-015: campos para recuperación de contraseña
  resetToken:   { type: String, default: null },
  resetExpires: { type: Date,   default: null },
  // TA-008: auditoría de última modificación
  modificadoPor:    { type: mongoose.Schema.Types.ObjectId, ref: 'Usuario', default: null },
  modificadoFecha:  { type: Date, default: null },
}, { timestamps: true });

// Hook: hashear contraseña antes de guardar
UsuarioSchema.pre('save', async function (next) {
  if (!this.isModified('password')) return next();
  this.password = await bcrypt.hash(this.password, 10);
  next();
});

// Método: comparar contraseña ingresada
UsuarioSchema.methods.compararPassword = function (ingresada) {
  return bcrypt.compare(ingresada, this.password);
};

module.exports = mongoose.model('Usuario', UsuarioSchema);
