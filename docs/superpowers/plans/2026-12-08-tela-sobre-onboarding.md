# Tela Sobre o Aplicativo / Onboarding (EcoMapeia 1.0) — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Implementar o carrossel interativo de 3 slides fiel ao modelo `Tela Sobre Aplicativo.png` com exibição automática na primeira abertura do app e reabertura sob demanda pelo menu lateral "Sobre o EcoMapeia".

**Architecture:** Um serviço leve (`OnboardingService`) encapsula a persistência da flag `onboarding_visto_v1` em `SharedPreferences`. A tela `SobreOnboardingScreen` combina 3 ilustrações limpas em `assets/onboarding/` com uma camada nativa em Flutter (onda orgânica branca, ondas verdes de canto, `PageView`, indicadores animados e botão pill `#1B5E20`) responsiva para Android e Chrome. O `EcoMapeiaApp` em `lib/main.dart` decide a tela inicial no primeiro acesso, e o `AppDrawer` passa a abrir a mesma tela no modo informacional (`modoPrimeiroAcesso: false`).

**Tech Stack:** Flutter 3 / Dart 3, `material_ui`, `shared_preferences`, `flutter_test`.

**Spec:** `docs/superpowers/specs/2026-12-08-tela-sobre-onboarding-design.md`

## Global Constraints

- Identidade visual fiel a `app_zeladoria_feira/web/icons/Tela Sobre Aplicativo.png`: `#1B5E20` (primária/CTA), `#2E7D32` (apoio), `#163A24` (títulos), `#3D5245` (texto), `#EAF7EC` (fundo superior/desktop), `#B8E6BE` (ondas sutis de canto), `#FFFFFF` (painel inferior).
- Ilustrações em `assets/onboarding/` não podem conter moldura de celular, barra de status (`9:41`) nem botão `Pular >` desenhado na imagem.
- Textos dos 3 slides em português exatamente conforme a spec.
- Modo Visitante preservado: não exigir login ou alterar `FlutterSecureStorage`.
- Responsivo em mobile (`width <= 500`, 100% da tela com `SafeArea`) e telas largas/Chrome (`maxWidth: 430`, `maxHeight: 860`, centralizado sobre `#EAF7EC`).
- Todos os testes existentes (`widget_test.dart`, `security_test.dart`, `ocorrencia_service_test.dart`) e `flutter analyze` devem passar com 0 erros/avisos.

## Review Focus

- **Tela pequena (320×568 / fonte ampliada):** o painel inferior com textos e botão não pode causar `RenderFlex overflowed`; o conteúdo textual deve adaptar-se com segurança sem cortar o botão principal.
- **Toque duplo rápido em `Pular` ou `Começar`:** evitar chamadas concorrentes a `marcarComoVisualizado()` ou `Navigator.pushReplacement` duplicado usando guarda booleana `_concluindo`.
- **Falha ao carregar imagem asset (ex.: testes ou asset corrompido):** `Image.asset(..., errorBuilder: ...)` deve exibir fallback vetorial limpo com o tema verde do EcoMapeia sem lançar exceção.
- **Modo "Sobre o EcoMapeia" vs Primeiro Acesso:** no modo `modoPrimeiroAcesso: false`, tocar em `Fechar` ou `Voltar ao Mapa` deve apenas dar `Navigator.pop()` sem alterar a flag do onboarding nem recriar o `MapaPrincipalScreen`.
- **Leitura inicial do `SharedPreferences` em `main.dart`:** enquanto o `Future<bool>` carrega, exibir splash verde/logo sem piscar o mapa antes do onboarding, e em erro de leitura assumir `false` de forma segura.

---

### Task 1: Gerar os 3 assets limpos de ilustração e registrar no `pubspec.yaml`

**Files:**
- Create: `app_zeladoria_feira/assets/onboarding/slide_1_bem_vindo.png`
- Create: `app_zeladoria_feira/assets/onboarding/slide_2_registre.png`
- Create: `app_zeladoria_feira/assets/onboarding/slide_3_sustentavel.png`
- Modify: `app_zeladoria_feira/pubspec.yaml:68-70`

**Interfaces:**
- Consumes: `app_zeladoria_feira/web/icons/Tela Sobre Aplicativo.png` (referência visual)
- Produces: 3 assets PNG em `assets/onboarding/` registrados no `pubspec.yaml` sob `assets/onboarding/`

- [ ] **Step 1: Gerar as 3 ilustrações de topo via `image-generator` baseadas em `Tela Sobre Aplicativo.png`**

  Cada imagem gerada deve ser vertical/quadrada limpa (sem moldura de smartphone externo, sem relógio `9:41`, sem ícones de bateria/sinal, sem `Pular >`, sem área branca inferior de texto), contendo apenas a cena ilustrada superior correspondente:
  - `slide_1_bem_vindo.png`: folhas verdes nos cantos superiores, logo pino verde com folha branca, título "EcoMapeia", subtítulo "Mapeando hoje, por uma cidade mais limpa!", skyline urbano suave em verde e mapa dobrado 3D com pino verde central.
  - `slide_2_registre.png`: fundo menta/folhas/skyline verde, smartphone inclinado com mapa e pinos coloridos, card branco inclinado à esquerda com legenda (`Perigoso` vermelho, `Entulho` laranja, `Sucata` azul, `Eletrônico` roxo, `Orgânico` verde) e dois ícones de câmera à direita.
  - `slide_3_sustentavel.png`: fundo menta/folhas/skyline verde, escudo verde brilhante com check branco e folhas, card branco com ícones e textos ("Dicas de Educação Ambiental", "Saúde Única (Pessoas, Animais e Meio Ambiente)", "Conformidade com a ABNT e a LGPD") e lixeira verde de reciclagem no canto inferior direito.

- [ ] **Step 2: Inspecionar visualmente os 3 PNGs gerados com `read_file`**

  Confirmar fidelidade ao modelo, ortografia correta em português e ausência de moldura de celular ou texto `Pular >`. Regenerar qualquer imagem que apresente artefatos ou erros de grafia.

- [ ] **Step 3: Registrar `assets/onboarding/` em `app_zeladoria_feira/pubspec.yaml`**

  Adicionar `- assets/onboarding/` logo abaixo de `- assets/icon/ecomapeia_logo.png` em `flutter.assets`.

- [ ] **Step 4: Validar resolução de assets**

  Run: `Set-Location app_zeladoria_feira; flutter pub get`
  Expected: `exit code 0` sem avisos de asset inexistente.

---

### Task 2: Criar `OnboardingService` com persistência em `SharedPreferences` (TDD)

**Files:**
- Create: `app_zeladoria_feira/lib/services/onboarding_service.dart`
- Create: `app_zeladoria_feira/test/onboarding_service_test.dart`

**Interfaces:**
- Consumes: `package:shared_preferences/shared_preferences.dart`
- Produces:
  ```dart
  class OnboardingService {
    const OnboardingService();
    static const String chaveOnboardingVisto = 'onboarding_visto_v1';
    Future<bool> jaVisualizou();
    Future<void> marcarComoVisualizado();
  }
  ```

- [ ] **Step 1: Escrever o teste falhando em `app_zeladoria_feira/test/onboarding_service_test.dart`**

  ```dart
  import 'package:flutter_test/flutter_test.dart';
  import 'package:shared_preferences/shared_preferences.dart';
  import 'package:app_zeladoria_feira/services/onboarding_service.dart';

  void main() {
    test('retorna false quando onboarding ainda nao foi visualizado', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      const OnboardingService service = OnboardingService();
      expect(await service.jaVisualizou(), isFalse);
    });

    test('marca onboarding como visualizado e persiste true', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      const OnboardingService service = OnboardingService();
      await service.marcarComoVisualizado();
      expect(await service.jaVisualizou(), isTrue);
    });
  }
  ```

- [ ] **Step 2: Rodar o teste para confirmar que falha**

  Run: `Set-Location app_zeladoria_feira; flutter test test/onboarding_service_test.dart`
  Expected: FAIL por arquivo `onboarding_service.dart` inexistente.

- [ ] **Step 3: Implementar `OnboardingService` em `app_zeladoria_feira/lib/services/onboarding_service.dart`**

  Usar `SharedPreferences.getInstance()` em `jaVisualizou()` (retornando `prefs.getBool(chaveOnboardingVisto) ?? false`, com `try/catch` retornando `false` em falha) e `prefs.setBool(chaveOnboardingVisto, true)` em `marcarComoVisualizado()`.

- [ ] **Step 4: Rodar o teste para confirmar que passa**

  Run: `Set-Location app_zeladoria_feira; flutter test test/onboarding_service_test.dart`
  Expected: `All tests passed!`

---

### Task 3: Implementar `SobreOnboardingScreen` fiel ao modelo visual (TDD)

**Files:**
- Create: `app_zeladoria_feira/lib/screens/sobre_onboarding_screen.dart`
- Create: `app_zeladoria_feira/test/sobre_onboarding_screen_test.dart`

**Interfaces:**
- Consumes: `OnboardingService`, `assets/onboarding/slide_1_bem_vindo.png`, `assets/onboarding/slide_2_registre.png`, `assets/onboarding/slide_3_sustentavel.png`
- Produces:
  ```dart
  class SobreOnboardingScreen extends StatefulWidget {
    const SobreOnboardingScreen({
      super.key,
      this.modoPrimeiroAcesso = true,
      this.onboardingService = const OnboardingService(),
      this.onConcluir,
    });

    final bool modoPrimeiroAcesso;
    final OnboardingService onboardingService;
    final VoidCallback? onConcluir;
  }
  ```

- [ ] **Step 1: Escrever testes falhando em `app_zeladoria_feira/test/sobre_onboarding_screen_test.dart`**

  Cobrir:
  1. Renderiza Slide 1 (`Bem-vindo ao EcoMapeia!`, `Pular`, `Próximo`), avança para Slide 2 (`Registre e Colabore`), avança para Slide 3 (`Por uma Cidade Sustentável`, `Começar`) e ao tocar `Começar` grava `onboarding_visto_v1 = true` e invoca `onConcluir` uma única vez (inclusive sob toque duplo rápido).
  2. Ao tocar em `Pular` no Slide 1 em `modoPrimeiroAcesso: true`, grava `onboarding_visto_v1 = true` e invoca `onConcluir`.
  3. Em `modoPrimeiroAcesso: false`, exibe `Fechar` (topo) e `Voltar ao Mapa` no Slide 3, não altera `onboarding_visto_v1` e executa `Navigator.pop()` ao fechar.
  4. Renderiza sem `RenderFlex overflow` em viewport pequeno (`Size(320, 568)`) e em viewport desktop/Chrome (`Size(1280, 800)`).

- [ ] **Step 2: Rodar os testes para confirmar que falham**

  Run: `Set-Location app_zeladoria_feira; flutter test test/sobre_onboarding_screen_test.dart`
  Expected: FAIL por `sobre_onboarding_screen.dart` inexistente.

- [ ] **Step 3: Implementar `SobreOnboardingScreen` em `app_zeladoria_feira/lib/screens/sobre_onboarding_screen.dart`**

  Detalhes fixados pela spec:
  - Dados imutáveis dos 3 slides em classe privada `_SlideOnboardingData` com textos exatos da spec e caminhos `assets/onboarding/slide_1_bem_vindo.png`, `slide_2_registre.png`, `slide_3_sustentavel.png`.
  - Layout responsivo via `LayoutBuilder`: em `constraints.maxWidth > 500`, centralizar em container `maxWidth: 430`, `maxHeight: 860`, `BorderRadius.circular(28)` e sombra suave sobre fundo `#EAF7EC`; em mobile, tela cheia.
  - Topo (~55%): `PageView.builder` exibindo a arte de cada slide (`BoxFit.cover`, `Alignment.topCenter`, `errorBuilder` com fallback verde + ícone) + botão flutuante superior direito no `SafeArea` (`Pular >` ou `Fechar`, com badge discreto `Versão 1.0` no canto superior esquerdo quando `modoPrimeiroAcesso == false`).
  - Base (~45%): `ClipPath` com `_OndaOrganicaClipper` (curva suave ascendente da esquerda para direita inspirada no modelo) em branco `#FFFFFF` + `_OndasCantoPainter` nos cantos inferiores em `#B8E6BE`, título `#163A24` (`24sp`, `w800`, `-0.4`), descrição `#3D5245` (`15sp`, `height: 1.45`), indicadores clicáveis de 3 pontos (`#1B5E20` ativo, `#CBD5E1` inativo) e botão pill `#1B5E20` altura `54` (`Próximo` + `Icons.arrow_forward` nos slides 0 e 1; `Icons.check` + `Começar` ou `Voltar ao Mapa` no slide 2).
  - Guarda booleana `_concluindo` para prevenir double-tap em `_finalizar()`.

- [ ] **Step 4: Rodar os testes para confirmar que passam**

  Run: `Set-Location app_zeladoria_feira; flutter test test/sobre_onboarding_screen_test.dart`
  Expected: `All tests passed!`

---

### Task 4: Integrar gate de primeira abertura em `main.dart` e "Sobre o EcoMapeia" no `AppDrawer` + `MapaPrincipalScreen`

**Files:**
- Modify: `app_zeladoria_feira/lib/main.dart`
- Modify: `app_zeladoria_feira/lib/widgets/app_drawer.dart`
- Modify: `app_zeladoria_feira/lib/screens/mapa_principal_screen.dart`
- Modify: `app_zeladoria_feira/test/sobre_onboarding_screen_test.dart`

**Interfaces:**
- Consumes: `OnboardingService`, `SobreOnboardingScreen`
- Produces:
  - `EcoMapeiaApp({super.key, this.onboardingService = const OnboardingService(), this.homeBuilder})`
  - `AppDrawer` com callback opcional `Future<void> Function()? onAbrirSobre` (fallback padrão abrindo `SobreOnboardingScreen(modoPrimeiroAcesso: false)` via `Navigator.of(context).push`)

- [ ] **Step 1: Adicionar testes de fluxo completo em `app_zeladoria_feira/test/sobre_onboarding_screen_test.dart`**

  Cobrir:
  1. `EcoMapeiaApp` com `SharedPreferences` vazio abre primeiro em `SobreOnboardingScreen` (`Bem-vindo ao EcoMapeia!`) e ao tocar `Pular` navega para o destino (`homeBuilder`), salvando `onboarding_visto_v1 = true`.
  2. `EcoMapeiaApp` com `onboarding_visto_v1: true` abre direto no destino sem exibir `SobreOnboardingScreen`.
  3. Ao abrir o `Drawer` na `MapaPrincipalScreen` e tocar em `Sobre o EcoMapeia`, abre `SobreOnboardingScreen` (`Bem-vindo ao EcoMapeia!`, `Fechar`), e ao tocar em `Fechar` retorna para `MapaPrincipalScreen`.

- [ ] **Step 2: Rodar testes para confirmar falha antes da integração**

  Run: `Set-Location app_zeladoria_feira; flutter test test/sobre_onboarding_screen_test.dart`
  Expected: FAIL nos novos testes de integração.

- [ ] **Step 3: Atualizar `lib/main.dart`, `lib/widgets/app_drawer.dart` e `lib/screens/mapa_principal_screen.dart`**

  - Em `lib/main.dart`: adicionar `onboardingService` e `homeBuilder` opcionais em `EcoMapeiaApp`; usar widget `_InicializadorEcoMapeia` que lê `onboardingService.jaVisualizou()` no `initState()`, exibe splash verde suave com `ecomapeia_logo.png` enquanto carrega, e renderiza `SobreOnboardingScreen(modoPrimeiroAcesso: true, ...)` (trocando para `MapaPrincipalScreen` ao concluir) ou `MapaPrincipalScreen` direto.
  - Em `lib/widgets/app_drawer.dart`: substituir `_exibirDialogoSobre` pela abertura de `SobreOnboardingScreen(modoPrimeiroAcesso: false)` (via `onAbrirSobre` se fornecido ou `Navigator.of(context).push`), fechando o Drawer antes.
  - Em `lib/screens/mapa_principal_screen.dart`: adicionar `_abrirSobre()` e passar `onAbrirSobre: _abrirSobre` ao `AppDrawer`.

- [ ] **Step 4: Rodar verificação completa (`flutter analyze` e toda a suíte `flutter test`)**

  Run: `Set-Location app_zeladoria_feira; flutter analyze; flutter test`
  Expected: `No issues found!` e `All tests passed!`.

- [ ] **Step 5: Verificação visual ao vivo no Chrome**

  Fazer hot restart (`R`) no processo `flutter run -d chrome` ativo (ou reiniciar se necessário) para o usuário visualizar imediatamente o carrossel na primeira abertura e pelo menu "Sobre o EcoMapeia".
