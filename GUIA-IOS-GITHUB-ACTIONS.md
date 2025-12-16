# 📱 Guia: Build iOS com GitHub Actions

Este guia explica como configurar o build automático do app iOS usando GitHub Actions.

## ✅ Pré-requisitos

### 1. Apple Developer Account
- Necessário: **Apple Developer Program** ($99/ano)
- Acesse: https://developer.apple.com/programs/
- Faça login ou crie uma conta

### 2. Criar App ID no Apple Developer Portal

1. Acesse: https://developer.apple.com/account/resources/identifiers/list
2. Clique em **[+]** para adicionar novo
3. Selecione **App IDs** → Continue
4. Escolha **App** → Continue
5. Preencha:
   - **Description**: Contador Monitor
   - **Bundle ID**: Explicit → `com.github.iurirod.contador` (ou use outro único)
   - **Capabilities**: Ative:
     - ✅ Location Services
     - ✅ Background Modes
     - ✅ Camera
     - ✅ Photo Library
6. Clique em **Continue** → **Register**

### 3. Criar Certificado de Distribuição

1. No Mac (ou use o GitHub Actions depois):
   ```bash
   # Gerar CSR (Certificate Signing Request)
   openssl req -new -newkey rsa:2048 -nodes \
     -keyout ios_distribution.key \
     -out CertificateSigningRequest.certSigningRequest \
     -subj "/emailAddress=seu@email.com/CN=Your Name/C=BR"
   ```

2. Acesse: https://developer.apple.com/account/resources/certificates/list
3. Clique em **[+]**
4. Selecione **iOS Distribution (App Store and Ad Hoc)** → Continue
5. Upload do arquivo `.certSigningRequest`
6. Download do certificado: `ios_distribution.cer`

7. Converter para P12:
   ```bash
   # Converter CER para PEM
   openssl x509 -in ios_distribution.cer -inform DER -out ios_distribution.pem -outform PEM
   
   # Criar P12 (você será solicitado a definir senha)
   openssl pkcs12 -export -out ios_distribution.p12 \
     -inkey ios_distribution.key \
     -in ios_distribution.pem
   
   # Converter P12 para Base64 (para GitHub Secret)
   base64 -i ios_distribution.p12 -o ios_distribution_base64.txt
   ```

### 4. Criar Provisioning Profile

1. Acesse: https://developer.apple.com/account/resources/profiles/list
2. Clique em **[+]**
3. Selecione **Ad Hoc** (para testar no seu iPhone) → Continue
4. Selecione o App ID criado anteriormente → Continue
5. Selecione o certificado de distribuição → Continue
6. **Adicione seu iPhone**:
   - Você precisará registrar o UDID do seu iPhone 8 Plus
   - No iPhone: Ajustes → Geral → Sobre → copie o número de série
   - Ou conecte no Mac e abra Finder/iTunes
   - Registre em: https://developer.apple.com/account/resources/devices/list
7. Selecione o device → Continue
8. Dê um nome: `Contador Ad Hoc Profile` → Generate
9. Download do arquivo `.mobileprovision`

10. Converter para Base64:
    ```bash
    base64 -i Contador_Ad_Hoc_Profile.mobileprovision -o provisioning_profile_base64.txt
    ```

## ⚙️ Configurar Secrets no GitHub

1. Acesse seu repositório no GitHub
2. Vá em: **Settings** → **Secrets and variables** → **Actions**
3. Clique em **New repository secret**

Adicione os seguintes secrets:

| Secret Name | Valor | Como obter |
|-------------|-------|------------|
| `IOS_CERTIFICATE_P12_BASE64` | Conteúdo do `ios_distribution_base64.txt` | Passo 3 acima |
| `IOS_CERTIFICATE_PASSWORD` | Senha que você definiu ao criar o P12 | Passo 3.7 |
| `IOS_PROVISIONING_PROFILE_BASE64` | Conteúdo do `provisioning_profile_base64.txt` | Passo 4.10 |
| `IOS_PROVISIONING_PROFILE_NAME` | Nome do provisioning profile | Ex: `Contador Ad Hoc Profile` |
| `IOS_BUNDLE_ID` | Bundle identifier do app | Use: `com.github.iurirod.contador` |
| `IOS_TEAM_ID` | Team ID da Apple | Encontre em: https://developer.apple.com/account (canto superior direito) |
| `IOS_CODE_SIGN_IDENTITY` | Nome do certificado | Ex: `iPhone Distribution: Seu Nome (TEAM123)` |

### Como encontrar seu Team ID:
1. Acesse: https://developer.apple.com/account
2. No canto superior direito, ao lado do seu nome
3. Será algo como: `ABCD123456` (10 caracteres)

### Como encontrar Code Sign Identity:
```bash
# No Mac
security find-identity -v -p codesigning
```
Copie o nome completo que aparece, exemplo: `iPhone Distribution: John Doe (ABCD123456)`

## 🚀 Executar o Build

### Opção 1: Build Manual (Recomendado para primeiro teste)

1. No GitHub, vá em: **Actions**
2. Selecione o workflow: **Build iOS App**
3. Clique em **Run workflow** → **Run workflow**
4. Aguarde ~10-15 minutos

### Opção 2: Build Automático

O build será executado automaticamente quando você:
- Fizer push para `main` com mudanças em `flutter_app/`
- Fizer push para `main` com mudanças no workflow

## 📦 Baixar e Instalar o IPA

### Método 1: Download dos Artifacts

1. Após build concluído, vá em **Actions** → clique no workflow
2. Em **Artifacts**, clique em **Contador-iOS**
3. Download do arquivo `.zip`
4. Extraia o arquivo `.ipa`

### Método 2: Via Release (se configurado)

1. Vá em **Releases** no repositório
2. Encontre a release mais recente
3. Download do arquivo `Contador-iOS-v4.0.ipa`

## 📲 Instalar no iPhone 8 Plus

### Opção A: Via Xcode (Mac necessário)

1. Conecte o iPhone no Mac via USB
2. Abra Xcode → Window → Devices and Simulators
3. Selecione seu iPhone
4. Arraste o arquivo `.ipa` para a janela
5. Aguarde a instalação

### Opção B: Via TestFlight (Recomendado)

⚠️ **Nota**: Requer upload na App Store Connect

1. Configure no workflow para fazer upload automático:
   ```yaml
   - name: Upload to TestFlight
     uses: apple-actions/upload-testflight-build@v1
     with:
       app-path: flutter_app/ios/build/Contador-iOS-v4.0.ipa
       issuer-id: ${{ secrets.APPSTORE_ISSUER_ID }}
       api-key-id: ${{ secrets.APPSTORE_API_KEY_ID }}
       api-private-key: ${{ secrets.APPSTORE_API_PRIVATE_KEY }}
   ```

2. No iPhone, instale o app TestFlight
3. Acesse o link de teste que você receberá

### Opção C: Via Diawi (Mais Fácil)

1. Acesse: https://www.diawi.com
2. Upload do arquivo `.ipa`
3. Aguarde o processamento
4. Copie o link gerado
5. No iPhone Safari, acesse o link
6. Clique em **Install**
7. Vá em: Ajustes → Geral → VPN e Gerenciamento de Dispositivos
8. Confie no perfil de desenvolvedor

## 🔍 Verificar Logs e Debugging

Se o build falhar:

1. Vá em **Actions** → clique no workflow falhado
2. Clique em **build-ios** job
3. Expanda os steps para ver logs detalhados
4. Erros comuns:
   - **"No matching provisioning profiles"**: UDID do device não está no provisioning profile
   - **"Code signing error"**: Certificado ou senha incorretos
   - **"Bundle ID mismatch"**: Bundle ID no código diferente do provisioning profile

## 📝 Notas Importantes

### Limitações do iPhone 8 Plus:
- ✅ Suporta iOS 16 (última versão)
- ✅ Flutter é compatível
- ⚠️ Performance pode ser inferior a modelos mais novos

### Capacidades iOS vs Android:
- 📸 **Screenshots**: iOS tem restrições de captura de tela em background
- 📂 **Acesso a arquivos**: iOS é mais restritivo (sandbox)
- 🌍 **GPS**: Requer permissões mais específicas
- 📱 **Background**: iOS limita apps em background após 30 segundos
- 🔋 **Bateria**: iOS tem políticas mais agressivas de economia

### Ajustes necessários no código Flutter:

O código atual foi desenvolvido para Android. Para iOS, será necessário:

1. **Permissões no Info.plist** (já está no projeto):
   ```xml
   <key>NSLocationWhenInUseUsageDescription</key>
   <string>Precisamos da sua localização</string>
   <key>NSCameraUsageDescription</key>
   <string>Precisamos acessar a câmera</string>
   <key>NSPhotoLibraryUsageDescription</key>
   <string>Precisamos acessar suas fotos</string>
   ```

2. **Background Modes** configurados no Xcode

3. **Ajustes no FileService** para iOS:
   - Usar `getApplicationDocumentsDirectory()` ao invés de caminhos Android
   - Usar `PhotoManager` ou `image_picker` para acessar fotos

## 💰 Custos

- **Apple Developer Program**: $99/ano (obrigatório)
- **GitHub Actions**: Grátis para repositórios públicos
  - Incluído: 2,000 minutos/mês em runners macOS (equivale a ~20 builds)
  - Para repositórios privados: 2,000 minutos grátis, depois $0.08/minuto

## ❓ Próximos Passos

1. Configure todos os secrets no GitHub
2. Execute o workflow manualmente
3. Aguarde conclusão do build
4. Baixe o IPA
5. Instale no iPhone 8 Plus via Diawi ou Xcode
6. Teste as funcionalidades
7. Reporte bugs específicos do iOS

## 🆘 Precisa de Ajuda?

Se tiver problemas:
1. Verifique os logs do GitHub Actions
2. Confirme que todos os secrets estão corretos
3. Verifique se o UDID do iPhone está no provisioning profile
4. Certifique-se de que o certificado não expirou
