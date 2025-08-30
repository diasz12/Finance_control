@echo off
REM Script para executar testes no Firebase Test Lab (Windows)
REM Autor: Flutter Crash Project
REM Data: %date%

echo 🚀 Iniciando testes no Firebase Test Lab...

REM Verificar se o Firebase CLI está instalado
firebase --version >nul 2>&1
if errorlevel 1 (
    echo ❌ Firebase CLI não encontrado. Instalando...
    npm install -g firebase-tools
)

REM Verificar se está logado no Firebase
firebase projects:list >nul 2>&1
if errorlevel 1 (
    echo ❌ Não está logado no Firebase. Faça login primeiro:
    echo firebase login
    pause
    exit /b 1
)

REM Configurar variáveis
set PROJECT_ID=crash-f0ec4
set APP_ID=com.example.flutter_crash
set TEST_DEVICES=redfin,30,en,portrait;bramble,30,en,portrait

echo 📱 Projeto: %PROJECT_ID%
echo 📱 App ID: %APP_ID%
echo 📱 Dispositivos de teste: %TEST_DEVICES%

REM Limpar builds anteriores
echo 🧹 Limpando builds anteriores...
flutter clean
flutter pub get

REM Construir APK de teste
echo 🔨 Construindo APK de teste...
flutter build apk --debug

REM Construir APK de teste de integração
echo 🔨 Construindo APK de teste de integração...
flutter build apk --debug --target=integration_test/app_test.dart

REM Executar testes no Firebase Test Lab
echo 🧪 Executando testes no Firebase Test Lab...

REM Comando para executar testes no Test Lab
gcloud firebase test android run ^
    --type instrumentation ^
    --app build/app/outputs/apk/debug/app-debug.apk ^
    --test build/app/outputs/apk/debug/app-debug-androidTest.apk ^
    --device model=redfin,version=30,locale=en,orientation=portrait ^
    --device model=bramble,version=30,locale=en,orientation=portrait ^
    --timeout 30m ^
    --results-dir=test-results

echo ✅ Testes concluídos!
echo 📊 Resultados disponíveis em: test-results/
echo 🌐 Visualize os resultados em: https://console.firebase.google.com/project/%PROJECT_ID%/testlab

REM Abrir resultados no navegador
start https://console.firebase.google.com/project/%PROJECT_ID%/testlab

pause 