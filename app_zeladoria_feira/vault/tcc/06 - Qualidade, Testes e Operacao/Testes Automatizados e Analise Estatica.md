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
atualizado_em: 2026-12-04
---

# Testes Automatizados, Análise Estática e Padrão de Código

Voltar ao índice: [[00 - EcoMapeia (MOC)]]

## Verificações Executadas (`04/12/2026`)
- `flutter pub get` → **`Got dependencies!`** (código de saída `0`)
- `flutter analyze` → **`No issues found!`** (`0` erros, `0` warnings, `0` infos)
- `flutter build apk --release` → **`app-release.apk` (`51,78 MB`)** compilado com código `0`
- **Auditoria de código**: 17 arquivos `.dart` verificados com **zero comentários inline** e **zero dados mockados em produção**.

---

## Cobertura da Suíte de Testes (`test/`)

### 1. `test/ocorrencia_service_test.dart`
- **`UsuarioModel`**: parsing `fromJson`, geração de `iniciais` e `toJson`.
- **`AuthService`**: login em `/auth/login`, persistência e restauração via `SharedPreferences` e limpeza completa em `logout()`.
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

> [!note] Observação de ambiente Windows no `flutter test`
> Em sessões com proxy local ativo interceptando `127.0.0.1`, o binário `flutter_tester.exe` pode receber `HTTP 403` ao abrir o WebSocket local de execução de testes. Em terminal local sem interceptação de loopback, basta rodar `flutter test` normalmente.

---

## Notas Relacionadas
- [[Camada de Servico HTTP]]
- [[Runbook - Executar, Depurar e Validar no Celular]]
- [[Registro de Decisoes e Evolucao (Log)]]
