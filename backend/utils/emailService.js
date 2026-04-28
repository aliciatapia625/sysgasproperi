const nodemailer = require('nodemailer');

// TA-005/015: Transporte SMTP — usa Mailtrap (sandbox) en desarrollo
const transporter = nodemailer.createTransport({
  host: process.env.EMAIL_HOST,
  port: parseInt(process.env.EMAIL_PORT || '2525'),
  auth: { user: process.env.EMAIL_USER, pass: process.env.EMAIL_PASS },
});

// TA-005: Enviar credenciales temporales al nuevo usuario
const enviarCredenciales = (email, nombre, password) =>
  transporter.sendMail({
    from: process.env.EMAIL_FROM,
    to: email,
    subject: 'SysGasProperi - Credenciales de acceso',
    html: `<p>Hola <b>${nombre}</b>, tu cuenta fue creada.</p>
           <p><b>Email:</b> ${email}</p>
           <p><b>Contraseña temporal:</b> ${password}</p>
           <p>Cámbiala al iniciar sesión por primera vez.</p>`,
  });

// TA-015: Enviar código de recuperación de contraseña
const enviarRecuperacion = (email, nombre, codigo) =>
  transporter.sendMail({
    from: process.env.EMAIL_FROM,
    to: email,
    subject: 'SysGasProperi - Recuperación de contraseña',
    html: `<p>Hola <b>${nombre}</b>, tu código es: <b style="font-size:24px">${codigo}</b></p>
           <p>Expira en 30 minutos.</p>`,
  });

module.exports = { enviarCredenciales, enviarRecuperacion };
