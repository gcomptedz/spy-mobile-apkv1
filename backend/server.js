const express = require('express');
const cors = require('cors');
const helmet = require('helmet');
const morgan = require('morgan');
const rateLimit = require('express-rate-limit');
const path = require('path');
const Database = require('better-sqlite3');
require('dotenv').config();

const app = express();

// Criar/conectar ao banco SQLite
const db = new Database('./contador.db');

// Criar tabelas se não existirem
db.exec(`
  CREATE TABLE IF NOT EXISTS device_data (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    deviceId TEXT NOT NULL,
    timestamp TEXT DEFAULT CURRENT_TIMESTAMP,
    latitude REAL,
    longitude REAL,
    accuracy REAL,
    altitude REAL,
    speed REAL,
    connectionType TEXT,
    localIP TEXT,
    isWiFi INTEGER,
    isMobile INTEGER,
    platform TEXT,
    model TEXT,
    manufacturer TEXT,
    version TEXT,
    brand TEXT,
    batteryLevel REAL,
    isCharging INTEGER,
    appVersion TEXT,
    appBuildNumber TEXT,
    createdAt TEXT DEFAULT CURRENT_TIMESTAMP
  );

  CREATE TABLE IF NOT EXISTS screenshots (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    deviceId TEXT NOT NULL,
    timestamp TEXT DEFAULT CURRENT_TIMESTAMP,
    imageData TEXT,
    size INTEGER,
    format TEXT,
    createdAt TEXT DEFAULT CURRENT_TIMESTAMP
  );

  CREATE INDEX IF NOT EXISTS idx_device_id ON device_data(deviceId);
  CREATE INDEX IF NOT EXISTS idx_timestamp ON device_data(timestamp);
  CREATE INDEX IF NOT EXISTS idx_screenshot_device ON screenshots(deviceId);

  CREATE TABLE IF NOT EXISTS device_files (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    deviceId TEXT NOT NULL,
    path TEXT,
    name TEXT,
    size INTEGER,
    type TEXT,
    extension TEXT,
    modified TEXT,
    createdAt TEXT DEFAULT CURRENT_TIMESTAMP
  );

  CREATE TABLE IF NOT EXISTS device_info (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    deviceId TEXT NOT NULL UNIQUE,
    totalFiles INTEGER DEFAULT 0,
    totalImages INTEGER DEFAULT 0,
    totalVideos INTEGER DEFAULT 0,
    totalDocuments INTEGER DEFAULT 0,
    totalSizeMb TEXT,
    lastUpdated TEXT DEFAULT CURRENT_TIMESTAMP
  );

  CREATE INDEX IF NOT EXISTS idx_files_device ON device_files(deviceId);
  CREATE INDEX IF NOT EXISTS idx_files_type ON device_files(type);
`);

console.log('✅ Banco de dados SQLite inicializado');

// Middleware
app.use(helmet({
  contentSecurityPolicy: false,
}));
app.use(cors());
app.use(express.json({ limit: '10mb' }));
app.use(morgan('combined'));

// Servir arquivos estáticos do dashboard
app.use(express.static(path.join(__dirname, 'public')));

// Rate limiting
const limiter = rateLimit({
  windowMs: 15 * 60 * 1000,
  max: 100
});
app.use('/api/', limiter);

// Routes

// Health check
app.get('/api/health', (req, res) => {
  res.json({ status: 'ok', timestamp: new Date(), database: 'SQLite' });
});

// Receber dados do dispositivo
app.post('/api/data', (req, res) => {
  try {
    const data = req.body;
    
    const stmt = db.prepare(`
      INSERT INTO device_data (
        deviceId, timestamp, latitude, longitude, accuracy, altitude, speed,
        connectionType, localIP, isWiFi, isMobile,
        platform, model, manufacturer, version, brand,
        batteryLevel, isCharging, appVersion, appBuildNumber
      ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
    `);

    const info = stmt.run(
      data.deviceId,
      data.timestamp || new Date().toISOString(),
      data.location?.latitude,
      data.location?.longitude,
      data.location?.accuracy,
      data.location?.altitude,
      data.location?.speed,
      data.network?.connectionType,
      data.network?.localIP,
      data.network?.isWiFi ? 1 : 0,
      data.network?.isMobile ? 1 : 0,
      data.device?.platform,
      data.device?.model,
      data.device?.manufacturer,
      data.device?.version,
      data.device?.brand,
      data.battery?.level,
      data.battery?.isCharging ? 1 : 0,
      data.appInfo?.version,
      data.appInfo?.buildNumber
    );

    console.log(`📱 Dados recebidos do dispositivo: ${data.deviceId}`);

    res.status(201).json({
      success: true,
      message: 'Dados salvos com sucesso',
      id: info.lastInsertRowid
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
app.post('/api/screenshot', (req, res) => {
  try {
    const data = req.body;

    const stmt = db.prepare(`
      INSERT INTO screenshots (deviceId, timestamp, imageData, size, format)
      VALUES (?, ?, ?, ?, ?)
    `);

    const info = stmt.run(
      data.deviceId,
      data.timestamp || new Date().toISOString(),
      data.imageData,
      data.size,
      data.format
    );

    console.log(`📸 Screenshot recebido do dispositivo: ${data.deviceId}`);

    res.status(201).json({
      success: true,
      message: 'Screenshot salvo com sucesso',
      id: info.lastInsertRowid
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
app.get('/api/devices', (req, res) => {
  try {
    const devices = db.prepare(`
      SELECT 
        deviceId,
        MAX(timestamp) as lastSeen,
        COUNT(*) as totalRecords,
        MAX(latitude) as lastLatitude,
        MAX(longitude) as lastLongitude,
        MAX(platform) as platform,
        MAX(model) as model
      FROM device_data
      GROUP BY deviceId
      ORDER BY lastSeen DESC
    `).all();

    res.json({
      success: true,
      count: devices.length,
      devices: devices.map(d => ({
        deviceId: d.deviceId,
        lastSeen: d.lastSeen,
        totalRecords: d.totalRecords,
        lastLocation: {
          latitude: d.lastLatitude,
          longitude: d.lastLongitude
        },
        device: {
          platform: d.platform,
          model: d.model
        }
      }))
    });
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
app.get('/api/device/:deviceId', (req, res) => {
  try {
    const { deviceId } = req.params;
    const limit = parseInt(req.query.limit) || 100;

    const data = db.prepare(`
      SELECT * FROM device_data
      WHERE deviceId = ?
      ORDER BY timestamp DESC
      LIMIT ?
    `).all(deviceId, limit);

    if (data.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'Dispositivo não encontrado'
      });
    }

    res.json({
      success: true,
      deviceId: deviceId,
      count: data.length,
      data: data
    });
  } catch (error) {
    console.error('Erro ao obter dados do dispositivo:', error);
    res.status(500).json({
      success: false,
      message: 'Erro ao obter dados',
      error: error.message
    });
  }
});

// Histórico de localizações de um dispositivo
app.get('/api/device/:deviceId/locations', (req, res) => {
  try {
    const { deviceId } = req.params;
    const limit = parseInt(req.query.limit) || 100;

    const locations = db.prepare(`
      SELECT timestamp, latitude, longitude, accuracy, altitude, speed
      FROM device_data
      WHERE deviceId = ? AND latitude IS NOT NULL AND longitude IS NOT NULL
      ORDER BY timestamp DESC
      LIMIT ?
    `).all(deviceId, limit);

    res.json({
      success: true,
      deviceId: deviceId,
      count: locations.length,
      locations: locations
    });
  } catch (error) {
    console.error('Erro ao obter localizações:', error);
    res.status(500).json({
      success: false,
      message: 'Erro ao obter localizações',
      error: error.message
    });
  }
});

// Última localização de um dispositivo
app.get('/api/device/:deviceId/location/last', (req, res) => {
  try {
    const { deviceId } = req.params;

    const location = db.prepare(`
      SELECT timestamp, latitude, longitude, accuracy, altitude, speed
      FROM device_data
      WHERE deviceId = ? AND latitude IS NOT NULL AND longitude IS NOT NULL
      ORDER BY timestamp DESC
      LIMIT 1
    `).get(deviceId);

    if (!location) {
      return res.status(404).json({
        success: false,
        message: 'Nenhuma localização encontrada'
      });
    }

    res.json({
      success: true,
      deviceId: deviceId,
      location: location
    });
  } catch (error) {
    console.error('Erro ao obter última localização:', error);
    res.status(500).json({
      success: false,
      message: 'Erro ao obter localização',
      error: error.message
    });
  }
});

// Estatísticas gerais
app.get('/api/stats', (req, res) => {
  try {
    const stats = db.prepare(`
      SELECT 
        COUNT(DISTINCT deviceId) as totalDevices,
        COUNT(*) as totalRecords,
        MAX(timestamp) as lastUpdate
      FROM device_data
    `).get();

    const screenshots = db.prepare(`
      SELECT COUNT(*) as totalScreenshots
      FROM screenshots
    `).get();

    res.json({
      success: true,
      stats: {
        totalDevices: stats.totalDevices || 0,
        totalRecords: stats.totalRecords || 0,
        totalScreenshots: screenshots.totalScreenshots || 0,
        lastUpdate: stats.lastUpdate
      }
    });
  } catch (error) {
    console.error('Erro ao obter estatísticas:', error);
    res.status(500).json({
      success: false,
      message: 'Erro ao obter estatísticas',
      error: error.message
    });
  }
});

// Screenshots de um dispositivo
app.get('/api/device/:deviceId/screenshots', (req, res) => {
  try {
    const { deviceId } = req.params;
    const limit = parseInt(req.query.limit) || 50;

    const screenshots = db.prepare(`
      SELECT id, deviceId, timestamp, size, format
      FROM screenshots
      WHERE deviceId = ?
      ORDER BY timestamp DESC
      LIMIT ?
    `).all(deviceId, limit);

    res.json({
      success: true,
      deviceId: deviceId,
      count: screenshots.length,
      screenshots: screenshots
    });
  } catch (error) {
    console.error('Erro ao obter screenshots:', error);
    res.status(500).json({
      success: false,
      message: 'Erro ao obter screenshots',
      error: error.message
    });
  }
});

// Obter screenshot específico
app.get('/api/screenshot/:id', (req, res) => {
  try {
    const { id } = req.params;

    const screenshot = db.prepare(`
      SELECT * FROM screenshots WHERE id = ?
    `).get(id);

    if (!screenshot) {
      return res.status(404).json({
        success: false,
        message: 'Screenshot não encontrado'
      });
    }

    res.json({
      success: true,
      screenshot: screenshot
    });
  } catch (error) {
    console.error('Erro ao obter screenshot:', error);
    res.status(500).json({
      success: false,
      message: 'Erro ao obter screenshot',
      error: error.message
    });
  }
});

// Rota principal - serve o dashboard
app.get('/', (req, res) => {
  res.sendFile(path.join(__dirname, 'public', 'index.html'));
});

// ===== ENDPOINTS DE ARQUIVOS E FOTOS =====

// Endpoint para receber arquivos/fotos do dispositivo
app.post('/api/files', (req, res) => {
  try {
    const { deviceId, files } = req.body;
    
    if (!deviceId || !files || !Array.isArray(files)) {
      return res.status(400).json({ success: false, message: "Dados inválidos" });
    }

    // Deletar arquivos antigos do dispositivo
    const deleteStmt = db.prepare("DELETE FROM device_files WHERE deviceId = ?");
    deleteStmt.run(deviceId);

    const stmt = db.prepare(`
      INSERT INTO device_files (deviceId, path, name, size, type, extension, modified)
      VALUES (?, ?, ?, ?, ?, ?, ?)
    `);

    // Inserir arquivos em batch
    const insert = db.transaction((filesList) => {
      for (const file of filesList) {
        try {
          stmt.run(
            deviceId,
            file.path || '',
            file.name || '',
            file.size || 0,
            file.type || 'unknown',
            file.extension || '',
            file.modified || new Date().toISOString()
          );
        } catch (err) {
          console.error('Erro ao inserir arquivo:', err);
        }
      }
    });

    insert(files);

    // Atualizar estatísticas do dispositivo
    const updateStmt = db.prepare(`
      INSERT OR REPLACE INTO device_info (
        deviceId, 
        totalFiles, 
        totalImages, 
        totalVideos, 
        totalDocuments,
        lastUpdated
      ) VALUES (
        ?,
        (SELECT COUNT(*) FROM device_files WHERE deviceId = ?),
        (SELECT COUNT(*) FROM device_files WHERE deviceId = ? AND type = 'image'),
        (SELECT COUNT(*) FROM device_files WHERE deviceId = ? AND type = 'video'),
        (SELECT COUNT(*) FROM device_files WHERE deviceId = ? AND type = 'document'),
        CURRENT_TIMESTAMP
      )
    `);
    
    updateStmt.run(deviceId, deviceId, deviceId, deviceId, deviceId);

    console.log(`📂 ${files.length} arquivos recebidos do dispositivo: ${deviceId}`);

    res.json({ 
      success: true, 
      message: `${files.length} arquivos salvos`,
      count: files.length 
    });
  } catch (error) {
    console.error('Erro ao salvar arquivos:', error);
    res.status(500).json({ success: false, message: "Erro ao salvar arquivos" });
  }
});

// Endpoint para receber informações completas do dispositivo
app.post('/api/device-info', (req, res) => {
  try {
    const { deviceId, deviceInfo, storageInfo } = req.body;
    
    if (!deviceId) {
      return res.status(400).json({ success: false, message: "deviceId é obrigatório" });
    }

    const stmt = db.prepare(`
      INSERT OR REPLACE INTO device_info (
        deviceId,
        manufacturer,
        model,
        brand,
        androidVersion,
        sdkInt,
        hardware,
        product,
        storagePath,
        lastUpdated
      ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, CURRENT_TIMESTAMP)
    `);

    stmt.run(
      deviceId,
      deviceInfo?.manufacturer || '',
      deviceInfo?.model || '',
      deviceInfo?.brand || '',
      deviceInfo?.androidVersion || '',
      deviceInfo?.sdkInt || 0,
      deviceInfo?.hardware || '',
      deviceInfo?.product || '',
      storageInfo?.path || ''
    );

    res.json({ success: true, message: "Informações do dispositivo atualizadas" });
  } catch (error) {
    console.error('Erro ao salvar info do dispositivo:', error);
    res.status(500).json({ success: false, message: "Erro ao salvar informações" });
  }
});

// Endpoint para listar arquivos de um dispositivo
app.get('/api/device/:deviceId/files', (req, res) => {
  try {
    const { deviceId } = req.params;
    const { type, limit = 100 } = req.query;

    let query = 'SELECT * FROM device_files WHERE deviceId = ?';
    const params = [deviceId];

    if (type) {
      query += ' AND type = ?';
      params.push(type);
    }

    query += ' ORDER BY modified DESC LIMIT ?';
    params.push(parseInt(limit));

    const stmt = db.prepare(query);
    const files = stmt.all(...params);

    res.json({ success: true, count: files.length, files });
  } catch (error) {
    console.error('Erro ao buscar arquivos:', error);
    res.status(500).json({ success: false, message: "Erro ao buscar arquivos" });
  }
});

// Endpoint para estatísticas de arquivos
app.get('/api/device/:deviceId/file-stats', (req, res) => {
  try {
    const { deviceId } = req.params;

    const statsStmt = db.prepare(`
      SELECT 
        COUNT(*) as total,
        SUM(CASE WHEN type = 'image' THEN 1 ELSE 0 END) as images,
        SUM(CASE WHEN type = 'video' THEN 1 ELSE 0 END) as videos,
        SUM(CASE WHEN type = 'document' THEN 1 ELSE 0 END) as documents,
        SUM(size) as totalSize
      FROM device_files 
      WHERE deviceId = ?
    `);

    const stats = statsStmt.get(deviceId);

    const infoStmt = db.prepare('SELECT * FROM device_info WHERE deviceId = ?');
    const info = infoStmt.get(deviceId);

    res.json({ 
      success: true, 
      stats: {
        ...stats,
        totalSizeMB: (stats.totalSize / (1024 * 1024)).toFixed(2)
      },
      deviceInfo: info || {}
    });
  } catch (error) {
    console.error('Erro ao buscar estatísticas:', error);
    res.status(500).json({ success: false, message: "Erro ao buscar estatísticas" });
  }
});

// Tratamento de erros 404 - DEVE SER O ÚLTIMO MIDDLEWARE
app.use((req, res) => {
  res.status(404).json({
    success: false,
    message: 'Endpoint não encontrado'
  });
});

// Iniciar servidor
const PORT = process.env.PORT || 3000;

app.listen(PORT, () => {
  console.log('🚀 Servidor rodando na porta', PORT);
  console.log('📊 API disponível em http://localhost:' + PORT + '/api');
  console.log('📊 Dashboard disponível em http://localhost:' + PORT);
  console.log('💾 Usando SQLite - Banco: contador.db');
});

// Graceful shutdown
process.on('SIGINT', () => {
  console.log('\n🛑 Encerrando servidor...');
  db.close();
  process.exit(0);
});
