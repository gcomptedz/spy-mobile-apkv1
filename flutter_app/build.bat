@echo off
REM Script de build para Windows
REM Uso: build.bat [debug|release|release-split]

echo ========================================
echo Spy Monitor - Build Script (Windows)
echo ========================================

REM Verificar se Flutter está instalado
where flutter >nul 2>nul
if %ERRORLEVEL% NEQ 0 (
    echo [ERRO] Flutter não encontrado!
    echo Por favor, instale o Flutter: https://flutter.dev/docs/get-started/install
    exit /b 1
)

echo [OK] Flutter encontrado
flutter --version

REM Navegar para o diretório do Flutter app
cd flutter_app

REM Limpar builds anteriores
echo.
echo [INFO] Limpando builds anteriores...
flutter clean

REM Obter dependências
echo.
echo [INFO] Obtendo dependências...
flutter pub get

REM Analisar código
echo.
echo [INFO] Analisando código...
flutter analyze --no-fatal-infos

REM Tipo de build
set BUILD_TYPE=%1
if "%BUILD_TYPE%"=="" set BUILD_TYPE=release

echo.
if "%BUILD_TYPE%"=="debug" (
    echo [INFO] Compilando APK Debug...
    flutter build apk --debug
    set APK_PATH=build\app\outputs\flutter-apk\app-debug.apk
) else if "%BUILD_TYPE%"=="release" (
    echo [INFO] Compilando APK Release Universal...
    flutter build apk --release
    set APK_PATH=build\app\outputs\flutter-apk\app-release.apk
) else if "%BUILD_TYPE%"=="release-split" (
    echo [INFO] Compilando APK Release Split por ABI...
    flutter build apk --release --split-per-abi
    set APK_PATH=build\app\outputs\flutter-apk\
) else (
    echo [ERRO] Tipo de build inválido: %BUILD_TYPE%
    echo Uso: build.bat [debug^|release^|release-split]
    exit /b 1
)

REM Verificar se o build foi bem-sucedido
if %ERRORLEVEL% EQU 0 (
    echo.
    echo ========================================
    echo [SUCESSO] Build concluído!
    echo ========================================
    echo.
    echo APK gerado em: %APK_PATH%
    dir %APK_PATH% 2>nul
    echo.
    echo Para instalar no dispositivo:
    echo adb install %APK_PATH%
) else (
    echo.
    echo [ERRO] Falha no build!
    exit /b 1
)

pause
