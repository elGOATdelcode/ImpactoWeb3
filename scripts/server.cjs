require('dotenv').config();

const express = require('express');
const path = require('path');
const app = express();
const PORT = Number(process.env.PORT || 3001);

// API de consultas a blockchain.
app.get('/api/data', require('../api/data'));

// Comprobación de disponibilidad del servidor.
app.get('/health', (req, res) => {
    res.status(200).json({ status: 'ok' });
});

// Evitar que rutas API desconocidas devuelvan HTML.
app.use('/api', (req, res) => {
    res.status(404).json({ error: 'Ruta no encontrada' });
});

// Servir el frontend compilado por Vite.
const distPath = path.join(__dirname, '../dist');
app.use(express.static(distPath));

// Página principal y rutas de la aplicación.
app.get('*', (req, res) => {
    res.sendFile(path.join(distPath, 'index.html'));
});

// Railway asigna PORT automáticamente.
app.listen(PORT, '0.0.0.0', () => {
    console.log(`ImpactoWeb3 iniciado en puerto ${PORT}`);
});