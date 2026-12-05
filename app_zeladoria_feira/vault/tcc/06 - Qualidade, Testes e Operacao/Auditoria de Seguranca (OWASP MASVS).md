---
tags:
  - ecomapeia
  - appsec
  - owasp-masvs
  - seguranca
  - flutter-secure-storage
setor: qualidade-e-operacao
arquivos_fonte:
  - app_zeladoria_feira/lib/utils/seguranca_validators.dart
  - app_zeladoria_feira/lib/services/auth_service.dart
  - app_zeladoria_feira/lib/services/ocorrencia_service.dart
  - app_zeladoria_feira/android/app/src/main/AndroidManifest.xml
  - app_zeladoria_feira/test/security_test.dart
atualizado_em: 2026-12-05
---

# Auditoria de Segurança Mobile (OWASP MASVS)

Voltar ao índice: [[00 - EcoMapeia (MOC)]]

---

## 1. Escopo da Auditoria AppSec (`05/12/2026`)
Auditoria completa do aplicativo Flutter e configurações Android em 6 domínios do **OWASP MASVS**:
1. **MASVS-STORAGE & MASVS-AUTH** — Armazenamento criptografado de sessão, ciclo de vida de JWT (`HTTP 401`), logout limpo e proteção de campos sensíveis.
2. **MASVS-CODE (Autenticação)** — Sanitização e limites de `nome` (`3–120`), `email` (`<= 180`, lowercase, regex estrita) e `senha` (`8–128` com maiúscula, minúscula e especial no cadastro; `6–128` no login para retrocompatibilidade).
3. **MASVS-AUTH (Guardas Client-Side)** — Bloqueio de rotas/ações autenticadas para visitantes tanto na UI quanto nos serviços (`token` vazio rejeitado imediatamente com `401`).
4. **Integridade de Denúncia (Anti-Fake GPS & Upload)** — Bloqueio de `position.isMocked == true`, rejeição de coordenadas `(0.0, 0.0)`, `NaN`, `Infinity` ou fora de faixa, validação física de imagem (`<= 5 MB`, `.jpg/.jpeg/.png/.webp`), whitelist de categorias e `maxLength: 255` na descrição.
5. **Validação Comunitária (Anti-Spam & Anti-Viés)** — Trava síncrona contra double-tap, bloqueio definitivo em `HTTP 409` e proibição absoluta de contadores públicos de votos ou dados pessoais de terceiros.
6. **MASVS-NETWORK & MASVS-PLATFORM (Android)** — `android:allowBackup="false"`, `android:fullBackupContent="false"`, whitelist de esquemas em `url_launcher` (`tel:` / `mailto:`), validação de URLs de fotos S3 e mascaramento de erros `HTTP 500`/stack traces.

---

## 2. Principais Componentes de Segurança Introduzidos

- **`lib/utils/seguranca_validators.dart` (`SegurancaValidators`)**: utilitário central de validação, sanitização de caracteres de controle, verificação de Fake GPS (`isMocked`), limites de upload (`<= 5 MB`), whitelist de URLs/esquemas e mascaramento de mensagens internas do servidor.
- **`FlutterSecureStorage` (`^11.2.0`) em `AuthService`**: substituição do armazenamento em texto puro no `SharedPreferences` por armazenamento criptografado via Android Keystore (AES-GCM), com expurgo automático de chaves legadas em texto puro.
- **`test/security_test.dart`**: suíte dedicada cobrindo todos os vetores auditados (entradas malformadas, `FlutterSecureStorage`, guardas de visitante, Fake GPS `isMocked`, upload `> 5 MB`, `HTTP 401`/`409`, double-tap e anti-viés).

---

## 3. Pendências Externas de Infraestrutura (AWS EC2 / Backend)
- **HTTPS/TLS na API (`http://18.217.178.170:8000`)**: migrar para domínio com TLS (Nginx/ALB + ACM/Let's Encrypt) para remover `android:usesCleartextTraffic="true"` do `AndroidManifest.xml` e habilitar Certificate Pinning futuro.
- **Rate Limiting e WAF**: aplicar limitação de taxa por IP/usuário em `/auth/login`, `/auth/cadastro`, `/ocorrencias` e `/validacao`.
- **Expiração curta de JWT + Refresh Token** e validação server-side de MIME/magic bytes das imagens enviadas ao S3.
- **Assinatura de Produção (Keystore própria)**: substituir `signingConfigs.getByName("debug")` em `android/app/build.gradle.kts` antes de publicação oficial na Google Play Store, ativando R8/obfuscação (`--obfuscate --split-debug-info`).

---

## Notas Relacionadas
- [[Camada de Servico HTTP]]
- [[Configuracao Android e Permissoes]]
- [[SDK e Pacotes (pubspec)]]
- [[Testes Automatizados e Analise Estatica]]
- [[Registro de Decisoes e Evolucao (Log)]]
