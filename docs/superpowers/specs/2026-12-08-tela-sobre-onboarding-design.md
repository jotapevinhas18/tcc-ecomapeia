# Design — Tela Sobre o Aplicativo / Onboarding (EcoMapeia 1.0)

**Data:** 2026-12-08  
**Branch:** `Joao`  
**Referência visual:** `app_zeladoria_feira/web/icons/Tela Sobre Aplicativo.png`

---

## 1. Intenção e Propósito

Criar um carrossel interativo de **3 slides** fiel ao modelo visual **Tela Sobre Aplicativo** para:
1. **Primeira abertura após instalação:** apresentar rapidamente o propósito do EcoMapeia, o fluxo de denúncia em 3 cliques e os pilares de Educação Ambiental, Saúde Única, ABNT e LGPD antes do primeiro acesso ao mapa.
2. **Acesso sob demanda ("Sobre o EcoMapeia"):** substituir o `AlertDialog` textual atual no menu lateral (`AppDrawer`) por esta mesma experiência visual sempre que o usuário quiser tirar dúvidas sobre como o aplicativo funciona.

---

## 2. Objetivos, Não-Objetivos e Anti-Objetivos

- **Objetivos:**
  - Reproduzir fielmente a identidade, composição, ondas orgânicas, paleta, textos e botões do modelo `Tela Sobre Aplicativo.png`.
  - Persistir a visualização inicial em `SharedPreferences` (`onboarding_visto_v1`), evitando reexibição nas aberturas seguintes.
  - Permitir reabrir a tela pelo item **"Sobre o EcoMapeia"** no `AppDrawer`.
  - Funcionar com excelente leitura tanto em dispositivos Android quanto no navegador Chrome (layout responsivo).
  - Manter 100% de compatibilidade com os testes existentes (`widget_test.dart`, `security_test.dart`, `ocorrencia_service_test.dart`).
- **Não-objetivos:**
  - Não exigir login/cadastro durante o onboarding (preserva o Modo Visitante).
  - Não alterar endpoints de API ou armazenamento seguro de tokens (`FlutterSecureStorage`).
- **Anti-objetivos:**
  - Não exibir moldura de celular, barra de status (`9:41`) ou botões falsos desenhados dentro da imagem de fundo.
  - Não distorcer ou esticar a ilustração em telas largas (Chrome/desktop).

---

## 3. Abordagens Consideradas

| Abordagem | Trade-offs | Decisão |
| :--- | :--- | :--- |
| **A. Híbrida fiel ao modelo (3 ilustrações limpas em `assets/onboarding/` + UI/ondas/textos/botões nativos em Flutter)** | Mantém exatamente o estilo ilustrado pictórico do modelo (folhagens, skyline, mapa dobrado, celular com pinos/legenda/câmera, escudo + pilares + lixeira), sem molduras de celular nem textos borrados. Textos, ondas, `Pular >`, indicadores e botão pill são 100% nativos, acessíveis e nítidos em qualquer tela. | **Escolhida** (atende diretamente ao pedido de ficar igual ao modelo). |
| **B. 100% `CustomPainter` vetorial em Flutter** | Mais leve em bytes, porém perde a riqueza pictórica e o acabamento ilustrado da referência enviada pelo usuário. | Descartada. |
| **C. Recortar diretamente o PNG `Tela Sobre Aplicativo.png`** | Traz artefatos de moldura de iPhone, `9:41`, notch e `Pular >` duplicado na imagem, além de baixa resolução por recorte. | Descartada. |

---

## 4. Especificação Visual (`frontend-design`)

### Paleta de Cores (tokens)
- `ecoForest` (`#1B5E20`): botão CTA principal, indicador ativo e destaques institucionais.
- `ecoPine` (`#2E7D32`): ícones/elementos de apoio.
- `ecoInk` (`#163A24`): títulos principais (alto contraste sobre branco, harmônico com o verde do app).
- `ecoInkMuted` (`#3D5245`): corpo de texto legível (contraste > 7:1 sobre branco).
- `ecoSkyMint` (`#EAF7EC`): fundo superior das ilustrações e backdrop em telas largas.
- `ecoWaveAccent` (`#B8E6BE`): ondas decorativas sutis nos cantos inferiores da área branca.
- `ecoSurface` (`#FFFFFF`): painel curvo inferior com onda orgânica.

### Tipografia e Hierarquia
- Títulos dos slides: `24sp`, `FontWeight.w800`, `letterSpacing: -0.4`, cor `ecoInk`, centralizados.
- Subtítulos/descrições: `15sp`, `height: 1.45`, cor `ecoInkMuted`, centralizados, largura máxima controlada (~320px).
- Botão principal: altura `54px`, pill (`BorderRadius.circular(28)`), fundo `#1B5E20`, texto branco `16sp` `w700`.
- Ação superior direita: `Pular >` (primeiro acesso) ou `Fechar` com ícone discreto (quando aberto pelo menu "Sobre o EcoMapeia"), posicionada dentro do `SafeArea`.

### Conteúdo dos 3 Slides (fiel à referência)
1. **Slide 1 — Boas-vindas**
   - Arte superior: `assets/onboarding/slide_1_bem_vindo.png` (logo pino+folha EcoMapeia, título "EcoMapeia" e slogan "Mapeando hoje, por uma cidade mais limpa!", skyline urbano verde e mapa dobrado com pino verde — sem moldura de celular ou status bar).
   - Título: `Bem-vindo ao EcoMapeia!`
   - Descrição: `Um aplicativo colaborativo para monitorar focos de descarte irregular de resíduos sólidos na sua cidade.`
   - CTA: `Próximo` + ícone `Icons.arrow_forward`
2. **Slide 2 — Registro em 3 Cliques**
   - Arte superior: `assets/onboarding/slide_2_registre.png` (smartphone inclinado com mapa e pinos coloridos, legenda flutuante das 5 categorias — Perigoso, Entulho, Sucata, Eletrônico, Orgânico — e badges de câmera — sem moldura externa/status bar).
   - Título: `Registre e Colabore`
   - Descrição: `Encontre um foco de descarte irregular, tire uma foto e informe a categoria do resíduo. Tudo de forma rápida e simples, com apenas 3 cliques!`
   - CTA: `Próximo` + ícone `Icons.arrow_forward`
3. **Slide 3 — Cidade Sustentável**
   - Arte superior: `assets/onboarding/slide_3_sustentavel.png` (escudo verde com check e folhas, card com Dicas de Educação Ambiental, Saúde Única e Conformidade com a ABNT e a LGPD, e lixeira verde de reciclagem — sem moldura externa/status bar).
   - Título: `Por uma Cidade Sustentável`
   - Descrição: `Acesse orientações, valide ocorrências e ajude a manter nossa cidade limpa, contribuindo para um futuro mais verde!`
   - CTA: `✓ Começar` (no primeiro acesso) ou `✓ Voltar ao Mapa` (quando aberto pelo menu "Sobre o EcoMapeia").

### Responsividade (Android + Chrome Web)
- Em dispositivos móveis (`width <= 500`): ocupa 100% da tela (`SafeArea` respeitado).
- Em telas largas (Chrome/tablet/desktop): centralizado em um container proporcional (`maxWidth: 430`, `maxHeight: 860`, bordas arredondadas e sombra suave) sobre fundo `#EAF7EC`, preservando a estética fiel do modelo sem esticar a arte.

---

## 5. Arquitetura e Fluxo Técnico

1. **`lib/services/onboarding_service.dart`** (pequeno serviço focado):
   - Chave `SharedPreferences`: `'onboarding_visto_v1'`.
   - Métodos: `Future<bool> jaVisualizou()` e `Future<void> marcarComoVisualizado()`.
2. **`lib/screens/sobre_onboarding_screen.dart`**:
   - Widget `StatefulWidget` com `PageController`, `PageView` de 3 páginas (suporte a arrastar/swipe, clique nos dots e botões), curva `Curves.easeInOutCubic`.
   - Parâmetro `bool modoPrimeiroAcesso` + callback opcional `VoidCallback? onConcluir`.
   - Quando `modoPrimeiroAcesso == true`: ao tocar em `Pular >` ou `✓ Começar`, marca `onboarding_visto_v1 = true` e substitui a rota por `MapaPrincipalScreen`.
   - Quando `modoPrimeiroAcesso == false` (aberto via "Sobre o EcoMapeia"): exibe badge discreto `Versão 1.0` e `Fechar` / `✓ Voltar ao Mapa`, fazendo `Navigator.of(context).pop()`.
3. **`lib/main.dart`**:
   - Substitui `home: const MapaPrincipalScreen()` por um gate leve `_InicializadorEcoMapeia` que lê `OnboardingService.jaVisualizou()` (exibindo tela splash minimalista verde/logo durante os poucos milissegundos de leitura) e decide entre `SobreOnboardingScreen(modoPrimeiroAcesso: true)` ou `MapaPrincipalScreen()`.
   - Permite injeção de `onboardingInicialVisto` para facilitar testes automatizados.
4. **`lib/widgets/app_drawer.dart` e `lib/screens/mapa_principal_screen.dart`**:
   - Adiciona callback `onAbrirSobre` no `AppDrawer` (ou abre `SobreOnboardingScreen(modoPrimeiroAcesso: false)` diretamente ao fechar o Drawer), substituindo `_exibirDialogoSobre`.
5. **`pubspec.yaml`**:
   - Registra `assets/onboarding/` na seção `flutter.assets`.

---

## 6. Validação e Testes

- Testes de widget cobrindo:
  - Exibição automática do onboarding na primeira abertura (`onboarding_visto_v1` ausente).
  - Navegação pelos 3 slides (`Próximo` → `Próximo` → `Começar`) e persistência da flag `onboarding_visto_v1 = true`.
  - Ação `Pular` levando direto ao mapa e salvando a flag.
  - Abertura direta no mapa quando `onboarding_visto_v1 == true`.
  - Reabertura pelo item **"Sobre o EcoMapeia"** no `AppDrawer` e retorno ao mapa sem quebrar estado.
- Execução completa de `flutter analyze`, `flutter test` e verificação visual ao vivo no Chrome.
