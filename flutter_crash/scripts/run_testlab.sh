#!/bin/bash

# Script para executar testes no Firebase Test Lab
# Autor: Flutter Crash Project
# Data: $(date)

set -e

echo "🚀 Iniciando testes no Firebase Test Lab..."

# Verificar se o Firebase CLI está instalado
if ! command -v firebase &> /dev/null; then
    echo "❌ Firebase CLI não encontrado. Instalando..."
    npm install -g firebase-tools
fi

# Verificar se está logado no Firebase
if ! firebase projects:list &> /dev/null; then
    echo "❌ Não está logado no Firebase. Faça login primeiro:"
    echo "firebase login"
    exit 1
fi

# Configurar variáveis
PROJECT_ID="crash-f0ec4"
APP_ID="com.example.flutter_crash"
TEST_DEVICES="redfin,30,en,portrait;bramble,30,en,portrait"

echo "📱 Projeto: $PROJECT_ID"
echo "📱 App ID: $APP_ID"
echo "📱 Dispositivos de teste: $TEST_DEVICES"

# Limpar builds anteriores
echo "🧹 Limpando builds anteriores..."
flutter clean
flutter pub get

# Construir APK de teste
echo "🔨 Construindo APK de teste..."
flutter build apk --debug

# Construir APK de teste de integração
echo "🔨 Construindo APK de teste de integração..."
flutter build apk --debug --target=integration_test/app_test.dart

# Executar testes no Firebase Test Lab
echo "🧪 Executando testes no Firebase Test Lab..."

# Comando para executar testes no Test Lab
gcloud firebase test android run \
    --type instrumentation \
    --app build/app/outputs/apk/debug/app-debug.apk \
    --test build/app/outputs/apk/debug/app-debug-androidTest.apk \
    --device model=redfin,version=30,locale=en,orientation=portrait \
    --device model=bramble,version=30,locale=en,orientation=portrait \
    --timeout 30m \
    --results-dir=test-results

echo "✅ Testes concluídos!"
echo "📊 Resultados disponíveis em: test-results/"
echo "🌐 Visualize os resultados em: https://console.firebase.google.com/project/$PROJECT_ID/testlab"

# Opcional: Abrir resultados no navegador
if command -v xdg-open &> /dev/null; then
    xdg-open "https://console.firebase.google.com/project/$PROJECT_ID/testlab"
elif command -v open &> /dev/null; then
    open "https://console.firebase.google.com/project/$PROJECT_ID/testlab"
fi 