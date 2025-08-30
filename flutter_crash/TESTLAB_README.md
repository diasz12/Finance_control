# 🔥 Firebase Test Lab Integration

Este projeto está configurado para usar o Firebase Test Lab para testes automatizados em dispositivos reais.

## 📋 Pré-requisitos

1. **Firebase CLI** instalado:
   ```bash
   npm install -g firebase-tools
   ```

2. **Google Cloud CLI** instalado:
   ```bash
   # Windows
   https://cloud.google.com/sdk/docs/install#windows
   
   # macOS
   brew install google-cloud-sdk
   
   # Linux
   curl https://sdk.cloud.google.com | bash
   ```

3. **Login no Firebase**:
   ```bash
   firebase login
   ```

4. **Configurar projeto**:
   ```bash
   gcloud config set project crash-f0ec4
   ```

## 🚀 Executando Testes

### Opção 1: Script Automatizado (Recomendado)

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

1. **Limpar e instalar dependências**:
   ```bash
   flutter clean
   flutter pub get
   ```

2. **Construir APK de teste**:
   ```bash
   flutter build apk --debug
   ```

3. **Construir APK de teste de integração**:
   ```bash
   flutter build apk --debug --target=integration_test/app_test.dart
   ```

4. **Executar no Firebase Test Lab**:
   ```bash
   gcloud firebase test android run \
     --type instrumentation \
     --app build/app/outputs/apk/debug/app-debug.apk \
     --test build/app/outputs/apk/debug/app-debug-androidTest.apk \
     --device model=redfin,version=30,locale=en,orientation=portrait \
     --device model=bramble,version=30,locale=en,orientation=portrait \
     --timeout 30m \
     --results-dir=test-results
   ```

## 📱 Dispositivos de Teste

O projeto está configurado para testar nos seguintes dispositivos:

- **Redfin** (Pixel 5) - Android 30
- **Bramble** (Pixel 4a 5G) - Android 30

### Adicionando Novos Dispositivos

Edite o arquivo `firebase.json` e adicione novos dispositivos:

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
          "model": "bramble", 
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

## 🧪 Testes Incluídos

### 1. Teste de Fluxo Completo
- ✅ Navegação para Controle Financeiro
- ✅ Preenchimento de formulário de despesa
- ✅ Seleção de categoria
- ✅ Salvamento de despesa
- ✅ Verificação no histórico

### 2. Teste de Crash
- ✅ Teste do sistema Crashlytics
- ✅ Verificação de diálogo de confirmação

### 3. Teste de Navegação
- ✅ Navegação entre telas
- ✅ Botão voltar

## 📊 Visualizando Resultados

### Firebase Console
Acesse: https://console.firebase.google.com/project/crash-f0ec4/testlab

### Resultados Locais
Os resultados são salvos em `test-results/` após cada execução.

## 🔧 Configuração Avançada

### Variáveis de Ambiente

Crie um arquivo `.env` na raiz do projeto:

```env
FIREBASE_PROJECT_ID=crash-f0ec4
FIREBASE_APP_ID=com.example.flutter_crash
TEST_DEVICES=redfin,30,en,portrait;bramble,30,en,portrait
```

### Personalizando Testes

Edite o arquivo `integration_test/app_test.dart` para adicionar novos testes:

```dart
testWidgets('Novo teste personalizado', (tester) async {
  app.main();
  await tester.pumpAndSettle();
  
  // Seus testes aqui
  expect(find.text('Texto esperado'), findsOneWidget);
});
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

## 📈 Integração com CI/CD

O projeto inclui um workflow do GitHub Actions que executa automaticamente os testes no Firebase Test Lab quando:

- Push para `main` ou `develop`
- Pull Request para `main`

### Configurando Secrets no GitHub

1. Vá para Settings > Secrets and variables > Actions
2. Adicione os seguintes secrets:
   - `GCP_PROJECT_ID`: `crash-f0ec4`
   - `GCP_SA_KEY`: Chave de conta de serviço do Google Cloud

## 🎯 Próximos Passos

1. **Adicionar mais testes** de integração
2. **Configurar testes de performance**
3. **Adicionar testes de acessibilidade**
4. **Configurar testes de diferentes idiomas**
5. **Adicionar testes de diferentes orientações de tela**

## 📞 Suporte

Para dúvidas ou problemas:
1. Verifique a [documentação oficial do Firebase Test Lab](https://firebase.google.com/docs/test-lab)
2. Consulte os [logs de erro](https://console.firebase.google.com/project/crash-f0ec4/testlab)
3. Abra uma issue no repositório 