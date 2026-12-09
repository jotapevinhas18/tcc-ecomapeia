---
name: tdd-bugfix-e-desenvolvimento
description: >-
  Guides agents to fix bugs, errors, regressions, and build new features in the
  EcoMapeia Flutter project using strict Test-Driven Development (TDD). Use this
  skill whenever diagnosing or fixing any bug, unexpected behavior, crash,
  layout overflow, or implementing new application logic or UI behavior.
---

# Skill de TDD — Correção de Bugs e Desenvolvimento (EcoMapeia)

Esta skill estabelece o fluxo obrigatório de **Test-Driven Development (TDD)** para corrigir erros e desenvolver novas funcionalidades no repositório **EcoMapeia 1.0** (`app_zeladoria_feira/`).

**Princípio central:** nenhum bug é corrigido e nenhuma regra nova é entregue sem um teste automatizado que falhou primeiro pelo motivo esperado e passou após a implementação.

---

## Fluxo Obrigatório para Correção de Erros e Bugs (7 Etapas)

Siga rigorosamente as 7 etapas na ordem abaixo, sem pular validações:

### 1. Identificação
- Leia o `AGENTS.md` e os documentos relevantes em `docs/` antes de editar código.
- Inspecione o stack trace, os logs e o código-fonte envolvido em `app_zeladoria_feira/lib/`.
- Identifique a **causa raiz provável** (não apenas o sintoma visual).

### 2. Reprodução
- Escolha o nível de teste mais direto para o problema:
  - **Regra de negócio, parser, validador ou serviço:** teste unitário em `app_zeladoria_feira/test/*_test.dart`.
  - **Layout, overflow, navegação, double-tap ou fluxo de tela:** `testWidgets` em `app_zeladoria_feira/test/*_test.dart`.
- Escreva um teste focado que reproduza exatamente a condição de falha (ex.: viewport `Size(320, 568)` com `TextScaler.linear(1.5)`, duplo clique, resposta `HTTP 401`/`409`, `isMocked: true`, ou erro de rede).

### 3. Falha (RED)
- Execute o teste recém-criado dentro de `app_zeladoria_feira/`:
  ```powershell
  flutter test test/<arquivo_de_teste>.dart
  ```
- **Confirme na saída real que o teste falha pelo motivo esperado.**
- Se o teste passar antes da correção, ele não reproduz o bug: revise o teste antes de mexer no código de produção.

### 4. Correção (GREEN)
- Implemente a **menor alteração limpa e necessária** para eliminar a causa raiz, respeitando a arquitetura e as regras de segurança do projeto (`SegurancaValidators`, `FlutterSecureStorage`, regra anti-viés e LGPD).
- Evite refatorações paralelas fora do escopo do bug durante esta etapa.

### 5. Validação
- Reexecute o teste criado na etapa 2:
  ```powershell
  flutter test test/<arquivo_de_teste>.dart
  ```
- Confirme que o teste passa sem exceções nem avisos inesperados.

### 6. Regressão
- Execute análise estática e a suíte de testes relacionada (e a suíte geral) para garantir que nenhuma outra funcionalidade foi afetada:
  ```powershell
  flutter analyze
  flutter test
  ```
- `flutter analyze` deve retornar `No issues found!`.
- Qualquer falha encontrada deve ser investigada ou reportada explicitamente com nome do teste e causa.

### 7. Documentação
- Se a correção alterou comportamentos, regras de negócio, contratos de API, estrutura de arquivos ou limitações conhecidas:
  - Atualize o documento correspondente em `docs/` (`arquitetura.md`, `dominio-e-regras.md`, `api-e-seguranca.md` ou `desenvolvimento-e-testes.md`).
  - Se arquivos relevantes foram criados, movidos ou removidos, sincronize os mapas do [`AGENTS.md`](../../../AGENTS.md).

---

## Aplicando TDD em Novas Funcionalidades

Ao criar novas funcionalidades, serviços ou telas, aplique o ciclo **RED → GREEN → REFACTOR**:

1. **Planeje a interface mínima:** consulte `AGENTS.md` e `docs/arquitetura.md` para alinhar nomes, camadas e responsabilidades.
2. **RED:** escreva primeiro os testes dos requisitos principais e casos de borda (ex.: Modo Visitante, `320×568` / fonte ampliada, double-tap, falha de rede/imagem). Execute `flutter test` e veja falhar.
3. **GREEN:** escreva o código mínimo e idiomático para fazer todos os testes passarem.
4. **REFACTOR:** limpe duplicações e melhore legibilidade mantendo todos os testes verdes e `flutter analyze` zerado.
5. **Documente:** atualize `docs/` e os mapas do `AGENTS.md`.

---

## Padrões de Teste do Projeto EcoMapeia

Use os utilitários já adotados na suíte em `app_zeladoria_feira/test/`:

- **Preferências locais:** `SharedPreferences.setMockInitialValues(<String, Object>{});`
- **Armazenamento seguro:** `FlutterSecureStorage.setMockInitialValues(<String, String>{});`
- **Requisições HTTP:** `MockClient` (`package:http/testing.dart`) injetado em `AuthService(client: mock)` e `OcorrenciaService(client: mock)`.
- **Responsividade e acessibilidade:** configurar `tester.view.physicalSize`, `tester.view.devicePixelRatio = 1.0`, `addTearDown(tester.view.reset)` e `MediaQueryData(textScaler: TextScaler.linear(1.5))`, validando `expect(tester.takeException(), isNull)`.

---

## Checklist Rápido Antes de Concluir

- [ ] Causa raiz identificada no código real?
- [ ] Teste reproduziu o problema e **falhou antes** da correção (RED)?
- [ ] Correção mínima aplicada e teste **passou depois** (GREEN)?
- [ ] `flutter analyze` retornou `No issues found!`?
- [ ] Testes de regressão executados e resultado verificado?
- [ ] Documentação em `docs/` e mapas em `AGENTS.md` atualizados (se aplicável)?
