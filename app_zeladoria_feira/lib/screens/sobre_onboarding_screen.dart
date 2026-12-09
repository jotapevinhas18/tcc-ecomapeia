import 'package:material_ui/material_ui.dart';

import '../services/onboarding_service.dart';

class _SlideOnboardingData {
  const _SlideOnboardingData({
    required this.imagemAsset,
    required this.titulo,
    required this.descricao,
    required this.iconeFallback,
    required this.descricaoAcessibilidade,
  });

  final String imagemAsset;
  final String titulo;
  final String descricao;
  final IconData iconeFallback;
  final String descricaoAcessibilidade;
}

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

  @override
  State<SobreOnboardingScreen> createState() => _SobreOnboardingScreenState();
}

class _SobreOnboardingScreenState extends State<SobreOnboardingScreen> {
  static const Color _ecoForest = Color(0xFF1B5E20);
  static const Color _ecoPine = Color(0xFF2E7D32);
  static const Color _ecoInk = Color(0xFF163A24);
  static const Color _ecoInkMuted = Color(0xFF3D5245);
  static const Color _ecoSkyMint = Color(0xFFEAF7EC);
  static const Color _ecoWaveAccent = Color(0xFFB8E6BE);

  static const List<_SlideOnboardingData> _slides = <_SlideOnboardingData>[
    _SlideOnboardingData(
      imagemAsset: 'assets/onboarding/slide_1_bem_vindo.jpg',
      titulo: 'Bem-vindo ao EcoMapeia!',
      descricao:
          'Um aplicativo colaborativo para monitorar focos de descarte irregular de resíduos sólidos na sua cidade.',
      iconeFallback: Icons.eco_rounded,
      descricaoAcessibilidade:
          'Ilustração EcoMapeia: Mapeando hoje, por uma cidade mais limpa, com mapa urbano e pino verde.',
    ),
    _SlideOnboardingData(
      imagemAsset: 'assets/onboarding/slide_2_registre.jpg',
      titulo: 'Registre e Colabore',
      descricao:
          'Encontre um foco de descarte irregular, tire uma foto e informe a categoria do resíduo. Tudo de forma rápida e simples, com apenas 3 cliques!',
      iconeFallback: Icons.add_a_photo_rounded,
      descricaoAcessibilidade:
          'Ilustração de smartphone com mapa, categorias Perigoso, Entulho, Sucata, Eletrônico e Orgânico, e ícones de câmera.',
    ),
    _SlideOnboardingData(
      imagemAsset: 'assets/onboarding/slide_3_sustentavel.jpg',
      titulo: 'Por uma Cidade Sustentável',
      descricao:
          'Acesse orientações, valide ocorrências e ajude a manter nossa cidade limpa, contribuindo para um futuro mais verde!',
      iconeFallback: Icons.verified_user_rounded,
      descricaoAcessibilidade:
          'Ilustração com escudo verde, Dicas de Educação Ambiental, Saúde Única, Conformidade com a ABNT e a LGPD e lixeira de reciclagem.',
    ),
  ];

  late final PageController _pageController;
  final GlobalKey _pageViewKey = GlobalKey();
  int _paginaAtual = 0;
  bool _concluindo = false;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  bool get _estaNoUltimoSlide => _paginaAtual == _slides.length - 1;

  void _irParaPagina(int indice) {
    if (indice < 0 || indice >= _slides.length) return;
    _pageController.animateToPage(
      indice,
      duration: const Duration(milliseconds: 360),
      curve: Curves.easeInOutCubic,
    );
  }

  Future<void> _avancarOuConcluir() async {
    if (_estaNoUltimoSlide) {
      await _finalizar();
      return;
    }
    _irParaPagina(_paginaAtual + 1);
  }

  Future<void> _finalizar() async {
    if (_concluindo) return;
    _concluindo = true;

    if (widget.modoPrimeiroAcesso) {
      await widget.onboardingService.marcarComoVisualizado();
    }

    if (!mounted) return;

    if (widget.onConcluir != null) {
      widget.onConcluir!();
      return;
    }

    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
      return;
    }

    _concluindo = false;
  }

  Widget _construirCarrosselIlustracoes() {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints area) {
        final double proporcao = area.maxHeight > 0
            ? area.maxWidth / area.maxHeight
            : 0.75;
        // Imagens 3:4 (0.75): usa cover apenas em telas altas para não cortar
        // elementos essenciais (mapa, lixeira ou textos) em telas mais largas/curtas.
        final BoxFit ajuste = proporcao <= 0.78
            ? BoxFit.cover
            : BoxFit.contain;

        return DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: <double>[0.0, 0.62, 1.0],
              colors: <Color>[
                Color(0xFFDDF5E2),
                Color(0xFFCCEBD2),
                Color(0xFF54A84E),
              ],
            ),
          ),
          child: PageView.builder(
            key: _pageViewKey,
            controller: _pageController,
            itemCount: _slides.length,
            onPageChanged: (int index) {
              setState(() {
                _paginaAtual = index;
              });
            },
            itemBuilder: (BuildContext context, int index) {
              final _SlideOnboardingData item = _slides[index];
              return Image.asset(
                item.imagemAsset,
                fit: ajuste,
                alignment: ajuste == BoxFit.cover
                    ? Alignment.topCenter
                    : Alignment.center,
                semanticLabel: item.descricaoAcessibilidade,
                errorBuilder: (_, _, _) => Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: <Color>[_ecoSkyMint, Color(0xFFD5F0D9)],
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    item.iconeFallback,
                    size: 84,
                    color: _ecoPine,
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _construirBarraSuperior() {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            if (!widget.modoPrimeiroAcesso)
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.85),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'Versão 1.0',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: _ecoForest,
                    ),
                  ),
                ),
              )
            else
              const SizedBox.shrink(),
            const SizedBox(width: 8),
            Flexible(
              child: Semantics(
                button: true,
                label: widget.modoPrimeiroAcesso
                    ? 'Pular apresentação'
                    : 'Fechar sobre o aplicativo',
                child: Material(
                  color: Colors.white.withValues(alpha: 0.78),
                  borderRadius: BorderRadius.circular(20),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: _finalizar,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Flexible(
                            child: Text(
                              widget.modoPrimeiroAcesso ? 'Pular' : 'Fechar',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: _ecoInk,
                              ),
                            ),
                          ),
                          const SizedBox(width: 2),
                          Icon(
                            widget.modoPrimeiroAcesso
                                ? Icons.chevron_right_rounded
                                : Icons.close_rounded,
                            size: 18,
                            color: _ecoInk,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _construirPainelTextosEControles({
    required bool telaCompacta,
    required bool modoPaisagem,
  }) {
    final _SlideOnboardingData slide = _slides[_paginaAtual];

    return Container(
      color: Colors.white,
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          const IgnorePointer(
            child: CustomPaint(
              painter: _OndasCantoPainter(cor: _ecoWaveAccent),
            ),
          ),
          SafeArea(
            top: modoPaisagem,
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                modoPaisagem ? 24 : 24,
                modoPaisagem ? 16 : (telaCompacta ? 30 : 40),
                modoPaisagem ? 24 : 24,
                telaCompacta ? 12 : 22,
              ),
              child: Column(
                children: <Widget>[
                  Expanded(
                    child: Center(
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 240),
                          child: Column(
                            key: ValueKey<int>(_paginaAtual),
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Text(
                                slide.titulo,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: telaCompacta ? 20 : 24,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.4,
                                  color: _ecoInk,
                                  height: 1.2,
                                ),
                              ),
                              SizedBox(height: telaCompacta ? 6 : 12),
                              ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxWidth: 320,
                                ),
                                child: Text(
                                  slide.descricao,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: telaCompacta ? 13.5 : 15,
                                    color: _ecoInkMuted,
                                    height: 1.42,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: telaCompacta ? 6 : 14),

                  // Indicadores de página (3 pontos clicáveis)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List<Widget>.generate(_slides.length, (
                      int index,
                    ) {
                      final bool ativo = index == _paginaAtual;
                      return Semantics(
                        button: true,
                        selected: ativo,
                        label: 'Slide ${index + 1} de ${_slides.length}',
                        child: GestureDetector(
                          onTap: () => _irParaPagina(index),
                          behavior: HitTestBehavior.opaque,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 6,
                            ),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 220),
                              width: ativo ? 11 : 9,
                              height: ativo ? 11 : 9,
                              decoration: BoxDecoration(
                                color: ativo
                                    ? _ecoForest
                                    : const Color(0xFF94A3B8),
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                  SizedBox(height: telaCompacta ? 6 : 14),

                  // Botão CTA principal pill (resistente a fontes ampliadas)
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      minWidth: double.infinity,
                      minHeight: telaCompacta ? 46 : 54,
                    ),
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: _ecoForest,
                        foregroundColor: Colors.white,
                        elevation: 2,
                        shadowColor: _ecoForest.withValues(alpha: 0.35),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(28),
                        ),
                      ),
                      onPressed: _avancarOuConcluir,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: _estaNoUltimoSlide
                            ? <Widget>[
                                const Icon(Icons.check_rounded, size: 20),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Text(
                                    widget.modoPrimeiroAcesso
                                        ? 'Começar'
                                        : 'Voltar ao Mapa',
                                    textAlign: TextAlign.center,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ]
                            : const <Widget>[
                                Flexible(
                                  child: Text(
                                    'Próximo',
                                    textAlign: TextAlign.center,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                SizedBox(width: 10),
                                Icon(Icons.arrow_forward_rounded, size: 20),
                              ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _construirConteudoTela(BuildContext context, BoxConstraints box) {
    final bool modoPaisagem = box.maxHeight < 480 && box.maxWidth >= 500;
    final bool telaCompacta = box.maxHeight < 640;

    if (modoPaisagem) {
      return Container(
        color: _ecoSkyMint,
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(child: _construirCarrosselIlustracoes()),
                Expanded(
                  child: _construirPainelTextosEControles(
                    telaCompacta: true,
                    modoPaisagem: true,
                  ),
                ),
              ],
            ),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: _construirBarraSuperior(),
            ),
          ],
        ),
      );
    }

    final double alturaPainelInferior = telaCompacta
        ? box.maxHeight * 0.46
        : box.maxHeight * 0.43;

    return Container(
      color: _ecoSkyMint,
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            bottom: alturaPainelInferior - 30,
            child: _construirCarrosselIlustracoes(),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: _construirBarraSuperior(),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: alturaPainelInferior,
            child: ClipPath(
              clipper: _OndaOrganicaClipper(),
              child: _construirPainelTextosEControles(
                telaCompacta: telaCompacta,
                modoPaisagem: false,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _ecoSkyMint,
      body: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final bool modoDesktopCard =
              constraints.maxWidth > 500 && constraints.maxHeight >= 480;

          final double largura = modoDesktopCard
              ? constraints.maxWidth.clamp(360.0, 430.0)
              : constraints.maxWidth;
          final double altura = modoDesktopCard
              ? (constraints.maxHeight - 32).clamp(0.0, 840.0)
              : constraints.maxHeight;

          // Hierarquia única evita desmontar o PageView ao redimensionar a janela.
          return Container(
            width: constraints.maxWidth,
            height: constraints.maxHeight,
            decoration: modoDesktopCard
                ? const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: <Color>[Color(0xFFE5F4E8), Color(0xFFD2ECDA)],
                    ),
                  )
                : const BoxDecoration(color: _ecoSkyMint),
            alignment: Alignment.center,
            padding: modoDesktopCard
                ? const EdgeInsets.all(16)
                : EdgeInsets.zero,
            child: Container(
              width: largura,
              height: altura,
              decoration: modoDesktopCard
                  ? BoxDecoration(
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: <BoxShadow>[
                        BoxShadow(
                          color: _ecoForest.withValues(alpha: 0.16),
                          blurRadius: 32,
                          offset: const Offset(0, 14),
                        ),
                      ],
                    )
                  : null,
              clipBehavior: modoDesktopCard ? Clip.antiAlias : Clip.none,
              child: LayoutBuilder(
                builder: (BuildContext innerContext, BoxConstraints innerBox) {
                  return _construirConteudoTela(innerContext, innerBox);
                },
              ),
            ),
          );
        },
      ),
    );
  }
}

class _OndaOrganicaClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final Path path = Path();
    path.moveTo(0, 26);
    path.cubicTo(
      size.width * 0.28,
      -6,
      size.width * 0.68,
      42,
      size.width,
      14,
    );
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

class _OndasCantoPainter extends CustomPainter {
  const _OndasCantoPainter({required this.cor});

  final Color cor;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paintLeft = Paint()
      ..color = cor.withValues(alpha: 0.35)
      ..style = PaintingStyle.fill;

    final Path leftWave = Path()
      ..moveTo(0, size.height * 0.78)
      ..quadraticBezierTo(
        size.width * 0.22,
        size.height * 0.88,
        size.width * 0.44,
        size.height,
      )
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(leftWave, paintLeft);

    final Paint paintRight = Paint()
      ..color = cor.withValues(alpha: 0.48)
      ..style = PaintingStyle.fill;

    final Path rightWave = Path()
      ..moveTo(size.width, size.height * 0.68)
      ..quadraticBezierTo(
        size.width * 0.82,
        size.height * 0.88,
        size.width * 0.52,
        size.height,
      )
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(rightWave, paintRight);
  }

  @override
  bool shouldRepaint(covariant _OndasCantoPainter oldDelegate) =>
      oldDelegate.cor != cor;
}
