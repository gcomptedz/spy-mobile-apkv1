#!/bin/bash

# Script de build automático para Spy Monitor Flutter App
# Uso: ./build.sh [debug|release|release-split]

set -e

echo "🚀 Spy Monitor - Build Script"
echo "================================"

# Cores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Verificar se Flutter está instalado
if ! command -v flutter &> /dev/null; then
    echo -e "${RED}❌ Flutter não encontrado!${NC}"
    echo "Por favor, instale o Flutter: https://flutter.dev/docs/get-started/install"
    exit 1
fi

echo -e "${GREEN}✅ Flutter encontrado${NC}"
flutter --version

# Navegar para o diretório do Flutter app
cd flutter_app

# Limpar builds anteriores
echo -e "${YELLOW}🧹 Limpando builds anteriores...${NC}"
flutter clean

# Obter dependências
echo -e "${YELLOW}📦 Obtendo dependências...${NC}"
flutter pub get

# Analisar código
echo -e "${YELLOW}🔍 Analisando código...${NC}"
flutter analyze --no-fatal-infos

# Tipo de build
BUILD_TYPE=${1:-release}

case $BUILD_TYPE in
    debug)
        echo -e "${YELLOW}🔨 Compilando APK Debug...${NC}"
        flutter build apk --debug
        APK_PATH="build/app/outputs/flutter-apk/app-debug.apk"
        ;;
    release)
        echo -e "${YELLOW}🔨 Compilando APK Release Universal...${NC}"
        flutter build apk --release
        APK_PATH="build/app/outputs/flutter-apk/app-release.apk"
        ;;
    release-split)
        echo -e "${YELLOW}🔨 Compilando APK Release Split por ABI...${NC}"
        flutter build apk --release --split-per-abi
        APK_PATH="build/app/outputs/flutter-apk/"
        ;;
    *)
        echo -e "${RED}❌ Tipo de build inválido: $BUILD_TYPE${NC}"
        echo "Uso: ./build.sh [debug|release|release-split]"
        exit 1
        ;;
esac

# Verificar se o build foi bem-sucedido
if [ $? -eq 0 ]; then
    echo -e "${GREEN}================================${NC}"
    echo -e "${GREEN}✅ Build concluído com sucesso!${NC}"
    echo -e "${GREEN}================================${NC}"
    echo ""
    echo -e "📦 APK gerado em:"
    
    if [ "$BUILD_TYPE" = "release-split" ]; then
        echo -e "${GREEN}$APK_PATH${NC}"
        ls -lh build/app/outputs/flutter-apk/*.apk
    else
        echo -e "${GREEN}$APK_PATH${NC}"
        ls -lh $APK_PATH
    fi
    
    echo ""
    echo -e "📱 Para instalar no dispositivo:"
    echo -e "${YELLOW}adb install $APK_PATH${NC}"
else
    echo -e "${RED}❌ Falha no build!${NC}"
    exit 1
fi
