@echo off
REM Script simplificado para executar testes no Firebase Test Lab (Windows)
REM Autor: Flutter Crash Project
REM Data: %date%

echo 🚀 Iniciando testes no Firebase Test Lab (Versão Simplificada)...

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

echo 📱 Projeto: %PROJECT_ID%
echo 📱 App ID: %APP_ID%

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

REM Verificar se os APKs foram criados
if not exist "build\app\outputs\apk\debug\app-debug.apk" (
    echo ❌ Erro: APK principal não foi criado
    pause
    exit /b 1
)

if not exist "build\app\outputs\apk\debug\app-debug-androidTest.apk" (
    echo ❌ Erro: APK de teste não foi criado
    pause
    exit /b 1
)

echo ✅ APKs criados com sucesso!

REM Executar testes usando Firebase CLI (se disponível)
echo 🧪 Tentando executar testes via Firebase CLI...

REM Tentar usar Firebase CLI para testes
firebase test:android --app build/app/outputs/apk/debug/app-debug.apk --test build/app/outputs/apk/debug/app-debug-androidTest.apk --device model=redfin,version=30,locale=en,orientation=portrait

if errorlevel 1 (
    echo ⚠️ Firebase CLI não suporta diretamente o comando test:android
    echo 📋 Para executar testes completos, você precisa:
    echo 1. Instalar Google Cloud CLI: https://cloud.google.com/sdk/docs/install#windows
    echo 2. Executar: gcloud auth login
    echo 3. Executar: gcloud config set project crash-f0ec4
    echo 4. Executar: gcloud firebase test android run --type instrumentation --app build/app/outputs/apk/debug/app-debug.apk --test build/app/outputs/apk/debug/app-debug-androidTest.apk --device model=redfin,version=30,locale=en,orientation=portrait --timeout 30m --results-dir=test-results
    echo.
    echo 🎯 Alternativa: Execute os testes localmente com:
    echo flutter test integration_test/app_test.dart
)

echo.
echo 📊 Para visualizar resultados no Firebase Console:
echo 🌐 https://console.firebase.google.com/project/%PROJECT_ID%/testlab

pause 