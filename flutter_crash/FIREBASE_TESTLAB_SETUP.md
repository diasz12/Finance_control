# 🔥 Firebase Test Lab - Configuração Completa

Este guia te ajudará a configurar e usar o Firebase Test Lab com seu projeto Flutter.

## 📋 Índice

1. [Pré-requisitos](#pré-requisitos)
2. [Configuração Inicial](#configuração-inicial)
3. [Executando Testes](#executando-testes)
4. [Visualizando Resultados](#visualizando-resultados)
5. [Troubleshooting](#troubleshooting)
6. [Integração CI/CD](#integração-cicd)

## 🎯 Pré-requisitos

### 1. Ferramentas Necessárias

```bash
# Firebase CLI
npm install -g firebase-tools

# Google Cloud CLI
# Windows: https://cloud.google.com/sdk/docs/install#windows
# macOS: brew install google-cloud-sdk
# Linux: curl https://sdk.cloud.google.com | bash

# Flutter (já instalado)
flutter --version
```

### 2. Configuração de Conta

```bash
# Login no Firebase
firebase login

# Login no Google Cloud
gcloud auth login

# Configurar projeto
gcloud config set project crash-f0ec4
```

## ⚙️ Configuração Inicial

### 1. Estrutura de Arquivos Criada

```
flutter_crash/
├── firebase.json                 # Configuração do Firebase Test Lab
├── integration_test/
│   └── app_test.dart            # Testes de integração Flutter
├── android/app/src/androidTest/
│   └── java/com/example/flutter_crash/
│       └── MainActivityTest.kt  # Testes nativos Android
├── scripts/
│   ├── run_testlab.sh           # Script Linux/macOS
│   ├── run_testlab.bat          # Script Windows
│   └── testlab_config.json      # Configuração JSON
├── .github/workflows/
│   └── firebase-testlab.yml     # GitHub Actions
└── TESTLAB_README.md            # Documentação completa
```

### 2. Verificar Configuração

```bash
# Verificar se o Firebase CLI está funcionando
firebase projects:list

# Verificar se o Google Cloud CLI está funcionando
gcloud config list

# Verificar se o projeto está configurado
gcloud config get-value project
```

## 🚀 Executando Testes

### Opção 1: Script Automatizado

#### Windows:
```bash
cd scripts
run_testlab.bat
```

#### Linux/macOS:
```bash
cd scripts
chmod +x run_testlab.sh
./run_testlab.sh
```

### Opção 2: Comandos Manuais

```bash
# 1. Limpar e instalar dependências
flutter clean
flutter pub get

# 2. Construir APK de teste
flutter build apk --debug

# 3. Construir APK de teste de integração
flutter build apk --debug --target=integration_test/app_test.dart

# 4. Executar no Firebase Test Lab
gcloud firebase test android run \
  --type instrumentation \
  --app build/app/outputs/apk/debug/app-debug.apk \
  --test build/app/outputs/apk/debug/app-debug-androidTest.apk \
  --device model=redfin,version=30,locale=en,orientation=portrait \
  --device model=bramble,version=30,locale=en,orientation=portrait \
  --timeout 30m \
  --results-dir=test-results
```

## 📊 Visualizando Resultados

### 1. Firebase Console
Acesse: https://console.firebase.google.com/project/crash-f0ec4/testlab

### 2. Resultados Locais
Os resultados são salvos em `test-results/` após cada execução.

### 3. GitHub Actions
Se configurado, os resultados aparecem automaticamente nos PRs.

## 🧪 Testes Incluídos

### Testes de Integração Flutter
- ✅ Navegação para Controle Financeiro
- ✅ Preenchimento de formulário de despesa
- ✅ Seleção de categoria
- ✅ Salvamento de despesa
- ✅ Verificação no histórico
- ✅ Teste de crash (sem executar)
- ✅ Teste de navegação

### Testes Nativos Android
- ✅ Teste de lançamento do app
- ✅ Teste de navegação
- ✅ Teste de fluxo de despesa
- ✅ Teste de Crashlytics
- ✅ Teste de navegação de volta

## 🔧 Configuração Avançada

### 1. Adicionando Novos Dispositivos

Edite `firebase.json`:

```json
{
  "test": {
    "android": {
      "device": [
        {
          "model": "redfin",
          "version": "30",
          "locale": "en",
          "orientation": "portrait"
        },
        {
          "model": "sunfish",
          "version": "29",
          "locale": "pt",
          "orientation": "landscape"
        }
      ]
    }
  }
}
```

### 2. Personalizando Testes

Edite `integration_test/app_test.dart`:

```dart
testWidgets('Novo teste personalizado', (tester) async {
  app.main();
  await tester.pumpAndSettle();
  
  // Seus testes aqui
  expect(find.text('Texto esperado'), findsOneWidget);
});
```

### 3. Configurando Timeout

Edite `scripts/testlab_config.json`:

```json
{
  "test_timeout": "45m"
}
```

## 🚨 Troubleshooting

### Erro: "Firebase CLI não encontrado"
```bash
npm install -g firebase-tools
```

### Erro: "Não está logado no Firebase"
```bash
firebase login
```

### Erro: "Projeto não encontrado"
```bash
gcloud config set project crash-f0ec4
```

### Erro: "APK não encontrado"
```bash
flutter clean
flutter pub get
flutter build apk --debug
```

### Erro: "Testes falharam"
1. Verifique os logs em `test-results/`
2. Consulte o Firebase Console
3. Verifique se os elementos estão sendo encontrados corretamente

## 📈 Integração CI/CD

### 1. GitHub Actions

O projeto inclui um workflow automático em `.github/workflows/firebase-testlab.yml`.

### 2. Configurando Secrets

1. Vá para Settings > Secrets and variables > Actions
2. Adicione:
   - `GCP_PROJECT_ID`: `crash-f0ec4`
   - `GCP_SA_KEY`: Chave de conta de serviço do Google Cloud

### 3. Gerando Chave de Conta de Serviço

```bash
# Criar conta de serviço
gcloud iam service-accounts create testlab-runner \
  --display-name="Firebase Test Lab Runner"

# Dar permissões
gcloud projects add-iam-policy-binding crash-f0ec4 \
  --member="serviceAccount:testlab-runner@crash-f0ec4.iam.gserviceaccount.com" \
  --role="roles/firebase.testLabUser"

# Gerar chave
gcloud iam service-accounts keys create key.json \
  --iam-account=testlab-runner@crash-f0ec4.iam.gserviceaccount.com
```

## 🎯 Próximos Passos

1. **Adicionar mais testes** de integração
2. **Configurar testes de performance**
3. **Adicionar testes de acessibilidade**
4. **Configurar testes de diferentes idiomas**
5. **Adicionar testes de diferentes orientações de tela**

## 📞 Suporte

- [Documentação oficial do Firebase Test Lab](https://firebase.google.com/docs/test-lab)
- [Console do Firebase](https://console.firebase.google.com/project/crash-f0ec4/testlab)
- [Issues do repositório](https://github.com/seu-usuario/flutter-crash/issues)

## 🏆 Benefícios

- ✅ **Testes em dispositivos reais** (não emuladores)
- ✅ **Automatização completa** de testes
- ✅ **Integração com CI/CD**
- ✅ **Relatórios detalhados**
- ✅ **Suporte a múltiplos dispositivos**
- ✅ **Testes de integração e nativos** 