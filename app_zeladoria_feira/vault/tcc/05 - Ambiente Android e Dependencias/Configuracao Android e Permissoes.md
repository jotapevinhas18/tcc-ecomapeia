---
tags:
  - ecomapeia
  - android
  - manifest
  - gradle
  - permissoes
setor: ambiente-e-dependencias
arquivos_fonte:
  - app_zeladoria_feira/android/app/src/main/AndroidManifest.xml
  - app_zeladoria_feira/android/app/build.gradle.kts
atualizado_em: 2026-12-05
---

# Configuração Android e Permissões

Voltar ao índice: [[00 - EcoMapeia (MOC)]]

---

## 1. `AndroidManifest.xml`
Arquivo: `app_zeladoria_feira/android/app/src/main/AndroidManifest.xml`

### Permissões Declaradas (antes de `<application>`)
- `android.permission.INTERNET` — Acesso à API REST na EC2, tiles do OpenStreetMap e imagens do Amazon S3.
- `android.permission.ACCESS_FINE_LOCATION` — GPS de alta precisão (`LocationAccuracy.high`).
- `android.permission.ACCESS_COARSE_LOCATION` — Localização aproximada exigida em conjunto no Android moderno.
- `android.permission.CAMERA` — Captura fotográfica nativa via `image_picker`.

### Atributos da Tag `<application>` e Ícone Temático
- `android:label="EcoMapeia Feira"`
- `android:icon="@mipmap/ic_launcher"` e `android:roundIcon="@mipmap/ic_launcher_round"` — Logo temática personalizada (pino branco de geolocalização integrado a folha ecológica sobre fundo verde `#185A1C`) gerada em todas as densidades `mipmap-*`, com ícone adaptativo Android 8+ em `mipmap-anydpi-v26/` e asset `assets/icon/ecomapeia_logo.png`.
- `android:allowBackup="false"` e `android:fullBackupContent="false"` — **Hardening MASVS-STORAGE**: impede extração de dados locais e artefatos de sessão via `adb backup` ou backup em nuvem não autorizado.
- `android:usesCleartextTraffic="true"` — Mantido exclusivamente porque a API atual na AWS EC2 (`http://18.217.178.170:8000`) opera em HTTP puro; registrado como pendência crítica de infraestrutura em [[Auditoria de Seguranca (OWASP MASVS)]].
- `<queries>` declarando intents `tel` (`VIEW`/`DIAL`) e `mailto` (`SENDTO`) para funcionamento do `url_launcher` no Android 11+.

---

## 2. Configuração Gradle (`build.gradle.kts` e `settings.gradle.kts`)
- `namespace` e `applicationId`: `"br.edu.unifan.tcc.app_zeladoria_feira"`
- `compileSdk`, `minSdk`, `targetSdk`, `ndkVersion`: delegados a `flutter.*`
- Java / Kotlin target: `JavaVersion.VERSION_17` / `JvmTarget.JVM_17`
- Android Gradle Plugin (`settings.gradle.kts`): `9.3.1` | Kotlin plugin: `2.4.20`
- `MainActivity.kt`: `package br.edu.unifan.tcc.app_zeladoria_feira` estendendo `FlutterActivity`
- **Componentes do Android SDK provisionados automaticamente no build (`C:\Users\Ender\AppData\Local\Android\Sdk`)**:
  - `Android SDK Platform 36` e `Android SDK Platform 35`
  - `NDK (Side by side) 28.2.13676358`
  - `CMake 3.22.1`
- **Assinatura atual de release (`buildTypes.release`)**: utiliza `signingConfigs.getByName("debug")` para facilitar instalação direta de testes do TCC sem keystore comercial da Play Store.

---

## 3. Remoção das Pastas Desktop (`windows/` e `linux/`)

> [!warning] Por que `windows/` e `linux/` foram removidas?
> Plugins nativos como `geolocator` e `image_picker` incluem implementações Windows/Linux. Quando `windows/` existe no projeto, o `flutter pub get` tenta criar symlinks em `windows/flutter/ephemeral/.plugin_symlinks` e falha com código `1` (`Building with plugins requires symlink support`) caso o **Modo de Desenvolvedor** do Windows não esteja ativado.
> Como o MVP é estritamente móvel (Android), a remoção de `windows/` e `linux/` faz o `flutter pub get` concluir com sucesso (`exit code 0`).

---

## 4. Nota para Eventual Build iOS Futuro
O arquivo `app_zeladoria_feira/ios/Runner/Info.plist` permanece com a configuração padrão gerada pelo template. Se o projeto for compilado para iPhone/iOS no futuro, será necessário adicionar as chaves de privacidade:
- `NSCameraUsageDescription`
- `NSLocationWhenInUseUsageDescription`

---

## Notas Relacionadas
- [[SDK e Pacotes (pubspec)]]
- [[Contrato da API REST (EC2)]]
- [[Runbook - Executar, Depurar e Validar no Celular]]
