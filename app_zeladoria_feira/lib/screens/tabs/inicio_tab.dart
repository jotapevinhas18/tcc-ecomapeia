import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../../constants/categorias_residuos.dart';
import '../../models/ocorrencia_model.dart';
import '../../utils/seguranca_validators.dart';
import '../../widgets/eco_header_curvo.dart';

class InicioTab extends StatefulWidget {
  const InicioTab({
    super.key,
    required this.ocorrencias,
    required this.posicaoUsuario,
    required this.carregando,
    required this.processandoAcao,
    required this.temNotificacoes,
    required this.iniciaisUsuario,
    required this.onCentralizarGps,
    required this.onRegistrarOcorrencia,
    required this.onSelecionarOcorrencia,
    required this.onAbrirNotificacoes,
    required this.onAbrirMinhaConta,
    required this.onAbrirAjuda,
    required this.onAbrirContatos,
    required this.onAbrirSobre,
    required this.onAbrirMapaCompleto,
  });

  final List<OcorrenciaModel> ocorrencias;
  final LatLng? posicaoUsuario;
  final bool carregando;
  final bool processandoAcao;
  final bool temNotificacoes;
  final String? iniciaisUsuario;
  final Future<LatLng?> Function() onCentralizarGps;
  final Future<void> Function() onRegistrarOcorrencia;
  final ValueChanged<OcorrenciaModel> onSelecionarOcorrencia;
  final VoidCallback onAbrirNotificacoes;
  final Future<void> Function() onAbrirMinhaConta;
  final Future<void> Function() onAbrirAjuda;
  final Future<void> Function() onAbrirContatos;
  final Future<void> Function() onAbrirSobre;
  final VoidCallback onAbrirMapaCompleto;

  @override
  State<InicioTab> createState() => _InicioTabState();
}

class _InicioTabState extends State<InicioTab> {
  static const LatLng _centroPadrao = LatLng(-12.2564, -38.9560);
  final MapController _mapController = MapController();

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  Future<void> _moverParaGps() async {
    final LatLng? ponto = await widget.onCentralizarGps();
    if (ponto != null && mounted) {
      _mapController.move(ponto, 15.5);
    }
  }

  List<Marker> _construirMarcadores() {
    return widget.ocorrencias
        .where(
          (OcorrenciaModel o) => SegurancaValidators.coordenadasValidas(
            o.latitude,
            o.longitude,
          ),
        )
        .map((OcorrenciaModel ocorrencia) {
          final CategoriaResiduo categoria = CategoriasResiduos.obterPorCodigo(
            ocorrencia.categoriaResiduo,
          );
          return Marker(
            point: LatLng(ocorrencia.latitude, ocorrencia.longitude),
            width: 44,
            height: 52,
            alignment: Alignment.topCenter,
            child: Semantics(
              button: true,
              label:
                  'Ocorrência ${categoria.nomeCurto}, status ${ocorrencia.statusColeta}',
              child: GestureDetector(
                onTap: () => widget.onSelecionarOcorrencia(ocorrencia),
                child: EcoMarcadorGota(categoria: categoria),
              ),
            ),
          );
        })
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: Column(
        children: <Widget>[
          EcoHeaderCurvo(
            destacarMapeia: true,
            subtitulo: 'Mapeando por uma cidade mais limpa!',
            temNotificacoes: widget.temNotificacoes,
            onNotificacoesTap: widget.onAbrirNotificacoes,
            onPerfilTap: widget.onAbrirMinhaConta,
            iniciaisPerfil: widget.iniciaisUsuario,
          ),
          Expanded(
            child: LayoutBuilder(
              builder: (BuildContext context, BoxConstraints box) {
                final double alturaMapa = (box.maxHeight * 0.44).clamp(
                  168.0,
                  320.0,
                );

                return SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      // Área do mapa interativo com controles flutuantes e faixa botânica
                      SizedBox(
                        height: alturaMapa,
                        child: Stack(
                          fit: StackFit.expand,
                          children: <Widget>[
                            FlutterMap(
                              mapController: _mapController,
                              options: MapOptions(
                                initialCenter:
                                    widget.posicaoUsuario ?? _centroPadrao,
                                initialZoom: 13.5,
                              ),
                              children: <Widget>[
                                TileLayer(
                                  urlTemplate:
                                      'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                                  userAgentPackageName:
                                      'br.edu.unifan.tcc.ecomapeia',
                                ),
                                if (widget.posicaoUsuario != null)
                                  MarkerLayer(
                                    markers: <Marker>[
                                      Marker(
                                        point: widget.posicaoUsuario!,
                                        width: 34,
                                        height: 34,
                                        child: Container(
                                          decoration: BoxDecoration(
                                            color: const Color(
                                              0xFF2563EB,
                                            ).withValues(alpha: 0.22),
                                            shape: BoxShape.circle,
                                          ),
                                          alignment: Alignment.center,
                                          child: Container(
                                            width: 15,
                                            height: 15,
                                            decoration: BoxDecoration(
                                              color: const Color(0xFF2563EB),
                                              shape: BoxShape.circle,
                                              border: Border.all(
                                                color: Colors.white,
                                                width: 2.5,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                MarkerLayer(markers: _construirMarcadores()),
                              ],
                            ),

                            // Pill superior esquerda: Sua localização
                            Positioned(
                              top: 10,
                              left: 12,
                              right: 68,
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: Material(
                                  color: Colors.white.withValues(alpha: 0.96),
                                  elevation: 3,
                                  shadowColor: const Color(0x28000000),
                                  borderRadius: BorderRadius.circular(22),
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(22),
                                    onTap: _moverParaGps,
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 7,
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: <Widget>[
                                          const Icon(
                                            Icons.my_location_rounded,
                                            size: 18,
                                            color: EcoThemeTokens.forest,
                                          ),
                                          const SizedBox(width: 8),
                                          Flexible(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              mainAxisSize: MainAxisSize.min,
                                              children: <Widget>[
                                                const Text(
                                                  'Sua localização',
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: TextStyle(
                                                    fontSize: 11.5,
                                                    fontWeight: FontWeight.w800,
                                                    color: EcoThemeTokens.ink,
                                                  ),
                                                ),
                                                Text(
                                                  widget.posicaoUsuario != null
                                                      ? 'GPS ativo • Local atual'
                                                      : 'Feira de Santana - BA',
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: const TextStyle(
                                                    fontSize: 11,
                                                    color: EcoThemeTokens
                                                        .inkMuted,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          const SizedBox(width: 4),
                                          const Icon(
                                            Icons.keyboard_arrow_down_rounded,
                                            size: 18,
                                            color: EcoThemeTokens.inkMuted,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),

                            // Botões flutuantes à direita (Mapa completo / GPS)
                            Positioned(
                              top: 10,
                              right: 12,
                              child: Column(
                                children: <Widget>[
                                  _BotaoFlutuanteMapa(
                                    tooltip: 'Abrir mapa completo e legenda',
                                    icone: Icons.layers_outlined,
                                    onTap: widget.onAbrirMapaCompleto,
                                  ),
                                  const SizedBox(height: 8),
                                  _BotaoFlutuanteMapa(
                                    tooltip: 'Centralizar na minha localização',
                                    icone: Icons.near_me_rounded,
                                    onTap: _moverParaGps,
                                  ),
                                ],
                              ),
                            ),

                            if (widget.carregando)
                              const Positioned(
                                top: 0,
                                left: 0,
                                right: 0,
                                child: LinearProgressIndicator(
                                  minHeight: 3,
                                  color: EcoThemeTokens.forest,
                                  backgroundColor: Color(0xFFDCECE0),
                                ),
                              ),

                            // Transição botânica + silhueta urbana na base do mapa
                            const Positioned(
                              left: 0,
                              right: 0,
                              bottom: 0,
                              height: 46,
                              child: IgnorePointer(
                                child: CustomPaint(
                                  painter: EcoBordaMapaPainter(),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Painel branco inferior orgânico
                      Transform.translate(
                        offset: const Offset(0, -14),
                        child: Container(
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.vertical(
                              top: Radius.circular(26),
                            ),
                          ),
                          padding: const EdgeInsets.fromLTRB(18, 18, 18, 8),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: <Widget>[
                              // Bloco Juntos por uma cidade mais verde! + Saúde Única
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: <Widget>[
                                  Expanded(
                                    flex: 13,
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: <Widget>[
                                        Row(
                                          children: <Widget>[
                                            Container(
                                              width: 40,
                                              height: 40,
                                              decoration: const BoxDecoration(
                                                color: EcoThemeTokens.mintTile,
                                                shape: BoxShape.circle,
                                              ),
                                              child: const Icon(
                                                Icons.eco_rounded,
                                                color: EcoThemeTokens.forest,
                                                size: 22,
                                              ),
                                            ),
                                            const SizedBox(width: 10),
                                            const Expanded(
                                              child: Text(
                                                'Juntos por uma cidade mais verde!',
                                                style: TextStyle(
                                                  fontSize: 15.5,
                                                  fontWeight: FontWeight.w800,
                                                  color: EcoThemeTokens.ink,
                                                  height: 1.18,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 8),
                                        const Text(
                                          'Explore o mapa, registre focos de descarte irregular e ajude a manter nossa cidade limpa.',
                                          style: TextStyle(
                                            fontSize: 12.5,
                                            color: EcoThemeTokens.inkMuted,
                                            height: 1.35,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    width: 1,
                                    height: 76,
                                    margin: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                    ),
                                    color: const Color(0xFFE2ECE4),
                                  ),
                                  Expanded(
                                    flex: 6,
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: <Widget>[
                                        Container(
                                          width: 44,
                                          height: 44,
                                          decoration: const BoxDecoration(
                                            color: EcoThemeTokens.mintTile,
                                            shape: BoxShape.circle,
                                          ),
                                          child: const Icon(
                                            Icons.public_rounded,
                                            color: EcoThemeTokens.forest,
                                            size: 26,
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        const Text(
                                          'Saúde Única',
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w800,
                                            color: EcoThemeTokens.forest,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        const Text(
                                          'Pessoas • Animais\n• Meio Ambiente',
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            fontSize: 10,
                                            color: EcoThemeTokens.inkMuted,
                                            height: 1.25,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 16),

                              // CTA Principal: Registrar Ocorrência
                              Material(
                                color: EcoThemeTokens.ctaDark,
                                elevation: 3,
                                shadowColor: EcoThemeTokens.forest.withValues(
                                  alpha: 0.35,
                                ),
                                borderRadius: BorderRadius.circular(20),
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(20),
                                  onTap: widget.processandoAcao
                                      ? null
                                      : widget.onRegistrarOcorrencia,
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 18,
                                      vertical: 14,
                                    ),
                                    child: Row(
                                      children: <Widget>[
                                        Container(
                                          width: 42,
                                          height: 42,
                                          decoration: BoxDecoration(
                                            color: Colors.white.withValues(
                                              alpha: 0.14,
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                          ),
                                          child: const Icon(
                                            Icons.photo_camera_rounded,
                                            color: Colors.white,
                                            size: 24,
                                          ),
                                        ),
                                        const SizedBox(width: 14),
                                        const Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            mainAxisSize: MainAxisSize.min,
                                            children: <Widget>[
                                              Text(
                                                'Registrar Ocorrência',
                                                style: TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 16.5,
                                                  fontWeight: FontWeight.w800,
                                                ),
                                              ),
                                              SizedBox(height: 2),
                                              Text(
                                                'Tire uma foto e denuncie um foco de lixo',
                                                style: TextStyle(
                                                  color: Color(0xFFD5F0DA),
                                                  fontSize: 12,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const Icon(
                                          Icons.chevron_right_rounded,
                                          color: Colors.white,
                                          size: 26,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),

                              const SizedBox(height: 14),

                              // Grade de 4 atalhos rápidos
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Expanded(
                                    child: _AtalhoRapidoTile(
                                      icone: Icons.menu_book_rounded,
                                      titulo: 'Guia\nAmbiental',
                                      onTap: widget.onAbrirAjuda,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: _AtalhoRapidoTile(
                                      icone: Icons.verified_user_rounded,
                                      titulo: 'Minha\nConta',
                                      onTap: widget.onAbrirMinhaConta,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: _AtalhoRapidoTile(
                                      icone: Icons.phone_rounded,
                                      titulo: 'Canais\nÚteis',
                                      onTap: widget.onAbrirContatos,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: _AtalhoRapidoTile(
                                      icone: Icons.info_rounded,
                                      titulo: 'Sobre o\nApp',
                                      onTap: widget.onAbrirSobre,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _BotaoFlutuanteMapa extends StatelessWidget {
  const _BotaoFlutuanteMapa({
    required this.tooltip,
    required this.icone,
    required this.onTap,
  });

  final String tooltip;
  final IconData icone;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.white.withValues(alpha: 0.96),
        elevation: 3,
        shadowColor: const Color(0x2A000000),
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: SizedBox(
            width: 42,
            height: 42,
            child: Icon(icone, color: EcoThemeTokens.ink, size: 21),
          ),
        ),
      ),
    );
  }
}

class _AtalhoRapidoTile extends StatelessWidget {
  const _AtalhoRapidoTile({
    required this.icone,
    required this.titulo,
    required this.onTap,
  });

  final IconData icone;
  final String titulo;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: EcoThemeTokens.mintTile,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 86),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Icon(icone, color: EcoThemeTokens.forest, size: 26),
                const SizedBox(height: 6),
                Text(
                  titulo,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: EcoThemeTokens.ink,
                    height: 1.15,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
