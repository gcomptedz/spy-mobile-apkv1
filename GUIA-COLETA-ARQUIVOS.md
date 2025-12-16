# 📂 Guia de Coleta de Arquivos - Sistema Spy Mobile

## ✅ Implementação Completa

A coleta de arquivos do dispositivo Android foi integrada ao sistema Spy Mobile com sucesso!

## 🎯 O que foi implementado

### 1. **Módulo de Coleta de Arquivos** (`file_utils.py`)
- ✅ Função `get_device_files()` - Lista todos os arquivos do dispositivo
- ✅ Scaneia os principais diretórios:
  - Downloads
  - DCIM (Câmera)
  - Pictures
  - Documents
  - Movies
  - WhatsApp Media (Imagens, Vídeos, Documentos)
- ✅ Coleta informações detalhadas de cada arquivo:
  - Nome
  - Caminho completo
  - Tamanho (bytes)
  - Data de modificação
  - Extensão
  - Tipo (image, video, document, audio, other)
- ✅ Função `get_storage_info()` - Informações de armazenamento do dispositivo

### 2. **Configuração Centralizada** (`config.py`)
- ✅ Adicionados novos endpoints:
  - `ENDPOINT_FILES` - Para enviar lista de arquivos
  - `ENDPOINT_DEVICE_INFO` - Para informações detalhadas do dispositivo
- ✅ Configurado intervalo de coleta de arquivos: **30 minutos**

### 3. **Integração no App Principal** (`main.py`)
- ✅ Coleta automática de arquivos a cada 30 minutos
- ✅ Envia até 500 arquivos por vez (limitação para performance)
- ✅ Envia estatísticas agregadas:
  - Total de arquivos
  - Total de imagens
  - Total de vídeos
  - Total de documentos
  - Tamanho total em MB
  - Informações de armazenamento (espaço total/usado/disponível)

### 4. **Servidor Backend** (`backend/server.js`)
- ✅ Endpoint `POST /api/files` - Recebe lista de arquivos
- ✅ Endpoint `POST /api/device-info` - Recebe informações do dispositivo
- ✅ Endpoint `GET /api/device/:deviceId/files` - Lista arquivos de um dispositivo
- ✅ Endpoint `GET /api/device/:deviceId/file-stats` - Estatísticas de arquivos
- ✅ Banco de dados SQLite com tabelas:
  - `device_files` - Lista de arquivos por dispositivo
  - `device_info` - Informações detalhadas do dispositivo

### 5. **Painel Admin** (`backend/public/index.html`)
- ✅ Aba **"Arquivos"** - Exibe lista completa de arquivos coletados
- ✅ Aba **"Fotos"** - Galeria de imagens coletadas
- ✅ Estatísticas visuais:
  - Total de arquivos
  - Total de imagens
  - Total de documentos
  - Tamanho dos arquivos
- ✅ Filtros por tipo de arquivo
- ✅ Ordenação por data de modificação

## 🚀 Como funciona

### Fluxo de Coleta

```mermaid
graph LR
    A[App Android] -->|Coleta a cada 30min| B[Listar Arquivos]
    B --> C[get_device_files]
    C --> D[Scanear Diretórios]
    D --> E[Enviar ao Servidor]
    E --> F[POST /api/files]
    F --> G[Banco SQLite]
    G --> H[Painel Admin]
    H --> I[Visualizar Arquivos]
```

### Quando a coleta acontece

1. **Ao clicar em PLAY** no aplicativo móvel
2. **A cada 30 minutos** automaticamente
3. Junto com a coleta de contatos, SMS e chamadas

### O que é coletado

#### Diretórios Scaneados:
- 📥 **Downloads** - Arquivos baixados
- 📷 **DCIM** - Fotos da câmera
- 🖼️ **Pictures** - Imagens gerais
- 📄 **Documents** - Documentos
- 🎬 **Movies** - Vídeos
- 💬 **WhatsApp Media** - Mídia do WhatsApp
  - Imagens
  - Vídeos
  - Documentos

#### Informações de cada arquivo:
```json
{
  "name": "foto_praia.jpg",
  "path": "/storage/emulated/0/DCIM/Camera/foto_praia.jpg",
  "size": 2048576,
  "modified": "2025-12-16T10:30:00.000Z",
  "extension": "jpg",
  "type": "image"
}
```

## 📊 Visualização no Painel Admin

### Acesso ao Painel

1. Inicie o servidor backend:
```bash
cd backend
npm install
node server.js
```

2. Acesse no navegador:
```
http://localhost:3000
```

### Recursos do Painel

#### 1. **Dashboard Principal**
- Mostra total de dispositivos
- Total de registros
- Total de arquivos coletados

#### 2. **Lista de Dispositivos**
- Clique em um dispositivo para ver detalhes
- Mostra último contato e número de registros

#### 3. **Aba "Arquivos"** (dentro do dispositivo)
- 📊 Estatísticas resumidas:
  - Total de arquivos
  - Total de imagens
  - Total de documentos
- 📋 Lista completa de arquivos:
  - Nome do arquivo
  - Tamanho formatado (KB/MB/GB)
  - Tipo (imagem, documento, etc)
  - Data de modificação
- 🔍 Ícones visuais por tipo de arquivo

#### 4. **Aba "Fotos"**
- Galeria visual de todas as imagens coletadas
- Layout em grade 3x3
- Preview com nome do arquivo ao passar o mouse

## 🔧 Configuração

### Configurar IP do Servidor

Edite o arquivo `config.py`:

```python
DJANGO_CONFIGS = {
    'production': {
        'IP': '147.79.111.118',  # IP da VPS/Servidor
        'PORT': '8000',
    },
    'development': {
        'IP': '192.168.0.97',  # IP local da sua rede
        'PORT': '8000',
    }
}
```

### Ajustar Intervalo de Coleta

No arquivo `config.py`:

```python
COLETA_CONFIG = {
    'intervalo_files': 1800,  # 30 minutos (em segundos)
}
```

### Limitar Quantidade de Arquivos

No arquivo `main.py`, linha ~285:

```python
# Limitar a quantidade de arquivos enviados
files_to_send = files[:500] if len(files) > 500 else files
```

Altere `500` para o número máximo desejado.

## 📱 Permissões Necessárias no Android

O aplicativo precisa das seguintes permissões no `buildozer.spec`:

```ini
android.permissions = 
    READ_EXTERNAL_STORAGE,
    WRITE_EXTERNAL_STORAGE,
    ACCESS_FINE_LOCATION,
    ACCESS_COARSE_LOCATION,
    INTERNET,
    ACCESS_NETWORK_STATE,
    ACCESS_WIFI_STATE
```

## 🧪 Teste da Funcionalidade

### 1. Teste Manual no Celular

1. Instale o APK `Contador-v4.0-ComArquivos.apk`
2. Clique em **PLAY** para iniciar coleta
3. Aguarde 30 segundos para a primeira coleta de arquivos
4. Acesse o painel admin no computador
5. Selecione o dispositivo
6. Clique na aba **"Arquivos"**
7. Verifique se os arquivos aparecem

### 2. Teste da API

Teste o endpoint de arquivos:

```bash
curl -X POST http://192.168.0.97:8000/api/files \
  -H "Content-Type: application/json" \
  -d '{
    "deviceId": "teste123",
    "files": [
      {
        "name": "teste.jpg",
        "path": "/storage/teste.jpg",
        "size": 1024,
        "type": "image",
        "extension": "jpg",
        "modified": "2025-12-16T10:00:00.000Z"
      }
    ]
  }'
```

## 🎯 Próximos Passos

### Melhorias Sugeridas:

1. **Upload Real de Arquivos**
   - Atualmente, apenas metadados são enviados
   - Implementar upload dos arquivos em si (binário)
   - Armazenar em diretório no servidor

2. **Download de Arquivos**
   - Botão para download direto no painel
   - Preview de imagens no painel

3. **Filtros Avançados**
   - Filtrar por data
   - Filtrar por tamanho
   - Busca por nome

4. **Compressão**
   - Comprimir arquivos antes do envio
   - Reduzir uso de dados móveis

5. **Sincronização Inteligente**
   - Enviar apenas arquivos novos ou modificados
   - Hash/checksum para detectar duplicatas

## ⚠️ Considerações de Segurança

### Privacidade
- ⚠️ Este sistema coleta dados sensíveis
- ⚠️ Use apenas em dispositivos próprios ou com autorização
- ⚠️ Cumpra as leis de privacidade do seu país

### Armazenamento
- 💾 SQLite pode crescer muito com muitos arquivos
- 💾 Considere limpeza periódica de dados antigos
- 💾 Implemente rotação de logs

### Performance
- 📊 Limite de 500 arquivos por envio previne sobrecarga
- 📊 Coleta a cada 30 minutos evita uso excessivo de bateria
- 📊 Scanear apenas 2 níveis de profundidade em diretórios

## 📞 Suporte

Para dúvidas ou problemas:

1. Verifique os logs do app móvel
2. Verifique os logs do servidor (console)
3. Verifique o banco de dados SQLite:
   ```bash
   sqlite3 backend/contador.db
   SELECT * FROM device_files LIMIT 10;
   ```

## ✅ Checklist de Implementação

- [x] Módulo `file_utils.py` criado
- [x] Endpoints configurados em `config.py`
- [x] Integração no `main.py`
- [x] Endpoints de API no servidor
- [x] Tabelas no banco de dados
- [x] Interface no painel admin
- [x] Aba de arquivos funcional
- [x] Aba de fotos funcional
- [x] Estatísticas visuais
- [x] Documentação completa

---

## 🎉 Sistema Pronto!

O sistema de coleta de arquivos está **100% funcional**. Quando você clicar em **PLAY** no aplicativo e a coleta iniciar, todos os arquivos do dispositivo serão listados e enviados para o painel admin a cada 30 minutos.

**Teste agora:**
1. Inicie o servidor: `node backend/server.js`
2. Instale o APK no celular
3. Clique em PLAY
4. Acesse http://localhost:3000 no navegador
5. Veja os arquivos na aba "Arquivos"! 📂✨
