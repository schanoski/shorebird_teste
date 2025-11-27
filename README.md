# teste_shorebird

Projeto de teste do Shorebird Code Push para Flutter - Demonstra como implementar atualizações over-the-air (OTA) em apps Android.

## 📋 Índice

- [O que é Shorebird?](#o-que-é-shorebird)
- [Pré-requisitos](#pré-requisitos)
- [Configuração Inicial](#configuração-inicial)
- [Passo a Passo Completo](#passo-a-passo-completo)
- [Comandos Principais](#comandos-principais)
- [Troubleshooting](#troubleshooting)

## 🚀 O que é Shorebird?

Shorebird é uma ferramenta de Code Push para Flutter que permite enviar atualizações de código diretamente para os usuários sem precisar publicar uma nova versão na Play Store. Funciona criando "patches" que são baixados e aplicados automaticamente no app.

## ✅ Pré-requisitos

- Flutter SDK instalado
- Shorebird CLI instalado ([https://shorebird.dev](https://shorebird.dev))
- Conta criada no Shorebird
- Android SDK configurado
- Dispositivo Android ou emulador

```bash
# Instalar Shorebird
curl --proto '=https' --tlsv1.2 https://raw.githubusercontent.com/shorebirdtech/install/main/install.sh -sSf | bash

# Fazer login
shorebird login
```

## 🔧 Configuração Inicial

### 1. Criar projeto com Shorebird

```bash
# Criar novo projeto
shorebird create nome_do_projeto

# Ou inicializar em projeto existente
cd seu_projeto_flutter
shorebird init
```

### 2. Adicionar o pacote shorebird_code_push

```bash
flutter pub add shorebird_code_push
```

### 3. Verificar shorebird.yaml

O arquivo `shorebird.yaml` deve estar na raiz do projeto:

```yaml
app_id: seu-app-id-aqui
# auto_update: true (padrão - habilita atualização automática no launch)
```

### 4. Verificar pubspec.yaml

O `shorebird.yaml` DEVE estar listado nos assets:

```yaml
flutter:
  uses-material-design: true
  assets:
    - shorebird.yaml  # OBRIGATÓRIO!
```

## 📱 Passo a Passo Completo

### PASSO 1: Criar a Release Base (COM Shorebird Engine)

⚠️ **CRÍTICO:** A release DEVE ser criada com `shorebird release`, NÃO com `flutter build`!

```bash
# Criar a primeira release
shorebird release android --flutter-version=3.27.0

# Isso vai:
# 1. Construir o app com a Shorebird engine
# 2. Criar release no servidor Shorebird
# 3. Gerar o AAB em build/app/outputs/bundle/release/app-release.aab
```

**Versão:** A versão é lida do `pubspec.yaml` (ex: `version: 1.0.0+2`)

### PASSO 2: Gerar APK da Release

```bash
# Gerar APK universal da release
shorebird releases get-apks --release-version=1.0.0+2

# APK gerado em: build/app/outputs/shorebird-apk/universal.apk
```

### PASSO 3: Instalar APK no Dispositivo

```bash
# Instalar no dispositivo conectado
adb install -r build/app/outputs/shorebird-apk/universal.apk

# Ou enviar para outras pessoas
# O APK já tem a Shorebird engine embarcada!
```

### PASSO 4: Fazer Alterações no Código

Edite o código Dart normalmente:

```dart
// Exemplo: mudar cor
colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
```

### PASSO 5: Criar e Publicar Patch

```bash
# Criar patch para a release
shorebird patch android --release-version=1.0.0+2

# Isso vai:
# 1. Compilar apenas as mudanças
# 2. Enviar o patch para o servidor Shorebird
# 3. Disponibilizar para todos os apps com essa release
```

### PASSO 6: Testar Atualização no App

1. **Abra o app** no dispositivo
2. **Clique em "Verificar Novamente"** (ou aguarde o app verificar automaticamente)
3. **Aguarde** a mensagem "Patch X baixado! REINICIE O APP"
4. **FECHE COMPLETAMENTE** o app (arraste para fora dos apps recentes)
5. **REABRA o app** - a atualização estará aplicada! 🎉

## 🛠 Comandos Principais

### Releases

```bash
# Criar nova release
shorebird release android --flutter-version=3.27.0

# Gerar APKs da release
shorebird releases get-apks --release-version=1.0.0+2

# Ver informações de uma release (via console web)
```

### Patches

```bash
# Criar patch para release específica
shorebird patch android --release-version=1.0.0+2

# Criar patch permitindo mudanças em assets/native
shorebird patch android --release-version=1.0.0+2 --allow-asset-diffs --allow-native-diffs

# Nota: patches com mudanças em assets/native podem não funcionar perfeitamente
```

### Preview (Desenvolvimento)

```bash
# Rodar em modo release no dispositivo
shorebird preview

# Útil para testar antes de publicar
```

## 🔍 Troubleshooting

### Problema: "Shorebird não disponível"

**Causa:** O APK foi gerado com `flutter build` ao invés de `shorebird release`

**Solução:**
1. Aumentar a versão no `pubspec.yaml` (ex: 1.0.0+2 → 1.0.0+3)
2. Criar nova release: `shorebird release android --flutter-version=3.27.0`
3. Gerar novo APK: `shorebird releases get-apks --release-version=1.0.0+3`
4. Instalar novo APK no dispositivo

### Problema: "Release já existe"

**Causa:** Tentou criar release com versão que já existe

**Solução:**
1. Aumentar versão no `pubspec.yaml`
2. Tentar novamente

### Problema: Patches não chegam no app

**Causas possíveis:**
1. App não foi reiniciado após download
2. Sem conexão com internet
3. Release version incorreta no comando patch

**Solução:**
1. Verificar logs: `adb logcat | grep -E "Shorebird|🚀|📱"`
2. Garantir que o app fecha completamente antes de reabrir
3. Verificar se a versão do patch corresponde à release instalada

### Problema: "shorebird.yaml not found"

**Causa:** O arquivo não está listado nos assets do `pubspec.yaml`

**Solução:**
Adicionar ao `pubspec.yaml`:
```yaml
flutter:
  assets:
    - shorebird.yaml
```

## 📊 Monitoramento

### Logs do App

```bash
# Ver todos os logs do Shorebird
adb logcat | grep -E "🚀|📱|🔍|📦|🔮|📊|📥|✅|❌|⚠️"

# Ver apenas erros
adb logcat | grep -E "❌|ERROR"
```

### Informações no App

O app mostra em tempo real:
- ✅ Status da atualização
- 📦 Número do patch atual
- 🔄 Se há patch aguardando restart
- ⚠️ Avisos quando precisa reiniciar

## 🎯 Limitações do Shorebird

### ✅ O que PODE ser atualizado via patch:

- Código Dart
- Lógica de negócio
- UI/Widgets
- Cores, textos, estilos
- Bibliotecas Dart puras

### ❌ O que NÃO pode ser atualizado via patch:

- Código nativo (Kotlin/Java/Swift/Obj-C)
- Dependências nativas
- Mudanças no `AndroidManifest.xml`
- Mudanças em assets grandes (imagens, fontes)
- Permissões do app

Para essas mudanças, é necessário criar uma **nova release**.

## 🔐 Boas Práticas

1. **Sempre teste patches antes de publicar** usando `shorebird preview`
2. **Mantenha backup das releases** antigas
3. **Documente cada patch** no console do Shorebird
4. **Monitore o sucesso das atualizações** via analytics
5. **Tenha um plano de rollback** caso algo dê errado
6. **Nunca confie apenas em patches** - publique releases periodicamente na Play Store

## 📚 Recursos

- [Documentação Oficial](https://docs.shorebird.dev)
- [GitHub do Shorebird](https://github.com/shorebirdtech/shorebird)
- [Console Shorebird](https://console.shorebird.dev)
- [Pacote shorebird_code_push](https://pub.dev/packages/shorebird_code_push)

## 📝 Estrutura do Projeto

```
teste_shorebird/
├── lib/
│   └── main.dart                    # App com integração Shorebird
├── android/                         # Configuração Android
├── shorebird.yaml                   # Config do Shorebird (app_id)
├── pubspec.yaml                     # Dependências (shorebird_code_push)
└── build/app/outputs/
    ├── bundle/release/
    │   └── app-release.aab         # AAB para Play Store
    └── shorebird-apk/
        └── universal.apk           # APK para distribuição/teste
```

## 🎉 Exemplo de Workflow Completo

```bash
# 1. Criar release inicial
shorebird release android --flutter-version=3.27.0

# 2. Gerar APK
shorebird releases get-apks --release-version=1.0.0+2

# 3. Instalar no dispositivo
adb install -r build/app/outputs/shorebird-apk/universal.apk

# 4. Fazer mudanças no código
# (editar lib/main.dart)

# 5. Criar patch
shorebird patch android --release-version=1.0.0+2

# 6. No app: Verificar > Fechar > Reabrir
# ✅ Atualização aplicada!
```

---

**Desenvolvido para demonstração do Shorebird Code Push** 🚀
# shorebird_teste
