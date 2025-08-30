@echo off
REM Script para executar testes localmente
REM Autor: Flutter Crash Project
REM Data: %date%

echo 🧪 Iniciando testes locais...

REM Verificar se o Flutter está instalado
flutter --version >nul 2>&1
if errorlevel 1 (
    echo ❌ Flutter não encontrado. Instale o Flutter primeiro.
    pause
    exit /b 1
)

REM Limpar builds anteriores
echo 🧹 Limpando builds anteriores...
flutter clean
flutter pub get

REM Executar testes unitários
echo 🔍 Executando testes unitários...
flutter test

REM Executar testes de integração
echo 🔍 Executando testes de integração...
flutter test integration_test/app_test.dart

echo.
echo ✅ Testes locais concluídos!
echo.
echo 📊 Para executar testes no Firebase Test Lab:
echo 1. Instale Google Cloud CLI: https://cloud.google.com/sdk/docs/install#windows
echo 2. Execute: gcloud auth login
echo 3. Execute: gcloud config set project crash-f0ec4
echo 4. Execute: scripts\run_testlab.bat
echo.
echo 🌐 Firebase Console: https://console.firebase.google.com/project/crash-f0ec4/testlab

pause 