---
tags:
  - ecomapeia
  - http
  - auth
  - jwt
  - flutter_secure_storage
  - multipart
setor: arquitetura-flutter
arquivos_fonte:
  - app_zeladoria_feira/lib/services/auth_service.dart
  - app_zeladoria_feira/lib/services/ocorrencia_service.dart
  - app_zeladoria_feira/lib/utils/seguranca_validators.dart
atualizado_em: 2026-12-05
---

# Camada de Serviços (`AuthService` & `OcorrenciaService`)

Voltar ao índice: [[00 - EcoMapeia (MOC)]]

Toda resposta da API é decodificada com `utf8.decode(response.bodyBytes)` para preservar acentuação em Português do Brasil.

---

## 1. `AuthService` (`lib/services/auth_service.dart`)

Estende `ChangeNotifier` e gerencia o ciclo de vida completo da sessão do cidadão:

- **Estado exposto**: `usuario` (`UsuarioModel?`), `token` (`String?`), `isLoggedIn` (`bool`) e `sessaoCarregada` (`bool`).
- **Persistência segura (`FlutterSecureStorage`)**: criptografa `access_token`, `id_usuario`, `nome` e `email` no Android Keystore (AES-GCM) e expurga automaticamente chaves legadas em texto puro do `SharedPreferences`.
- **Métodos principais**:
  - `carregarSessao({bool validarNoServidor = true})`: limpa resíduos legados, restaura sessão criptografada e sincroniza silenciosamente com `GET /auth/me` (limpando a sessão caso o token tenha expirado com `HTTP 401` ou em falha de keystore `PlatformException`, mas preservando-a se o aparelho estiver temporariamente sem rede).
  - `login({email, senha})` → valida entrada (`6–128` chars, e-mail normalizado) e envia `POST /auth/login`.
  - `cadastrar({nome, email, senha})` → valida nome (`3–120`), e-mail (`<= 180`) e senha forte (`8–128` + maiúscula, minúscula e especial) antes de `POST /auth/cadastro`.
  - `atualizarPerfil()` → `GET /auth/me`.
  - `logout()` → limpa estado em memória, apaga chaves do `FlutterSecureStorage`, remove resíduos do `SharedPreferences` e notifica ouvintes.
- **Erros (`AuthApiException`)**: sanitiza respostas via `SegurancaValidators.sanitizarMensagemServidor`, mascarando erros `HTTP >= 500`, stack traces, SQL e URLs internas.

---

## 2. `OcorrenciaService` (`lib/services/ocorrencia_service.dart`)

Gerencia ocorrências e validações comunitárias enviando `Authorization: Bearer <token>` sempre que aplicável:

- `listarOcorrencias({String? token})`: `GET /ocorrencias` (token opcional; quando enviado, o backend preenche `meu_voto` do usuário).
- `listarMinhasOcorrencias(String token)`: `GET /ocorrencias/minhas` (rejeita imediatamente token vazio com `401`).
- `criarOcorrencia({..., required String token})`: valida token não vazio, coordenadas válidas (não `(0,0)` e dentro de `[-90..90, -180..180]`), whitelist de categoria, descrição sanitizada (`<= 255` caracteres) e arquivo físico de imagem (`<= 5 MB`, `.jpg/.jpeg/.png/.webp`) antes de enviar `POST /ocorrencias` (`multipart/form-data`).
- `enviarValidacao({required int idOcorrencia, required bool lixoPresente, required String token})`: valida token e `idOcorrencia > 0` antes de `POST /ocorrencias/{id}/validacao` com JSON `{"lixo_presente": lixoPresente}`.

### Tratamento Semântico de Status HTTP (`OcorrenciaApiException`)
- `e.isNaoAutorizado` (`statusCode == 401`): dispara limpeza de sessão local (`logout()`), `SnackBar` amigável e redirecionamento para `AuthScreen`.
- `e.isConflito` (`statusCode == 409`): indica que o usuário já votou naquela ocorrência; bloqueia os botões e exibe aviso informativo.

---

## Notas Relacionadas
- [[Contrato da API REST (EC2)]]
- [[Modelos e Configuracao]]
- [[Autenticacao, Drawer e Telas Complementares]]
- [[Auditoria de Seguranca (OWASP MASVS)]]
