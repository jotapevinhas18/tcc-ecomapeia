import 'package:material_ui/material_ui.dart';

import '../constants/categorias_residuos.dart';

/// Paleta compartilhada do redesign EcoMapeia (Início, Mapa, Histórico, Configurações).
class EcoThemeTokens {
  EcoThemeTokens._();

  static const Color headerDark = Color(0xFF10491E);
  static const Color forest = Color(0xFF1B5E20);
  static const Color ctaDark = Color(0xFF14532D);
  static const Color limeBrand = Color(0xFF84E157);
  static const Color waveMid = Color(0xFF2E7D32);
  static const Color waveLight = Color(0xFF66BB6A);
  static const Color mintTile = Color(0xFFE6F4E7);
  static const Color surface = Color(0xFFF3F7F3);
  static const Color ink = Color(0xFF163A24);
  static const Color inkMuted = Color(0xFF4B6354);

  /// Cores vibrantes para os pinos gota e legenda, fiéis aos modelos visuais.
  static Color corDestaqueCategoria(CategoriaResiduo categoria) {
    switch (categoria.codigo.toUpperCase()) {
      case 'BIOLOGICO':
        return const Color(0xFFDC2626);
      case 'ENTULHO':
        return const Color(0xFFF59E0B);
      case 'SUCATA':
        return const Color(0xFF2563EB);
      case 'ELETRONICO':
        return const Color(0xFF7E22CE);
      case 'ORGANICO':
      default:
        return const Color(0xFF16A34A);
    }
  }
}

/// Cabeçalho curvo verde-floresta compartilhado entre as 4 abas.
class EcoHeaderCurvo extends StatelessWidget {
  const EcoHeaderCurvo({
    super.key,
    this.subtitulo,
    this.tituloSimples,
    this.destacarMapeia = false,
    this.mostrarBotaoVoltar = false,
    this.onVoltarTap,
    this.onNotificacoesTap,
    this.temNotificacoes = false,
    this.onPerfilTap,
    this.iniciaisPerfil,
    this.acaoDireitaCustom,
  });

  final String? subtitulo;
  final String? tituloSimples;
  final bool destacarMapeia;
  final bool mostrarBotaoVoltar;
  final VoidCallback? onVoltarTap;
  final VoidCallback? onNotificacoesTap;
  final bool temNotificacoes;
  final VoidCallback? onPerfilTap;
  final String? iniciaisPerfil;
  final Widget? acaoDireitaCustom;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Stack(
        children: <Widget>[
          // Onda verde-clara de apoio por baixo da curva escura
          Positioned.fill(
            child: CustomPaint(
              painter: _HeaderOndaSecundariaPainter(),
            ),
          ),
          ClipPath(
            clipper: _HeaderCurvoClipper(),
            child: Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: <Color>[
                    EcoThemeTokens.headerDark,
                    EcoThemeTokens.forest,
                  ],
                ),
              ),
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                  child: Row(
                    children: <Widget>[
                      if (mostrarBotaoVoltar) ...<Widget>[
                        IconButton(
                          tooltip: 'Voltar para Início',
                          onPressed: onVoltarTap,
                          icon: const Icon(
                            Icons.arrow_back_rounded,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 4),
                      ],
                      if (tituloSimples != null)
                        Expanded(
                          child: Text(
                            tituloSimples!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 21,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.3,
                            ),
                          ),
                        )
                      else ...<Widget>[
                        const _EcoLogoPino(),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              RichText(
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                text: TextSpan(
                                  style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -0.4,
                                    height: 1.1,
                                  ),
                                  children: <TextSpan>[
                                    const TextSpan(
                                      text: 'Eco',
                                      style: TextStyle(color: Colors.white),
                                    ),
                                    TextSpan(
                                      text: 'Mapeia',
                                      style: TextStyle(
                                        color: destacarMapeia
                                            ? EcoThemeTokens.limeBrand
                                            : Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (subtitulo != null &&
                                  subtitulo!.isNotEmpty) ...<Widget>[
                                const SizedBox(height: 2),
                                Text(
                                  subtitulo!,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.88),
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                      if (onNotificacoesTap != null)
                        Semantics(
                          button: true,
                          label: 'Notificações e alertas',
                          child: InkWell(
                            borderRadius: BorderRadius.circular(22),
                            onTap: onNotificacoesTap,
                            child: Padding(
                              padding: const EdgeInsets.all(8),
                              child: Stack(
                                clipBehavior: Clip.none,
                                children: <Widget>[
                                  const Icon(
                                    Icons.notifications_none_rounded,
                                    color: Colors.white,
                                    size: 25,
                                  ),
                                  if (temNotificacoes)
                                    Positioned(
                                      top: 0,
                                      right: 0,
                                      child: Container(
                                        width: 9,
                                        height: 9,
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFEF4444),
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: EcoThemeTokens.headerDark,
                                            width: 1.4,
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      if (onPerfilTap != null) ...<Widget>[
                        const SizedBox(width: 4),
                        Semantics(
                          button: true,
                          label: 'Minha conta',
                          child: InkWell(
                            borderRadius: BorderRadius.circular(22),
                            onTap: onPerfilTap,
                            child: Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.16),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.3),
                                  width: 1.2,
                                ),
                              ),
                              alignment: Alignment.center,
                              child:
                                  iniciaisPerfil != null &&
                                      iniciaisPerfil!.isNotEmpty
                                  ? Text(
                                      iniciaisPerfil!,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    )
                                  : const Icon(
                                      Icons.person_rounded,
                                      color: Colors.white,
                                      size: 20,
                                    ),
                            ),
                          ),
                        ),
                      ],
                      ?acaoDireitaCustom,
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EcoLogoPino extends StatelessWidget {
  const _EcoLogoPino();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 36,
      height: 42,
      child: CustomPaint(
        painter: _TeardropPinPainter(
          cor: Colors.white,
          borda: Colors.white.withValues(alpha: 0.4),
        ),
        child: const Align(
          alignment: Alignment(0, -0.25),
          child: Icon(
            Icons.eco_rounded,
            color: EcoThemeTokens.forest,
            size: 20,
          ),
        ),
      ),
    );
  }
}

/// Pino em formato de gota (teardrop) colorido para marcadores no mapa.
class EcoMarcadorGota extends StatelessWidget {
  const EcoMarcadorGota({
    super.key,
    required this.categoria,
    this.selecionado = false,
  });

  final CategoriaResiduo categoria;
  final bool selecionado;

  @override
  Widget build(BuildContext context) {
    final Color cor = EcoThemeTokens.corDestaqueCategoria(categoria);
    final double escala = selecionado ? 1.16 : 1.0;

    return Transform.scale(
      scale: escala,
      child: SizedBox(
        width: 44,
        height: 52,
        child: CustomPaint(
          painter: _TeardropPinPainter(
            cor: cor,
            borda: Colors.white,
          ),
          child: Align(
            alignment: const Alignment(0, -0.28),
            child: Icon(
              categoria.icone,
              color: Colors.white,
              size: 19,
            ),
          ),
        ),
      ),
    );
  }
}

class _TeardropPinPainter extends CustomPainter {
  const _TeardropPinPainter({required this.cor, required this.borda});

  final Color cor;
  final Color borda;

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final double r = w * 0.44;
    final Offset center = Offset(w / 2, r + 2);

    final Path pinPath = Path()
      ..moveTo(w / 2, h - 2)
      ..cubicTo(
        w * 0.14,
        h * 0.64,
        center.dx - r,
        center.dy + r * 0.45,
        center.dx - r,
        center.dy,
      )
      ..arcToPoint(
        Offset(center.dx + r, center.dy),
        radius: Radius.circular(r),
        clockwise: true,
      )
      ..cubicTo(
        center.dx + r,
        center.dy + r * 0.45,
        w * 0.86,
        h * 0.64,
        w / 2,
        h - 2,
      )
      ..close();

    canvas.drawShadow(pinPath, const Color(0x55000000), 4, true);

    final Paint fillPaint = Paint()
      ..color = cor
      ..style = PaintingStyle.fill;
    canvas.drawPath(pinPath, fillPaint);

    final Paint strokePaint = Paint()
      ..color = borda
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
    canvas.drawPath(pinPath, strokePaint);
  }

  @override
  bool shouldRepaint(covariant _TeardropPinPainter oldDelegate) =>
      oldDelegate.cor != cor || oldDelegate.borda != borda;
}

class _HeaderCurvoClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final Path path = Path();
    path.lineTo(0, size.height - 16);
    path.quadraticBezierTo(
      size.width * 0.25,
      size.height - 2,
      size.width * 0.56,
      size.height - 10,
    );
    path.quadraticBezierTo(
      size.width * 0.82,
      size.height - 18,
      size.width,
      size.height - 8,
    );
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

class _HeaderOndaSecundariaPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Paint lightWave = Paint()
      ..color = EcoThemeTokens.waveLight.withValues(alpha: 0.72)
      ..style = PaintingStyle.fill;

    final Path path = Path()
      ..moveTo(0, size.height - 8)
      ..quadraticBezierTo(
        size.width * 0.35,
        size.height + 6,
        size.width * 0.72,
        size.height - 4,
      )
      ..quadraticBezierTo(
        size.width * 0.90,
        size.height - 10,
        size.width,
        size.height - 2,
      )
      ..lineTo(size.width, 0)
      ..lineTo(0, 0)
      ..close();

    canvas.drawPath(path, lightWave);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Faixa botânica com folhagens sutis e silhueta urbana na transição do mapa para o card inferior.
class EcoBordaMapaPainter extends CustomPainter {
  const EcoBordaMapaPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;

    // Silhueta urbana discreta à direita
    final Paint cityPaint = Paint()
      ..color = const Color(0xFF4CAF50).withValues(alpha: 0.42)
      ..style = PaintingStyle.fill;
    final List<Rect> buildings = <Rect>[
      Rect.fromLTWH(w * 0.72, h * 0.35, w * 0.045, h * 0.65),
      Rect.fromLTWH(w * 0.775, h * 0.22, w * 0.055, h * 0.78),
      Rect.fromLTWH(w * 0.84, h * 0.42, w * 0.04, h * 0.58),
      Rect.fromLTWH(w * 0.89, h * 0.10, w * 0.055, h * 0.90),
      Rect.fromLTWH(w * 0.955, h * 0.32, w * 0.045, h * 0.68),
    ];
    for (final Rect rect in buildings) {
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          rect,
          topLeft: const Radius.circular(3),
          topRight: const Radius.circular(3),
        ),
        cityPaint,
      );
    }

    // Folhas decorativas à esquerda
    final Paint leafDark = Paint()
      ..color = const Color(0xFF2E7D32).withValues(alpha: 0.78)
      ..style = PaintingStyle.fill;
    final Path leaf1 = Path()
      ..moveTo(0, h)
      ..quadraticBezierTo(w * 0.03, h * 0.18, w * 0.15, h * 0.42)
      ..quadraticBezierTo(w * 0.09, h * 0.85, 0, h)
      ..close();
    canvas.drawPath(leaf1, leafDark);

    final Paint leafMid = Paint()
      ..color = const Color(0xFF43A047).withValues(alpha: 0.75)
      ..style = PaintingStyle.fill;
    final Path leaf2 = Path()
      ..moveTo(w * 0.06, h)
      ..quadraticBezierTo(w * 0.14, h * 0.28, w * 0.24, h * 0.58)
      ..quadraticBezierTo(w * 0.16, h * 0.92, w * 0.06, h)
      ..close();
    canvas.drawPath(leaf2, leafMid);

    // Onda verde suave atrás do painel branco
    final Paint hillPaint = Paint()
      ..color = const Color(0xFF66BB6A).withValues(alpha: 0.68)
      ..style = PaintingStyle.fill;
    final Path hills = Path()
      ..moveTo(0, h * 0.72)
      ..quadraticBezierTo(w * 0.28, h * 0.42, w * 0.56, h * 0.68)
      ..quadraticBezierTo(w * 0.80, h * 0.88, w, h * 0.56)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(hills, hillPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
