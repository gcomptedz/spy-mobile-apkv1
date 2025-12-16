const express = require('express');
const mongoose = require('mongoose');
const cors = require('cors');
const helmet = require('helmet');
const morgan = require('morgan');
const rateLimit = require('express-rate-limit');
const path = require('path');
require('dotenv').config();

const app = express();

// Middleware
app.use(helmet({
  contentSecurityPolicy: false, // Permite carregar recursos externos do dashboard
}));
app.use(cors());
app.use(express.json({ limit: '10mb' }));
app.use(morgan('combined'));

// Servir arquivos estáticos do dashboard
app.use(express.static(path.join(__dirname, 'public')));

// Rate limiting
const limiter = rateLimit({
  windowMs: 15 * 60 * 1000, // 15 minutos
  max: 100 // limite de 100 requisições por IP
});
app.use('/api/', limiter);

// MongoDB Connection
const MONGODB_URI = process.env.MONGODB_URI || 'mongodb://localhost:27017/contador';
mongoose.connect(MONGODB_URI, {
  useNewUrlParser: true,
  useUnifiedTopology: true,
})
.then(() => console.log('✅ MongoDB conectado'))
.catch(err => console.error('❌ Erro MongoDB:', err));

// Schemas
const DeviceDataSchema = new mongoose.Schema({
  deviceId: { type: String, required: true, index: true },
  timestamp: { type: Date, default: Date.now, index: true },
  location: {
    latitude: Number,
    longitude: Number,
    accuracy: Number,
    altitude: Number,
    speed: Number,
    timestamp: Date
  },
  network: {
    connectionType: String,
    localIP: String,
    isWiFi: Boolean,
    isMobile: Boolean
  },
  device: {
    platform: String,
    model: String,
    manufacturer: String,
    version: String,
    brand: String
  },
  battery: {
    level: Number,
    isCharging: Boolean
  },
  appInfo: {
    version: String,
    buildNumber: String
  }
}, { timestamps: true });

const ScreenshotSchema = new mongoose.Schema({
  deviceId: { type: String, required: true, index: true },
  timestamp: { type: Date, default: Date.now },
  imageData: String, // Base64 ou URL
  size: Number,
  format: String
}, { timestamps: true });

const DeviceData = mongoose.model('DeviceData', DeviceDataSchema);
const Screenshot = mongoose.model('Screenshot', ScreenshotSchema);

// Routes

// Health check
app.get('/api/health', (req, res) => {
  res.json({ status: 'ok', timestamp: new Date() });
});

// Receber dados do dispositivo
app.post('/api/data', async (req, res) => {
  try {
    const deviceData = new DeviceData(req.body);
    await deviceData.save();
    
    console.log(`📱 Dados recebidos do dispositivo: ${req.body.deviceId}`);
    
    res.status(201).json({ 
      success: true, 
      message: 'Dados salvos com sucesso',
      id: deviceData._id
    });
  } catch (error) {
    console.error('Erro ao salvar dados:', error);
    res.status(500).json({ 
      success: false, 
      message: 'Erro ao salvar dados',
      error: error.message 
    });
  }
});

// Receber screenshot
app.post('/api/screenshot', async (req, res) => {
  try {
    const screenshot = new Screenshot(req.body);
    await screenshot.save();
    
    console.log(`📸 Screenshot recebido do dispositivo: ${req.body.deviceId}`);
    
    res.status(201).json({ 
      success: true, 
      message: 'Screenshot salvo com sucesso',
      id: screenshot._id
    });
  } catch (error) {
    console.error('Erro ao salvar screenshot:', error);
    res.status(500).json({ 
      success: false, 
      message: 'Erro ao salvar screenshot',
      error: error.message 
    });
  }
});

// Listar todos os dispositivos
app.get('/api/devices', async (req, res) => {
  try {
    const devices = await DeviceData.aggregate([
      {
        $group: {
          _id: '$deviceId',
          lastSeen: { $max: '$timestamp' },
          totalRecords: { $sum: 1 },
          lastLocation: { $last: '$location' },
          lastDevice: { $last: '$device' }
        }
      },
      { $sort: { lastSeen: -1 } }
    ]);
    
    res.json({ success: true, devices });
  } catch (error) {
    console.error('Erro ao listar dispositivos:', error);
    res.status(500).json({ 
      success: false, 
      message: 'Erro ao listar dispositivos',
      error: error.message 
    });
  }
});

// Obter dados de um dispositivo específico
app.get('/api/device/:deviceId', async (req, res) => {
  try {
    const { deviceId } = req.params;
    const { limit = 100, skip = 0 } = req.query;
    
    const data = await DeviceData.find({ deviceId })
      .sort({ timestamp: -1 })
      .limit(parseInt(limit))
      .skip(parseInt(skip));
    
    const total = await DeviceData.countDocuments({ deviceId });
    
    res.json({ 
      success: true, 
      data,
      pagination: {
        total,
        limit: parseInt(limit),
        skip: parseInt(skip)
      }
    });
  } catch (error) {
    console.error('Erro ao buscar dados do dispositivo:', error);
    res.status(500).json({ 
      success: false, 
      message: 'Erro ao buscar dados',
      error: error.message 
    });
  }
});

// Obter última localização de um dispositivo
app.get('/api/device/:deviceId/location/last', async (req, res) => {
  try {
    const { deviceId } = req.params;
    
    const lastData = await DeviceData.findOne({ 
      deviceId,
      'location.latitude': { $exists: true }
    })
    .sort({ timestamp: -1 })
    .select('location timestamp');
    
    if (!lastData) {
      return res.status(404).json({ 
        success: false, 
        message: 'Nenhuma localização encontrada' 
      });
    }
    
    res.json({ success: true, location: lastData });
  } catch (error) {
    console.error('Erro ao buscar localização:', error);
    res.status(500).json({ 
      success: false, 
      message: 'Erro ao buscar localização',
      error: error.message 
    });
  }
});

// Obter histórico de localizações
app.get('/api/device/:deviceId/locations', async (req, res) => {
  try {
    const { deviceId } = req.params;
    const { limit = 50 } = req.query;
    
    const locations = await DeviceData.find({ 
      deviceId,
      'location.latitude': { $exists: true }
    })
    .sort({ timestamp: -1 })
    .limit(parseInt(limit))
    .select('location timestamp');
    
    res.json({ success: true, locations });
  } catch (error) {
    console.error('Erro ao buscar histórico de localizações:', error);
    res.status(500).json({ 
      success: false, 
      message: 'Erro ao buscar histórico',
      error: error.message 
    });
  }
});

// Obter screenshots de um dispositivo
app.get('/api/device/:deviceId/screenshots', async (req, res) => {
  try {
    const { deviceId } = req.params;
    const { limit = 20 } = req.query;
    
    const screenshots = await Screenshot.find({ deviceId })
      .sort({ timestamp: -1 })
      .limit(parseInt(limit));
    
    res.json({ success: true, screenshots });
  } catch (error) {
    console.error('Erro ao buscar screenshots:', error);
    res.status(500).json({ 
      success: false, 
      message: 'Erro ao buscar screenshots',
      error: error.message 
    });
  }
});

// Estatísticas gerais
app.get('/api/stats', async (req, res) => {
  try {
    const totalDevices = await DeviceData.distinct('deviceId').then(arr => arr.length);
    const totalRecords = await DeviceData.countDocuments();
    const totalScreenshots = await Screenshot.countDocuments();
    
    const last24h = await DeviceData.countDocuments({
      timestamp: { $gte: new Date(Date.now() - 24 * 60 * 60 * 1000) }
    });
    
    res.json({ 
      success: true, 
      stats: {
        totalDevices,
        totalRecords,
        totalScreenshots,
        recordsLast24h: last24h
      }
    });
  } catch (error) {
    console.error('Erro ao buscar estatísticas:', error);
    res.status(500).json({ 
      success: false, 
      message: 'Erro ao buscar estatísticas',
      error: error.message 
    });
  }
});

// Deletar dados antigos (opcional)
app.delete('/api/cleanup/:days', async (req, res) => {
  try {
    const { days } = req.params;
    const cutoffDate = new Date(Date.now() - days * 24 * 60 * 60 * 1000);
    
    const resultData = await DeviceData.deleteMany({ timestamp: { $lt: cutoffDate } });
    const resultScreenshots = await Screenshot.deleteMany({ timestamp: { $lt: cutoffDate } });
    
    res.json({ 
      success: true, 
      message: `Dados com mais de ${days} dias foram removidos`,
      deleted: {
        deviceData: resultData.deletedCount,
        screenshots: resultScreenshots.deletedCount
      }
    });
  } catch (error) {
    console.error('Erro ao limpar dados:', error);
    res.status(500).json({ 
      success: false, 
      message: 'Erro ao limpar dados',
      error: error.message 
    });
  }
});

// 404 handler
app.use((req, res) => {
  res.status(404).json({ success: false, message: 'Rota não encontrada' });
});

// Error handler
app.use((err, req, res, next) => {
  console.error('Erro:', err);
  res.status(500).json({ 
    success: false, 
    message: 'Erro interno do servidor',
    error: process.env.NODE_ENV === 'development' ? err.message : undefined
  });
});

// Start server
const PORT = process.env.PORT || 3000;
app.listen(PORT, () => {
  console.log(`🚀 Servidor rodando na porta ${PORT}`);
  console.log(`📊 API disponível em http://localhost:${PORT}/api`);
});
