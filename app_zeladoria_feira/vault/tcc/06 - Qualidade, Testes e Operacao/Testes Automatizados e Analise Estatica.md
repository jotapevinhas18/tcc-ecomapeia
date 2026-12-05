---
tags:
  - ecomapeia
  - testes
  - flutter-analyze
  - qualidade
setor: qualidade-e-operacao
arquivos_fonte:
  - app_zeladoria_feira/test/ocorrencia_service_test.dart
  - app_zeladoria_feira/test/widget_test.dart
  - app_zeladoria_feira/test/security_test.dart
atualizado_em: 2026-12-05
---

# Testes Automatizados, Análise Estática e Padrão de Código

Voltar ao índice: [[00 - EcoMapeia (MOC)]]

## Verificações Executadas (`05/12/2026`)
- `flutter pub get` → **`Got dependencies!`** (código de saída `0`)
- `flutter analyze` → **`No issues found!`** (`0` erros, `0` warnings, `0` infos)
- `flutter_dart-mcp-server analyze_files` → **`No errors`**
- **Auditoria de código**: todos os arquivos `.dart` em `lib/` e `test/` verificados com **zero comentários inline**, **zero chamadas `print`/`debugPrint`** e **zero dados mockados em produção**.

---

## Cobertura da Suíte de Testes (`test/`)

### 1. `test/ocorrencia_service_test.dart`
- **`UsuarioModel`**: parsing `fromJson`, geração de `iniciais` e `toJson`.
- **`AuthService`**: login em `/auth/login`, persistência e restauração criptografada via `FlutterSecureStorage` e limpeza completa em `logout()`.
- **`OcorrenciaModel`**: parsing de `meu_voto` e atualização imutável via `copyWith` (`limparMeuVoto`).
- **`CategoriasResiduos`**: verificação das 5 categorias e flag `altoRisco` (`true` apenas em `BIOLOGICO` e `ELETRONICO`).
- **`OcorrenciaService`**:
  - `listarMinhasOcorrencias` com header `Authorization: Bearer <token>` e decodificação UTF-8.
  - `criarOcorrencia` enviando Bearer token, campos multipart e descrição padrão quando vazia.
  - `enviarValidacao` tratando sucesso `HTTP 200` (`COLETADO`) e conflito `HTTP 409` (`isConflito`).

### 2. `test/widget_test.dart`
- **`MapaPrincipalScreen` + `AppDrawer` + Barreira Inteligente**: abertura sem login, exibição de `"Modo Visitante"` no Drawer e redirecionamento para `AuthScreen` com banner contextual ao tocar em `"Denunciar Foco"`.
- **`DetalhesOcorrenciaSheet` (Alerta + Anti-Viés)**: exibição do *Alerta de Risco (NBR 10.004)* para `BIOLOGICO`, ocultação da seção de validação para visitante e confirmação individual pós-voto para usuário autenticado sem contadores públicos.
- **`NovaDenunciaSheet`**: seleção manual de categoria e envio com token JWT retornando `ResultadoNovaDenuncia.enviada`.
- **`AjudaScreen`, `ContatosScreen` e `ContaScreen`**: renderização do guia de Saúde Única, canais Fala Feira `156` / suporte e histórico vazio de *"Minhas Denúncias"*.
- **`AuthScreen` (Política de Senha e Retrocompatibilidade)**: valida rejeição de senhas fracas no cadastro (`< 8` caracteres, sem maiúscula, sem minúscula ou sem caractere especial), aprovação de senha forte (`Eco@2026`) e login normal de contas antigas com senhas legadas (`123456`).

### 3. `test/security_test.dart` (Suíte AppSec / OWASP MASVS)
- **Validação de entrada e proteção de campos sensíveis**: limites de tamanho (`nome <= 120`, `email <= 180`, `senha <= 128`), bloqueio de apenas espaços/caracteres de controle e verificação de `obscureText: true`, `enableSuggestions: false` e `autocorrect: false` nos campos de senha.
- **Armazenamento seguro (`MASVS-STORAGE`)**: persistência do `access_token` em `FlutterSecureStorage` e remoção automática de chaves legadas em texto puro no `SharedPreferences`.
- **Guardas de acesso client-side**: rejeição de chamadas sem token em `OcorrenciaService` (`401`), redirecionamento automático de visitantes em `ContaScreen` e ocultação dos botões de validação em `DetalhesOcorrenciaSheet`.
- **Integridade geográfica e Anti-Fake GPS**: rejeição de `(0.0, 0.0)`, `NaN`, `Infinity` e coordenadas fora de faixa, além de bloqueio completo da denúncia quando `Position.isMocked == true`.
- **Upload seguro e sanitização**: whitelist das 5 categorias, limite de `255` caracteres na descrição e bloqueio de arquivos inexistentes, vazios (`0 B`), com extensão inválida (`.exe`) ou maiores que `5 MB`.
- **Ciclo de vida `HTTP 401`, conflito `HTTP 409`, double-tap e anti-viés**: limpeza automática de sessão em `401`, trava de voto em `409`, mascaramento de erros `HTTP 500`/SQL/stack traces, prevenção de requisições duplicadas em duplo toque rápido e whitelist de esquemas `tel:`/`mailto:` e fotos S3.

> [!note] Observação de ambiente Windows no `flutter test`
> Em sessões com proxy local ativo interceptando `127.0.0.1`, o binário `flutter_tester.exe` pode receber `HTTP 403` ao abrir o WebSocket local de execução de testes. Em terminal local sem interceptação de loopback, basta rodar `flutter test` normalmente.

---

## Notas Relacionadas
- [[Auditoria de Seguranca (OWASP MASVS)]]
- [[Camada de Servico HTTP]]
- [[Runbook - Executar, Depurar e Validar no Celular]]
- [[Registro de Decisoes e Evolucao (Log)]]
