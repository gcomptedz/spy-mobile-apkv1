// Endpoint para receber lista de arquivos do dispositivo
app.post('/api/files', (req, res) => {
  try {
    const { deviceId, files } = req.body;

    if (!deviceId || !files || !Array.isArray(files)) {
      return res.status(400).json({ success: false, message: 'deviceId e files (array) são obrigatórios' });
    }

    // Limpar arquivos antigos do dispositivo
    const deleteStmt = db.prepare('DELETE FROM device_files WHERE deviceId = ?');
    deleteStmt.run(deviceId);

    // Inserir novos arquivos
    const insertStmt = db.prepare(`
      INSERT INTO device_files (deviceId, path, name, size, type, extension, modified)
      VALUES (?, ?, ?, ?, ?, ?, ?)
    `);

    let inserted = 0;
    for (const file of files) {
      try {
        insertStmt.run(
          deviceId,
          file.path,
          file.name,
          file.size || 0,
          file.type,
          file.extension,
          file.modified
        );
        inserted++;
      } catch (err) {
        console.error('Erro ao inserir arquivo:', err.message);
      }
    }

    res.json({
      success: true,
      message: `${inserted} arquivos registrados`,
      count: inserted
    });
  } catch (error) {
    console.error('Erro ao processar arquivos:', error);
    res.status(500).json({ success: false, message: 'Erro ao processar arquivos' });
  }
});

// Endpoint para receber informações gerais do dispositivo
app.post('/api/device-info', (req, res) => {
  try {
    const { deviceId, ...info } = req.body;

    if (!deviceId) {
      return res.status(400).json({ success: false, message: 'deviceId é obrigatório' });
    }

    const stmt = db.prepare(`
      INSERT OR REPLACE INTO device_info 
      (deviceId, totalFiles, totalImages, totalVideos, totalDocuments, totalSizeMb, lastUpdated)
      VALUES (?, ?, ?, ?, ?, ?, datetime('now'))
    `);

    stmt.run(
      deviceId,
      info.total_files || 0,
      info.total_images || 0,
      info.total_videos || 0,
      info.total_documents || 0,
      info.total_size_mb || '0'
    );

    res.json({
      success: true,
      message: 'Informações do dispositivo atualizadas'
    });
  } catch (error) {
    console.error('Erro ao atualizar informações do dispositivo:', error);
    res.status(500).json({ success: false, message: 'Erro ao atualizar informações' });
  }
});

// Endpoint para obter arquivos de um dispositivo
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

    res.json({
      success: true,
      deviceId,
      count: files.length,
      files
    });
  } catch (error) {
    console.error('Erro ao buscar arquivos:', error);
    res.status(500).json({ success: false, message: 'Erro ao buscar arquivos' });
  }
});

// Endpoint para obter informações detalhadas do dispositivo
app.get('/api/device/:deviceId/info', (req, res) => {
  try {
    const { deviceId } = req.params;

    const stmt = db.prepare('SELECT * FROM device_info WHERE deviceId = ?');
    const info = stmt.get(deviceId);

    if (!info) {
      return res.status(404).json({ success: false, message: 'Informações não encontradas' });
    }

    res.json({
      success: true,
      info
    });
  } catch (error) {
    console.error('Erro ao buscar informações:', error);
    res.status(500).json({ success: false, message: 'Erro ao buscar informações' });
  }
});
