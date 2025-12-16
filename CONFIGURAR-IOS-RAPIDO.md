# 🚀 Configuração Rápida - Build iOS

## Bundle ID Configurado
✅ **Bundle ID**: `com.github.iurirod.contador`
✅ **Nome do App**: Contador
✅ **Servidor**: Configurável via código (atualmente 10.0.1.3:3000)

---

## 📝 Passo a Passo Simplificado

### 1. Cadastrar na Apple Developer ($99/ano)
- Acesse: https://developer.apple.com/programs/
- Clique em **Enroll**
- Complete o cadastro e pague os $99

### 2. Obter UDID do iPhone 8 Plus

**Opção A - Pelo iPhone:**
1. Conecte o iPhone no Mac
2. Abra o **Finder** (ou iTunes no Windows)
3. Clique no iPhone na barra lateral
4. Clique no texto abaixo do nome do iPhone até aparecer o UDID
5. Clique com botão direito → Copiar UDID

**Opção B - Sem Mac:**
1. No iPhone, abra Safari
2. Acesse: https://udid.tech/ ou https://get.udid.io/
3. Toque em **Download Profile**
4. Ajustes → Perfil Baixado → Instalar
5. O UDID será exibido na tela
6. Anote ou tire print

### 3. Criar App ID no Portal Apple

1. Acesse: https://developer.apple.com/account/resources/identifiers/list
2. Clique no botão **[+]**
3. Selecione **App IDs** → **Continue**
4. Selecione **App** → **Continue**
5. Preencha:
   - **Description**: `Contador Monitor`
   - **Bundle ID**: Explicit → `com.github.iurirod.contador`
6. Em **Capabilities**, marque:
   - ✅ Location Services  
   - ✅ Background Modes
   - ✅ Camera
   - ✅ Photo Library Access
7. Clique **Continue** → **Register**

### 4. Registrar o Device (iPhone 8 Plus)

1. Acesse: https://developer.apple.com/account/resources/devices/list
2. Clique no botão **[+]**
3. Selecione **iOS/iPadOS/watchOS** → **Continue**
4. Preencha:
   - **Device Name**: `iPhone 8 Plus Teste`
   - **Device ID (UDID)**: Cole o UDID obtido no passo 2
5. Clique **Continue** → **Register**

### 5. Criar Certificado (Use o Codespaces)

Execute no terminal do Codespaces:

```bash
cd /workspaces/spy-mobile-apkv1

# 1. Gerar CSR
openssl req -new -newkey rsa:2048 -nodes \
  -keyout ios_distribution.key \
  -out CertificateSigningRequest.certSigningRequest \
  -subj "/emailAddress=seu@email.com/CN=Seu Nome/C=BR"

echo "✅ Arquivo gerado: CertificateSigningRequest.certSigningRequest"
```

Agora no portal Apple:

1. Acesse: https://developer.apple.com/account/resources/certificates/list
2. Clique no botão **[+]**
3. Selecione **iOS Distribution (App Store and Ad Hoc)** → **Continue**
4. Clique **Choose File** → Selecione `CertificateSigningRequest.certSigningRequest`
5. Clique **Continue**
6. Download do certificado: `ios_distribution.cer`

### 6. Converter Certificado para P12

Faça upload do arquivo `ios_distribution.cer` baixado para o Codespaces, depois execute:

```bash
cd /workspaces/spy-mobile-apkv1

# 1. Converter CER para PEM
openssl x509 -in ios_distribution.cer -inform DER -out ios_distribution.pem -outform PEM

# 2. Criar P12 (quando pedir senha, use: 12345678)
openssl pkcs12 -export -out ios_distribution.p12 \
  -inkey ios_distribution.key \
  -in ios_distribution.pem \
  -password pass:12345678

# 3. Converter para Base64
base64 ios_distribution.p12 > ios_distribution_base64.txt

echo "✅ Arquivo gerado: ios_distribution_base64.txt"
```

### 7. Criar Provisioning Profile

1. Acesse: https://developer.apple.com/account/resources/profiles/list
2. Clique no botão **[+]**
3. Selecione **Ad Hoc** → **Continue**
4. Selecione o App ID: `Contador Monitor` → **Continue**
5. Selecione o certificado criado → **Continue**
6. Selecione o device: `iPhone 8 Plus Teste` → **Continue**
7. Dê o nome: `Contador AdHoc Profile` → **Generate**
8. Download do arquivo `.mobileprovision`

Faça upload do arquivo baixado para o Codespaces e execute:

```bash
cd /workspaces/spy-mobile-apkv1

# Converter provisioning profile para Base64
base64 *.mobileprovision > provisioning_profile_base64.txt

echo "✅ Arquivo gerado: provisioning_profile_base64.txt"
```

### 8. Pegar Team ID

1. Acesse: https://developer.apple.com/account
2. No canto superior direito, ao lado do seu nome
3. Você verá **Team ID**: `ABCD123456` (10 caracteres)
4. **Copie esse código**

### 9. Configurar Secrets no GitHub

1. Acesse: https://github.com/IuriRod93/spy-mobile-apkv1/settings/secrets/actions
2. Clique em **New repository secret**

Adicione os seguintes secrets (clique em cada arquivo `.txt` no Codespaces para copiar o conteúdo):

| Nome do Secret | Valor | Observação |
|----------------|-------|------------|
| `IOS_CERTIFICATE_P12_BASE64` | Conteúdo de `ios_distribution_base64.txt` | Cole todo o texto |
| `IOS_CERTIFICATE_PASSWORD` | `12345678` | A senha usada no passo 6 |
| `IOS_PROVISIONING_PROFILE_BASE64` | Conteúdo de `provisioning_profile_base64.txt` | Cole todo o texto |
| `IOS_PROVISIONING_PROFILE_NAME` | `Contador AdHoc Profile` | Nome exato do perfil |
| `IOS_BUNDLE_ID` | `com.github.iurirod.contador` | Já está configurado |
| `IOS_TEAM_ID` | Seu Team ID (ex: `ABCD123456`) | Do passo 8 |
| `IOS_CODE_SIGN_IDENTITY` | `iPhone Distribution` | Exatamente assim |

### 10. Executar o Workflow

1. Acesse: https://github.com/IuriRod93/spy-mobile-apkv1/actions
2. No menu esquerdo, clique em **Build iOS App**
3. Clique no botão azul **Run workflow** (canto direito)
4. Confirme: **Run workflow**
5. Aguarde 10-15 minutos ⏳

### 11. Baixar o IPA

1. Após o workflow completar, clique nele
2. Role até **Artifacts**
3. Clique em **Contador-iOS** para baixar
4. Extraia o arquivo `.zip`
5. Você terá o arquivo `Contador-iOS-v4.0.ipa`

### 12. Instalar no iPhone (Via Diawi - Mais Fácil)

1. Acesse: https://www.diawi.com
2. Arraste o arquivo `.ipa` para o site
3. Aguarde o upload e processamento
4. Copie o **link gerado**
5. No iPhone Safari, acesse o link
6. Toque em **Install**
7. Vá em: **Ajustes** → **Geral** → **VPN e Gerenciamento de Dispositivos**
8. Toque no perfil do desenvolvedor → **Confiar**

### 13. Configurar Servidor Remoto (Futuro)

Quando você tiver um servidor remoto (não 10.0.1.3), edite o arquivo:
`/workspaces/spy-mobile-apkv1/flutter_app/lib/services/api_service.dart`

Mude a linha:
```dart
static const String remoteServer = 'http://10.0.1.3:3000/api';
```

Para:
```dart
static const String remoteServer = 'https://seu-servidor.com/api';
```

Depois execute o workflow novamente.

---

## ❓ Problemas Comuns

### "No matching provisioning profiles found"
- Verifique se o UDID do iPhone está no provisioning profile
- Confirme que o Bundle ID está correto: `com.github.iurirod.contador`

### "Code signing failed"
- Verifique se a senha do certificado está correta
- Confirme que o certificado não expirou

### "Bundle ID mismatch"
- O Bundle ID no código deve ser exatamente: `com.github.iurirod.contador`

---

## 💡 Dicas

- ✅ Guarde os arquivos `.key`, `.p12` e `.mobileprovision` em local seguro
- ✅ Anote a senha do certificado (`12345678` neste exemplo)
- ✅ O certificado expira em 1 ano, você precisará renovar
- ✅ O provisioning profile também expira
- ✅ Você pode testar em até 100 devices com Ad Hoc

---

## 📞 Precisa de Ajuda?

Se algo não funcionar:
1. Verifique os logs do GitHub Actions
2. Confirme que todos os secrets estão corretos (sem espaços extras)
3. Verifique se usou os arquivos Base64 completos
4. Certifique-se de que o UDID está no provisioning profile
