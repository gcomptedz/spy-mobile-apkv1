#!/bin/bash

echo "🚀 Instalando Backend do Sistema Contador..."
echo ""

# Cores
GREEN='\033[0;32m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Verificar Node.js
echo "📦 Verificando Node.js..."
if ! command -v node &> /dev/null; then
    echo -e "${RED}❌ Node.js não encontrado!${NC}"
    echo "Instalando Node.js..."
    curl -fsSL https://deb.nodesource.com/setup_18.x | sudo -E bash -
    sudo apt-get install -y nodejs
else
    echo -e "${GREEN}✅ Node.js $(node --version) encontrado${NC}"
fi

# Verificar npm
if ! command -v npm &> /dev/null; then
    echo -e "${RED}❌ npm não encontrado!${NC}"
    exit 1
else
    echo -e "${GREEN}✅ npm $(npm --version) encontrado${NC}"
fi

# Ir para diretório do backend
cd /workspaces/spy-mobile-apkv1/backend || exit 1

# Instalar dependências
echo ""
echo "📦 Instalando dependências..."
npm install

if [ $? -eq 0 ]; then
    echo -e "${GREEN}✅ Dependências instaladas com sucesso!${NC}"
else
    echo -e "${RED}❌ Erro ao instalar dependências${NC}"
    exit 1
fi

# Configurar .env se não existir
if [ ! -f .env ]; then
    echo ""
    echo "⚙️  Criando arquivo .env..."
    cat > .env << 'EOL'
PORT=3000
MONGODB_URI=mongodb://localhost:27017/contador
NODE_ENV=development
EOL
    echo -e "${GREEN}✅ Arquivo .env criado${NC}"
fi

# Verificar MongoDB
echo ""
echo "🗄️  Verificando MongoDB..."
if command -v mongod &> /dev/null; then
    echo -e "${GREEN}✅ MongoDB instalado${NC}"
    
    # Tentar iniciar MongoDB se não estiver rodando
    if ! pgrep -x "mongod" > /dev/null; then
        echo "Iniciando MongoDB..."
        sudo systemctl start mongodb 2>/dev/null || sudo service mongodb start 2>/dev/null
        sleep 2
    fi
else
    echo -e "${RED}⚠️  MongoDB não encontrado localmente${NC}"
    echo "Você pode:"
    echo "  1. Instalar MongoDB localmente:"
    echo "     sudo apt-get install mongodb"
    echo ""
    echo "  2. Usar MongoDB Atlas (cloud - RECOMENDADO):"
    echo "     - Acesse: https://www.mongodb.com/cloud/atlas"
    echo "     - Crie conta grátis"
    echo "     - Crie cluster"
    echo "     - Obtenha string de conexão"
    echo "     - Adicione em .env: MONGODB_URI=sua_string"
    echo ""
fi

echo ""
echo -e "${GREEN}✅ Instalação concluída!${NC}"
echo ""
echo "📝 Próximos passos:"
echo ""
echo "1. Se usar MongoDB Atlas, edite o arquivo .env:"
echo "   nano /workspaces/spy-mobile-apkv1/backend/.env"
echo ""
echo "2. Iniciar servidor:"
echo "   cd /workspaces/spy-mobile-apkv1/backend"
echo "   node server.js"
echo ""
echo "3. Acessar dashboard:"
echo "   http://localhost:3000"
echo ""
echo "4. Configurar URL no app Flutter:"
echo "   Edite: /workspaces/spy_monitor_app/lib/services/api_service.dart"
echo "   Linha 14: static const String baseUrl = 'http://SEU_IP:3000/api';"
echo ""

# Verificar porta 3000
if lsof -Pi :3000 -sTCP:LISTEN -t >/dev/null 2>&1 ; then
    echo -e "${RED}⚠️  ATENÇÃO: Porta 3000 já está em uso!${NC}"
    echo "Execute: lsof -i :3000 para ver o processo"
    echo ""
fi

echo "Para mais informações, consulte:"
echo "  📖 /workspaces/spy-mobile-apkv1/SISTEMA_COMPLETO.md"
echo ""
