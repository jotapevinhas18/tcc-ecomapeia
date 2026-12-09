# Design — Reestruturação Completa do Aplicativo em 4 Abas (Início, Mapa, Histórico e Configurações)

**Data:** 2026-12-08  
**Branch:** `Joao`  
**Referências visuais:**
- Imagem 1: `Tela inicial do EcoMapeia no mapa` (Aba Início)
- Imagem 2: `Telas Mapa- Historico- Configurações do EcoMapeia` (Abas Mapa, Histórico e Configurações)

---

## 1. Intenção e Propósito

Evoluir a interface principal do **EcoMapeia 1.0** para uma arquitetura moderna de **4 abas inferiores** (**Início**, **Mapa**, **Histórico** e **Configurações**), fiel à identidade visual botânica/cívica das imagens de referência, conectando integralmente todas as funcionalidades reais do aplicativo (API REST, mapa OpenStreetMap, fluxo de denúncia em 3 cliques, validação comunitária anti-viés, segurança OWASP MASVS e LGPD).

---

## 2. Objetivos, Não-Objetivos e Restrições

- **Objetivos:**
  - Implementar navegação inferior persistente com 4 abas (**Início**, **Mapa**, **Histórico**, **Configurações**) mantendo estado compartilhado de ocorrências, autenticação e GPS entre as abas.
  - Reproduzir fielmente os elementos visuais dos modelos: cabeçalho verde-floresta curvo com folhagens sutis e logo **Eco**`Mapeia`, pinos em formato de gota (*teardrop*) coloridos com ícones das 5 categorias, onda orgânica de transição entre o mapa e o painel inferior da aba Início, busca + legenda clicável no Mapa, abas segmentadas (`Todas` / `Minhas` / `Validadas`) no Histórico e cards de preferências persistentes nas Configurações.
  - Preservar integralmente o **Modo Visitante**, o fluxo de autenticação sob demanda (`AuthScreen`), o bloqueio de Fake GPS (`SegurancaValidators`), o armazenamento criptografado (`FlutterSecureStorage`) e a regra **anti-viés** (nunca exibir contadores públicos de votos).
  - Manter layout responsivo tanto no Android quanto no Chrome desktop (container proporcional elegante ou fluido sem overflow).
- **Não-objetivos:**
  - Não alterar endpoints ou contratos da API REST (`http://18.217.178.170:8000`).
  - Não criar notificações push nativas de backend (o sino exibe um painel in-app com alertas/novidades recentes das ocorrências carregadas; o switch de Notificações persiste a preferência localmente via `SharedPreferences`).
- **Restrições reais da API:**
  - `OcorrenciaModel` não possui campo separado de nome de rua; nos cards do **Histórico** exibiremos a descrição sanitizada (ou coordenadas formatadas quando genérica) acompanhada da data/hora real (`dataHoraRegistro`).
  - Na aba **Validadas** do Histórico exibiremos as ocorrências validadas pelo próprio cidadão (`meuVoto != null`) ou com status concluído (`RECOLHIDO`/`COLETADO`), preservando a política anti-viés.

---

## 3. Abordagens Consideradas

| Abordagem | Trade-offs | Decisão |
| :--- | :--- | :--- |
| **A. Shell modular de 4 abas (`EcoMapeiaShellScreen` + 4 abas dedicadas + componentes compartilhados + `ConfiguracoesService`)** | Mantém cada aba pequena, testável e fácil de manter; compartilha uma única instância de `AuthService`, `OcorrenciaService`, lista de ocorrências e estado GPS sem recarregar a API ao trocar de aba. Preserva `MapaPrincipalScreen` intacto para retrocompatibilidade dos testes de segurança existentes. | **Escolhida** |
| **B. Reescrever tudo dentro de `MapaPrincipalScreen` (arquivo monolítico de 1800+ linhas)** | Alto risco de regressão, difícil manutenção e acoplamento excessivo em um único widget. | Descartada |

---

## 4. Especificação Visual (`frontend-design`)

### Paleta de Cores (tokens)
- `ecoHeaderDark` (`#114B1F`): topo do cabeçalho curvo.
- `ecoForest` (`#1B5E20`): cor primária, botão CTA, aba ativa e switches.
- `ecoLimeBrand` (`#84E157`): destaque da palavra `"Mapeia"` no cabeçalho (`Eco` branco + `Mapeia` verde-limão).
- `ecoWaveLight` (`#43A047` / `#81C784`): camada orgânica curva abaixo do cabeçalho e silhueta urbana/folhas sobre a borda do mapa.
- `ecoMintTile` (`#E6F4E7`): fundo dos 4 atalhos rápidos (`Guia Ambiental`, `Minha Conta`, `Canais Úteis`, `Sobre o App`).
- `ecoSurface` (`#F4F8F4`): fundo suave das telas Histórico e Configurações.
- `ecoCard` (`#FFFFFF`): cards elevados com bordas arredondadas (`16–20px`) e sombra sutil (`alpha 0.06`).
- `ecoInk` (`#163A24`) e `ecoInkMuted` (`#4B6354`): tipografia principal e secundária de alto contraste.
- Cores das 5 categorias nos pinos em gota e badges:
  - Perigoso / Biológico: `#DC2626`
  - Entulho: `#F59E0B`
  - Sucata: `#2563EB`
  - Eletrônico: `#7E22CE`
  - Orgânico: `#16A34A`

### Telas e Componentes

1. **Barra de Navegação Inferior (`_EcoBottomNavBar`)**
   - Fundo branco, borda superior sutil, 4 itens: **Início**, **Mapa**, **Histórico**, **Configurações**.
   - Item ativo em `#1B5E20` com barra indicadora verde inferior (`3px` de altura) igual aos modelos.

2. **Aba 1 — Início (`lib/screens/tabs/inicio_tab.dart`)**
   - Cabeçalho curvo verde-floresta com logo pino+folha, **Eco**`Mapeia`, subtítulo *"Mapeando por uma cidade mais limpa!"*, botão sino (com ponto vermelho quando há ocorrências pendentes) e botão perfil circular.
   - Área de mapa interativo (`FlutterMap`) com pinos em gota coloridos, indicador azul do usuário, pill superior esquerda `Sua localização / Feira de Santana - BA`, botões flutuantes à direita (Legenda/Camadas e Centralizar GPS) e borda inferior curva com folhagens e silhueta urbana.
   - Painel branco inferior:
     - Bloco introdutório: ícone folha + *"Juntos por uma cidade mais verde!"* + texto descritivo à esquerda; divisor vertical + ícone globo/folha + *"Saúde Única — Pessoas • Animais • Meio Ambiente"* à direita.
     - Botão CTA escuro `#14532D` full-width: ícone câmera + **"Registrar Ocorrência"** / *"Tire uma foto e denuncie um foco de lixo"* + `>`.
     - Grade de 4 atalhos `#E6F4E7`: **Guia Ambiental** (`AjudaScreen`), **Minha Conta** (`ContaScreen` / `AuthScreen`), **Canais Úteis** (`ContatosScreen`), **Sobre o App** (`SobreOnboardingScreen(modoPrimeiroAcesso: false)`).

3. **Aba 2 — Mapa (`lib/screens/tabs/mapa_tab.dart`)**
   - Cabeçalho curvo verde-floresta: logo + **EcoMapeia** / *"Mapa de Ocorrências"* + botão sino/atualizar.
   - Mapa `FlutterMap` em tela cheia com:
     - Barra de busca flutuante superior `Buscar no mapa...` (filtra ocorrências em tempo real por categoria, descrição ou status).
     - Coluna direita de botões flutuantes: Filtro avançado, Centralizar GPS, Alternar Legenda.
     - Card flutuante de legenda interativa no canto inferior esquerdo (`Perigoso`, `Entulho`, `Sucata`, `Eletrônico`, `Orgânico`, com ponto colorido + seta `>`): tocar filtra os pinos no mapa e destaca a categoria selecionada; tocar novamente limpa o filtro.
     - Botão pill inferior full-width `[Câmera] Registrar Ocorrência`.

4. **Aba 3 — Histórico (`lib/screens/tabs/historico_tab.dart`)**
   - Cabeçalho verde-floresta com seta voltar (retorna à aba Início), título **Histórico** e botão filtro (funil) por categoria/status.
   - Seletor segmentado de 3 abas dentro do container branco arredondado: **Todas** | **Minhas** | **Validadas**.
   - Lista com `RefreshIndicator` e cards ricos por ocorrência:
     - Miniatura arredondada da foto S3 (com fallback elegante da categoria).
     - Ícone + nome da categoria + badge de status colorido (`Pendente`, `Resolvido`, `Em análise`/`Em rota`, `Cancelado`).
     - Descrição/localização e data/hora (`dataHoraRegistro`) + chevron `>` abrindo `DetalhesOcorrenciaSheet`.
   - Na aba **Minhas** em Modo Visitante, exibe card amigável convidando a entrar/criar conta.

5. **Aba 4 — Configurações (`lib/screens/tabs/configuracoes_tab.dart`)**
   - Cabeçalho curvo verde-floresta com logo + **EcoMapeia** + sino e folhas sutis à direita.
   - Título **Configurações** + *"Personalize sua experiência"*.
   - Card de perfil (nome/e-mail real quando logado, ou *"Modo Visitante — Entrar ou criar conta"* quando deslogado).
   - Card de preferências com switches verdes persistidos em `SharedPreferences` (`ConfiguracoesService`):
     - **Notificações** (*Receba alertas de novas ocorrências*)
     - **Uso de Localização** (*Permita o uso do GPS para registrar ocorrências*)
   - Card institucional/suporte:
     - **Privacidade e Segurança** (*Seus dados protegidos (LGPD)*) → abre modal informativo sobre LGPD & OWASP MASVS.
     - **Sobre o EcoMapeia** (*Versão 1.0*) → abre `SobreOnboardingScreen(modoPrimeiroAcesso: false)`.
     - **Ajuda e Suporte** (*Tire suas dúvidas*) → abre `AjudaScreen`.
     - **Compartilhar o App** (*Ajude a tornar sua cidade mais limpa*) → copia mensagem de compartilhamento e exibe confirmação.
   - Botão inferior **Sair da Conta** (com confirmação) quando autenticado, ou **Entrar ou Criar Conta** quando visitante.

---

## 5. Arquitetura e Arquivos

- **Criar:**
  - `lib/services/configuracoes_service.dart` (persistência de preferências de notificações e GPS via `SharedPreferences`)
  - `lib/widgets/eco_header_curvo.dart` (cabeçalho verde-floresta curvo reutilizável + pino em gota `EcoMarcadorGota`)
  - `lib/screens/tabs/inicio_tab.dart`
  - `lib/screens/tabs/mapa_tab.dart`
  - `lib/screens/tabs/historico_tab.dart`
  - `lib/screens/tabs/configuracoes_tab.dart`
  - `lib/screens/eco_mapeia_shell_screen.dart` (shell de 4 abas gerenciando estado compartilhado de `AuthService`, `OcorrenciaService`, ocorrências, GPS e fluxo de denúncia)
  - `test/configuracoes_service_test.dart`
  - `test/eco_mapeia_shell_test.dart`
- **Modificar:**
  - `lib/main.dart` (após onboarding, abre `EcoMapeiaShellScreen` em vez da antiga `MapaPrincipalScreen` de tela única)
  - `lib/constants/categorias_residuos.dart` (adicionar getter `nomeCurto` — `Perigoso`, `Entulho`, `Sucata`, `Eletrônico`, `Orgânico` — para consistência com os cards e legenda dos modelos sem quebrar títulos completos existentes)

---

## 6. Validação

- Testes TDD cobrindo `ConfiguracoesService`, navegação entre as 4 abas, atalhos do Início, busca/filtro por legenda no Mapa, abas Todas/Minhas/Validadas no Histórico, switches e LGPD/Sobre/Logout em Configurações, e responsividade sem overflow.
- `flutter analyze`, `flutter test` e visualização ao vivo no Chrome.
