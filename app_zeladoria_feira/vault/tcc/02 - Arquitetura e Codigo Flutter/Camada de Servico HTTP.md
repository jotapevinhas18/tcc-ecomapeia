---
tags:
  - ecomapeia
  - http
  - auth
  - jwt
  - shared_preferences
  - multipart
setor: arquitetura-flutter
arquivos_fonte:
  - app_zeladoria_feira/lib/services/auth_service.dart
  - app_zeladoria_feira/lib/services/ocorrencia_service.dart
atualizado_em: 2026-12-04
---

# Camada de Serviços (`AuthService` & `OcorrenciaService`)

Voltar ao índice: [[00 - EcoMapeia (MOC)]]

Toda resposta da API é decodificada com `utf8.decode(response.bodyBytes)` para preservar acentuação em Português do Brasil.

---

## 1. `AuthService` (`lib/services/auth_service.dart`)

Estende `ChangeNotifier` e gerencia o ciclo de vida completo da sessão do cidadão:

- **Estado exposto**: `usuario` (`UsuarioModel?`), `token` (`String?`), `isLoggedIn` (`bool`) e `sessaoCarregada` (`bool`).
- **Persistência local (`SharedPreferences`)**: salva e remove as chaves `access_token`, `id_usuario`, `nome` e `email`.
- **Métodos principais**:
  - `carregarSessao({bool validarNoServidor = true})`: restaura sessão local na inicialização do app e sincroniza silenciosamente com `GET /auth/me` (limpando a sessão caso o token tenha expirado com `HTTP 401`, mas preservando-a se o aparelho estiver temporariamente sem rede).
  - `login({email, senha})` → `POST /auth/login`.
  - `cadastrar({nome, email, senha})` → `POST /auth/cadastro`.
  - `atualizarPerfil()` → `GET /auth/me`.
  - `logout()` → limpa estado em memória, remove chaves do `SharedPreferences` e notifica ouvintes.
- **Erros (`AuthApiException`)**: extrai mensagens amigáveis tanto de strings (`mensagem`, `detail`, `erro`) quanto de listas de validação `422` do FastAPI.

---

## 2. `OcorrenciaService` (`lib/services/ocorrencia_service.dart`)

Gerencia ocorrências e validações comunitárias enviando `Authorization: Bearer <token>` sempre que aplicável:

- `listarOcorrencias({String? token})`: `GET /ocorrencias` (token opcional; quando enviado, o backend preenche `meu_voto` do usuário).
- `listarMinhasOcorrencias(String token)`: `GET /ocorrencias/minhas` (token obrigatório).
- `criarOcorrencia({..., required String token})`: `POST /ocorrencias` (`multipart/form-data`) com `Authorization: Bearer <token>`, campos `latitude`, `longitude`, `categoria_residuo`, `descricao` (fallback `"Foco de descarte irregular reportado via aplicativo"`) e arquivo `foto` com `MediaType` inferido (`image/jpeg`, `image/png`, `image/webp`, `image/heic`).
- `enviarValidacao({required int idOcorrencia, required bool lixoPresente, required String token})`: `POST /ocorrencias/{id}/validacao` com JSON `{"lixo_presente": lixoPresente}`.

### Tratamento Semântico de Status HTTP (`OcorrenciaApiException`)
- `e.isNaoAutorizado` (`statusCode == 401`): dispara limpeza de sessão local (`logout()`), `SnackBar` amigável e redirecionamento para `AuthScreen`.
- `e.isConflito` (`statusCode == 409`): indica que o usuário já votou naquela ocorrência; bloqueia os botões e exibe aviso informativo.

---

## Notas Relacionadas
- [[Contrato da API REST (EC2)]]
- [[Modelos e Configuracao]]
- [[Autenticacao, Drawer e Telas Complementares]]
