require('dotenv').config({ path: require('path').join(__dirname, '.env') });
const express = require('express');
const cors = require('cors');
const connectDB = require('./config/db');

connectDB();

const app = express();
app.use(cors());
app.use(express.json());

// Sprint 1: Autenticación y Gestión de Usuarios
app.use('/api/auth',     require('./routes/auth.routes'));
app.use('/api/usuarios', require('./routes/usuarios.routes'));

// Sprint 2: Pedidos, Conductores y Asignaciones
app.use('/api/pedidos',      require('./routes/pedidos.routes'));
app.use('/api/conductores',  require('./routes/conductores.routes'));
app.use('/api/asignaciones', require('./routes/asignaciones.routes'));

app.get('/api/health', (_, res) => res.json({ success: true, sprint: 2 }));

app.use((req, res) => res.status(404).json({ success: false, mensaje: 'Ruta no encontrada.' }));

const PORT = process.env.PORT || 3000;
app.listen(PORT, () => console.log(`SysGasProperi API - Puerto ${PORT}`));

module.exports = app;
