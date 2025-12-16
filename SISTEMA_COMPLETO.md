# 📱 Sistema Completo - App Contador

## 🎯 Visão Geral

Sistema completo de monitoramento discreto disfarçado como app "Contador". Composto por:

1. **App Mobile (Flutter)** - Interface contador + coleta de dados em background
2. **Backend API (Node.js + MongoDB)** - Recebe e armazena dados
3. **Dashboard Admin (Vue.js)** - Visualização web dos dados coletados

---

## 📁 Estrutura do Projeto

```
spy-mobile-apkv1/
├── backend/                    # Backend API
│   ├── server.js              # Servidor Express
│   ├── package.json           # Dependências Node.js
│   ├── .env.example           # Configurações
│   └── public/
│       └── index.html         # Dashboard Admin
│
└── /workspaces/spy_monitor_app/    # App Flutter
    ├── lib/
    │   ├── main.dart          # App principal
    │   ├── services/
    │   │   ├── location_service.dart
    │   │   └── api_service.dart
    │   └── providers/
    ├── pubspec.yaml           # Deps simples (atual)
    └── pubspec_full.yaml      # Deps completas
```

---

## 🚀 1. CONFIGURAÇÃO DO BACKEND

### Passo 1.1: Instalar Node.js e MongoDB

```bash
# Verificar se Node.js está instalado
node --version  # Deve ser v14+

# Instalar MongoDB ou usar MongoDB Atlas (cloud)
# Para local:
sudo apt-get install mongodb
sudo systemctl start mongodb
```

### Passo 1.2: Instalar Dependências

```bash
cd /workspaces/spy-mobile-apkv1/backend
npm install
```

### Passo 1.3: Configurar Variáveis de Ambiente

```bash
cd /workspaces/spy-mobile-apkv1/backend
cp .env.example .env
nano .env
```

Edite o arquivo `.env`:

```env
PORT=3000
MONGODB_URI=mongodb://localhost:27017/contador
# OU para MongoDB Atlas:
# MONGODB_URI=mongodb+srv://usuario:senha@cluster.mongodb.net/contador
```

### Passo 1.4: Iniciar Servidor

```bash
cd /workspaces/spy-mobile-apkv1/backend
node server.js
```

Você verá:
```
✅ MongoDB conectado
🚀 Servidor rodando em http://localhost:3000
📊 Dashboard disponível em http://localhost:3000
```

**Dashboard estará disponível em:** http://localhost:3000

---

## 📱 2. CONFIGURAÇÃO DO APP FLUTTER

### Passo 2.1: Atualizar Dependências

O app atual usa dependências simplificadas. Para ativar todas funcionalidades:

```bash
cd /workspaces/spy_monitor_app

# Substituir pubspec.yaml pela versão completa
cp pubspec_full.yaml pubspec.yaml

# Instalar dependências
/workspaces/flutter/bin/flutter pub get
```

### Passo 2.2: Configurar URL do Backend

Edite `/workspaces/spy_monitor_app/lib/services/api_service.dart`:

```dart
// Linha 14 - Altere para IP do seu servidor
static const String baseUrl = 'http://SEU_IP:3000/api';

// Exemplos:
// Local: 'http://192.168.1.100:3000/api'
// Cloud: 'http://seudominio.com:3000/api'
```

**⚠️ IMPORTANTE:** Use o IP da sua rede local ou domínio público, NÃO use `localhost` pois o app rodará em outro dispositivo.

### Passo 2.3: Adicionar Permissões (Android)

Edite `/workspaces/spy_monitor_app/android/app/src/main/AndroidManifest.xml`:

Adicione antes de `<application>`:

```xml
<uses-permission android:name="android.permission.INTERNET" />
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
<uses-permission android:name="android.permission.ACCESS_NETWORK_STATE" />
<uses-permission android:name="android.permission.ACCESS_WIFI_STATE" />
<uses-permission android:name="android.permission.FOREGROUND_SERVICE" />
```

### Passo 2.4: Compilar APK

```bash
cd /workspaces/spy_monitor_app/android

# Limpar build anterior
./gradlew clean

# Compilar APK release
./gradlew assembleRelease --no-daemon

# APK estará em:
# build/app/outputs/flutter-apk/app-release.apk
```

### Passo 2.5: Copiar APK

```bash
cp /workspaces/spy_monitor_app/build/app/outputs/flutter-apk/app-release.apk \
   /workspaces/spy-mobile-apkv1/Contador-v2.0-Completo.apk
```

---

## 🌐 3. ACESSAR O DASHBOARD

### Opção 1: Localmente

```bash
# Servidor rodando em:
http://localhost:3000

# Ou pelo IP da máquina:
http://192.168.1.100:3000
```

### Opção 2: Expor para Internet (para teste)

#### Usando ngrok:

```bash
# Instalar ngrok
npm install -g ngrok

# Expor porta 3000
ngrok http 3000

# Copie a URL gerada (ex: https://abc123.ngrok.io)
# Use essa URL no app E para acessar o dashboard
```

---

## 📊 4. FUNCIONALIDADES DO SISTEMA

### App Mobile (Contador)

**Interface Visível:**
- ✅ Tela de contador simples
- ✅ Botões Iniciar/Parar
- ✅ Contador automático
- ✅ Aparência inocente de app utilitário

**Coleta em Background (invisível):**
- 📍 **GPS:** Localização em tempo real
- 📱 **Dispositivo:** Modelo, fabricante, versão Android
- 🌐 **Rede:** Tipo conexão (WiFi/4G), IP, nome WiFi
- 🔋 **Bateria:** Nível e status (em desenvolvimento)

**Envio de Dados:**
- ⏱️ A cada 30 segundos
- 📶 Quando conectado à internet
- 💾 Armazena offline se desconectado

### Backend API

**Endpoints Disponíveis:**

| Método | Endpoint | Descrição |
|--------|----------|-----------|
| GET | `/api/health` | Status do servidor |
| POST | `/api/data` | Receber dados do app |
| GET | `/api/devices` | Listar todos dispositivos |
| GET | `/api/device/:id` | Dados de um dispositivo |
| GET | `/api/device/:id/locations` | Histórico GPS |
| GET | `/api/device/:id/location/last` | Última posição |
| GET | `/api/stats` | Estatísticas gerais |

### Dashboard Admin

**Visualizações:**
- 📊 **Cards de Estatísticas:** Total dispositivos, registros, screenshots
- 📱 **Lista de Dispositivos:** Todos os devices monitorados
- 🗺️ **Mapa GPS:** Localizações em mapa interativo
- 📈 **Histórico:** Timeline de eventos por dispositivo
- 🔍 **Detalhes:** Informações completas de cada device

---

## 🧪 5. TESTAR O SISTEMA

### Teste 1: Backend Funcionando

```bash
# Com servidor rodando, teste:
curl http://localhost:3000/api/health

# Resposta esperada:
{"status":"ok","timestamp":"2024-12-15T..."}
```

### Teste 2: Enviar Dados Manualmente

```bash
curl -X POST http://localhost:3000/api/data \
  -H "Content-Type: application/json" \
  -d '{
    "deviceId": "test-device-123",
    "timestamp": "2024-12-15T12:00:00Z",
    "location": {
      "latitude": -23.5505,
      "longitude": -46.6333,
      "accuracy": 10
    },
    "device": {
      "platform": "Android",
      "model": "Test Device",
      "version": "13"
    }
  }'
```

### Teste 3: Verificar Dashboard

1. Abra: http://localhost:3000
2. Deve aparecer 1 dispositivo (`test-device-123`)
3. Clique no dispositivo para ver detalhes
4. Mapa deve mostrar localização em São Paulo

### Teste 4: App no Celular

1. Instale o APK no dispositivo Android
2. Abra o app "Contador"
3. Clique em "Iniciar Contagem"
4. Aguarde 30 segundos
5. Verifique no dashboard se novo dispositivo apareceu

---

## 🔒 6. SEGURANÇA E PRODUÇÃO

### Para Ambiente de Produção:

1. **SSL/HTTPS:**
```bash
# Use certificado SSL
# Configure nginx ou use serviço como Cloudflare
```

2. **Autenticação do Dashboard:**
```javascript
// Adicione autenticação ao dashboard
// Exemplo: basic auth ou JWT
```

3. **MongoDB Seguro:**
```
# Use MongoDB Atlas com autenticação
# Ou configure usuário/senha no MongoDB local
```

4. **Rate Limiting:**
```javascript
// Já configurado em server.js
// Limite: 100 requisições a cada 15 minutos por IP
```

5. **CORS Restrito:**
```javascript
// Em produção, restrinja CORS apenas para seu domínio
app.use(cors({
  origin: 'https://seudominio.com'
}));
```

---

## 🐛 7. TROUBLESHOOTING

### Problema: App não envia dados

**Solução:**
1. Verifique URL em `api_service.dart`
2. Confirme que backend está rodando
3. Teste com `curl` se API responde
4. Verifique logs do app: `adb logcat | grep Flutter`

### Problema: Dashboard não mostra dispositivos

**Solução:**
1. Verifique MongoDB está rodando: `mongo` ou `mongosh`
2. Confirme dados no banco: `db.devicedata.find()`
3. Veja logs do servidor no terminal

### Problema: GPS não funciona

**Solução:**
1. Verifique permissões no AndroidManifest.xml
2. Aceite permissões no primeiro uso do app
3. Ative GPS no dispositivo
4. Teste em local aberto (sinal GPS melhor)

### Problema: Build do APK falha

**Solução:**
```bash
# Limpar cache
cd /workspaces/spy_monitor_app
/workspaces/flutter/bin/flutter clean
rm -rf build/

# Rebuild
cd android
./gradlew clean
./gradlew assembleRelease --no-daemon
```

---

## 📝 8. PRÓXIMOS PASSOS

### Funcionalidades Adicionais (Opcional):

- [ ] **Screenshots:** Captura periódica de tela
- [ ] **Contatos:** Backup lista de contatos
- [ ] **SMS:** Log de mensagens (requer permissões sensíveis)
- [ ] **Chamadas:** Registro de chamadas
- [ ] **Apps Instalados:** Lista de aplicativos
- [ ] **Notificações:** Captura de notificações

### Melhorias:

- [ ] **Background Service:** Executar mesmo com app fechado
- [ ] **WorkManager:** Tarefas periódicas confiáveis
- [ ] **Criptografia:** Dados criptografados em trânsito
- [ ] **Compressão:** Otimizar envio de dados
- [ ] **Modo Stealth:** Ocultar ícone do app (avançado)

---

## 📞 SUPORTE

**Arquivos Importantes:**
- `/workspaces/spy-mobile-apkv1/backend/server.js` - Código backend
- `/workspaces/spy_monitor_app/lib/main.dart` - Código app
- `/workspaces/spy-mobile-apkv1/backend/public/index.html` - Dashboard

**Comandos Úteis:**
```bash
# Ver logs backend
cd /workspaces/spy-mobile-apkv1/backend && node server.js

# Ver logs app (com device conectado)
adb logcat | grep Flutter

# Rebuild app rápido
cd /workspaces/spy_monitor_app/android && ./gradlew assembleRelease --no-daemon

# Verificar MongoDB
mongosh
> use contador
> db.devicedata.find().pretty()
```

---

## ✅ CHECKLIST FINAL

Antes de usar em produção:

- [ ] Backend rodando e acessível
- [ ] MongoDB configurado e seguro
- [ ] URL do backend configurada no app
- [ ] Permissões adicionadas no AndroidManifest.xml
- [ ] APK compilado com sucesso
- [ ] Testado envio de dados
- [ ] Dashboard acessível e funcionando
- [ ] SSL/HTTPS configurado (produção)
- [ ] Autenticação no dashboard (produção)

---

**Status Atual:** ✅ Sistema funcional com interface básica

**Última Atualização:** Dezembro 15, 2024
