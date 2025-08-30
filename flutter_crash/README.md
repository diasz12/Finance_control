# 🚀 Flutter Crash - Finance Control App

Um aplicativo de controle financeiro desenvolvido em Flutter com integração completa ao Firebase, incluindo Crashlytics, Analytics e Test Lab.

## ✨ Funcionalidades

- 💰 **Controle de Despesas**: Adicione, visualize e gerencie suas despesas
- 📊 **Histórico**: Visualize todas as transações em um histórico organizado
- 🎯 **Categorização**: Organize despesas por categorias (Alimentação, Transporte, Lazer, etc.)
- 💳 **Saldo em Tempo Real**: Acompanhe seu saldo atual e restante
- 🔥 **Firebase Integration**: Crashlytics, Analytics e Test Lab
- 🧪 **Testes Automatizados**: Testes de integração e nativos

## 🏗️ Arquitetura

- **Frontend**: Flutter (Dart)
- **Backend**: Firebase (Firestore, Auth, Analytics, Crashlytics)
- **Testes**: Firebase Test Lab + Integration Tests
- **CI/CD**: GitHub Actions

## 🚀 Como Executar

### Pré-requisitos

1. **Flutter SDK** (versão 3.19.0 ou superior)
2. **Android Studio** ou **VS Code**
3. **Firebase CLI**
4. **Google Cloud CLI**

### Instalação

1. **Clone o repositório**:
   ```bash
   git clone https://github.com/seu-usuario/flutter-crash.git
   cd flutter-crash/flutter_crash
   ```

2. **Instale as dependências**:
   ```bash
   flutter pub get
   ```

3. **Configure o Firebase**:
   ```bash
   firebase login
   gcloud config set project crash-f0ec4
   ```

4. **Execute o app**:
   ```bash
   flutter run
   ```

## 🧪 Testes

### Testes Locais

```bash
# Testes unitários
flutter test

# Testes de integração
flutter test integration_test/app_test.dart
```

### Firebase Test Lab

O projeto está configurado para executar testes automatizados no Firebase Test Lab.

#### Execução Rápida

**Windows**:
```bash
cd scripts
run_testlab.bat
```

**Linux/macOS**:
```bash
cd scripts
chmod +x run_testlab.sh
./run_testlab.sh
```

#### Execução Manual

```bash
# Construir APKs
flutter build apk --debug
flutter build apk --debug --target=integration_test/app_test.dart

# Executar no Test Lab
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

- **Firebase Console**: https://console.firebase.google.com/project/crash-f0ec4/testlab
- **Resultados Locais**: `test-results/` (após execução)

## 🔧 Configuração

### Firebase

O projeto já está configurado com:
- ✅ Firebase Core
- ✅ Firebase Crashlytics
- ✅ Firebase Analytics
- ✅ Firebase Auth
- ✅ Cloud Firestore

### Test Lab

- ✅ Testes de integração Flutter
- ✅ Testes nativos Android
- ✅ Múltiplos dispositivos
- ✅ Relatórios automatizados

## 📁 Estrutura do Projeto

```
flutter_crash/
├── lib/
│   ├── main.dart                 # Ponto de entrada
│   ├── models/                   # Modelos de dados
│   ├── services/                 # Serviços (Firebase, etc.)
│   └── widgets/                  # Widgets reutilizáveis
├── integration_test/
│   └── app_test.dart            # Testes de integração
├── android/app/src/androidTest/
│   └── java/com/example/flutter_crash/
│       └── MainActivityTest.kt  # Testes nativos
├── scripts/
│   ├── run_testlab.sh           # Script Linux/macOS
│   ├── run_testlab.bat          # Script Windows
│   └── testlab_config.json      # Configuração Test Lab
├── .github/workflows/
│   └── firebase-testlab.yml     # GitHub Actions
└── docs/
    ├── TESTLAB_README.md        # Documentação Test Lab
    └── FIREBASE_TESTLAB_SETUP.md # Guia completo
```

## 🎯 Funcionalidades Principais

### 1. Controle Financeiro
- Adicionar despesas com valor, descrição e categoria
- Visualizar saldo atual e restante
- Histórico completo de transações

### 2. Categorização
- Alimentação
- Transporte
- Lazer
- Saúde
- Educação
- Outros

### 3. Testes Automatizados
- Testes de fluxo completo
- Testes de navegação
- Testes de crash (Crashlytics)
- Testes em dispositivos reais

## 🚨 Troubleshooting

### Problemas Comuns

1. **"Firebase CLI não encontrado"**
   ```bash
   npm install -g firebase-tools
   ```

2. **"Não está logado no Firebase"**
   ```bash
   firebase login
   ```

3. **"APK não encontrado"**
   ```bash
   flutter clean
   flutter pub get
   flutter build apk --debug
   ```

4. **"Testes falharam"**
   - Verifique os logs em `test-results/`
   - Consulte o Firebase Console
   - Verifique se os elementos estão sendo encontrados

## 📈 Próximos Passos

- [ ] Adicionar mais testes de integração
- [ ] Configurar testes de performance
- [ ] Adicionar testes de acessibilidade
- [ ] Configurar testes de diferentes idiomas
- [ ] Adicionar testes de diferentes orientações de tela

## 🤝 Contribuindo

1. Fork o projeto
2. Crie uma branch para sua feature (`git checkout -b feature/AmazingFeature`)
3. Commit suas mudanças (`git commit -m 'Add some AmazingFeature'`)
4. Push para a branch (`git push origin feature/AmazingFeature`)
5. Abra um Pull Request

## 📄 Licença

Este projeto está sob a licença MIT. Veja o arquivo `LICENSE` para mais detalhes.

## 📞 Suporte

- 📧 Email: seu-email@exemplo.com
- 🐛 Issues: https://github.com/seu-usuario/flutter-crash/issues
- 📖 Documentação: [TESTLAB_README.md](docs/TESTLAB_README.md)

## 🏆 Status do Projeto

- ✅ **Desenvolvimento**: Ativo
- ✅ **Testes**: Configurados
- ✅ **CI/CD**: Configurado
- ✅ **Documentação**: Completa
- ✅ **Firebase**: Integrado
- ✅ **Test Lab**: Funcionando

---

**Desenvolvido com ❤️ usando Flutter e Firebase**
