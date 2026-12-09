# EcoMapeia 4 Abas (Início, Mapa, Histórico, Configurações) — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** Reestruturar a interface principal do EcoMapeia em 4 abas inferiores (**Início**, **Mapa**, **Histórico**, **Configurações**) fiéis às imagens de referência, conectadas à API real, segurança OWASP MASVS e LGPD.

**Architecture:** `EcoMapeiaShellScreen` gerencia o estado compartilhado (`AuthService`, `OcorrenciaService`, `ConfiguracoesService`, ocorrências, GPS e fluxo de denúncia em 3 cliques) e renderiza as 4 abas modulares (`InicioTab`, `MapaTab`, `HistoricoTab`, `ConfiguracoesTab`) com componentes visuais compartilhados (`EcoHeaderCurvo`, `EcoMarcadorGota`, `EcoOndaMapaPainter`). Em `main.dart`, após o onboarding, o app abre `EcoMapeiaShellScreen`. `MapaPrincipalScreen` é preservada intacta para compatibilidade dos testes existentes.

**Tech Stack:** Flutter 3 / Dart 3, `material_ui`, `flutter_map`, `latlong2`, `geolocator`, `image_picker`, `shared_preferences`, `flutter_test`.

**Spec:** `docs/superpowers/specs/2026-12-08-app-shell-4-abas-design.md`

## Global Constraints
- Paleta fiel aos modelos: `#114B1F`/`#1B5E20` (cabeçalho/CTA), `#84E157` (Mapeia), `#E6F4E7` (atalhos), `#F4F8F4` (fundo), `#FFFFFF` (cards), `#163A24`/`#4B6354` (textos).
- Modo Visitante preservado (zero barreira na entrada); regra anti-viés preservada (nunca exibir contadores/porcentagens de votos públicos).
- Em telas largas (Chrome desktop `width > 560`), renderizar o shell em moldura mobile limpa (`maxWidth: 440`) sobre fundo `#E6F3E8` para fidelidade visual sem distorcer os cards/mapa; no Android ocupa 100% da tela.
- `flutter analyze` com 0 issues e todos os novos testes passando.

## Review Focus
- Overflow em telas estreitas (`320×568`) ou com fonte ampliada (`textScaler: 1.5`) nos 4 atalhos do Início, cabeçalhos, cards do Histórico e barra inferior.
- Preservação do estado (aba ativa, busca, filtro de categoria) ao redimensionar a janela no Chrome.
- Modo Visitante na aba **Minhas** do Histórico e no card de perfil em **Configurações** (nunca exibir dados vazios ou erros HTTP 401 sem tratamento).
- Guardas contra double-tap ao acionar **Registrar Ocorrência**, logout ou troca rápida de abas.
- Fallback limpo quando imagens S3 falham ao carregar ou a lista de ocorrências está vazia.

---

### Task 1: `ConfiguracoesService` + `CategoriasResiduos.nomeCurto` (TDD)
- Create: `app_zeladoria_feira/lib/services/configuracoes_service.dart`, `app_zeladoria_feira/test/configuracoes_service_test.dart`
- Modify: `app_zeladoria_feira/lib/constants/categorias_residuos.dart`
- Steps: escrever testes falhando → verificar RED → implementar `ConfiguracoesService` e `nomeCurto` → verificar GREEN.

### Task 2: Componentes visuais compartilhados (`EcoHeaderCurvo`, `EcoMarcadorGota`, `EcoOndaMapaPainter`)
- Create: `app_zeladoria_feira/lib/widgets/eco_header_curvo.dart`
- Inclui: cabeçalho verde curvo com logo pino+folha, `Eco` branco + `Mapeia` verde-limão, subtítulo opcional, botão voltar opcional, sino com ponto vermelho, avatar perfil opcional; pino em gota `EcoMarcadorGota` fiel aos modelos; silhueta urbana/folhas na transição do mapa para o painel inferior.

### Task 3: Abas `InicioTab` e `MapaTab`
- Create: `app_zeladoria_feira/lib/screens/tabs/inicio_tab.dart`, `app_zeladoria_feira/lib/screens/tabs/mapa_tab.dart`

### Task 4: Abas `HistoricoTab` e `ConfiguracoesTab`
- Create: `app_zeladoria_feira/lib/screens/tabs/historico_tab.dart`, `app_zeladoria_feira/lib/screens/tabs/configuracoes_tab.dart`

### Task 5: `EcoMapeiaShellScreen`, integração em `main.dart` e testes completos (TDD)
- Create: `app_zeladoria_feira/lib/screens/eco_mapeia_shell_screen.dart`, `app_zeladoria_feira/test/eco_mapeia_shell_test.dart`
- Modify: `app_zeladoria_feira/lib/main.dart`
- Steps: escrever testes de widget cobrindo as 4 abas, filtros, busca, configurações e responsividade → verificar RED → implementar `EcoMapeiaShellScreen` + `main.dart` → verificar GREEN.

### Task 6: Revisão final (Superpowers), verificação completa e execução ao vivo no Chrome
- Rodar `flutter analyze`, `flutter test`, revisão por subagente Pro, corrigir achados críticos/importantes com TDD e subir `flutter run -d chrome`.

