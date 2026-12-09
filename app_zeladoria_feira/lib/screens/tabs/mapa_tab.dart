import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../../constants/categorias_residuos.dart';
import '../../models/ocorrencia_model.dart';
import '../../utils/seguranca_validators.dart';
import '../../widgets/eco_header_curvo.dart';

class MapaTab extends StatefulWidget {
  const MapaTab({
    super.key,
    required this.ocorrencias,
    required this.posicaoUsuario,
    required this.carregando,
    required this.processandoAcao,
    required this.temNotificacoes,
    required this.onCentralizarGps,
    required this.onAtualizarOcorrencias,
    required this.onRegistrarOcorrencia,
    required this.onSelecionarOcorrencia,
    required this.onAbrirNotificacoes,
  });

  final List<OcorrenciaModel> ocorrencias;
  final LatLng? posicaoUsuario;
  final bool carregando;
  final bool processandoAcao;
  final bool temNotificacoes;
  final Future<LatLng?> Function() onCentralizarGps;
  final Future<void> Function() onAtualizarOcorrencias;
  final Future<void> Function() onRegistrarOcorrencia;
  final ValueChanged<OcorrenciaModel> onSelecionarOcorrencia;
  final VoidCallback onAbrirNotificacoes;

  @override
  State<MapaTab> createState() => _MapaTabState();
}

class _MapaTabState extends State<MapaTab> {
  static const LatLng _centroPadrao = LatLng(-12.2564, -38.9560);
  final MapController _mapController = MapController();
  final TextEditingController _buscaController = TextEditingController();

  String _termoBusca = '';
  String? _categoriaFiltrada;
  bool _exibirLegenda = true;

  @override
  void dispose() {
    _mapController.dispose();
    _buscaController.dispose();
    super.dispose();
  }

  List<OcorrenciaModel> get _ocorrenciasFiltradas {
    final String termo = _termoBusca.trim().toLowerCase();
    return widget.ocorrencias.where((OcorrenciaModel item) {
      if (!SegurancaValidators.coordenadasValidas(
        item.latitude,
        item.longitude,
      )) {
        return false;
      }
      if (_categoriaFiltrada != null &&
          item.categoriaResiduo.toUpperCase() != _categoriaFiltrada) {
        return false;
      }
      if (termo.isEmpty) return true;

      final CategoriaResiduo cat = CategoriasResiduos.obterPorCodigo(
        item.categoriaResiduo,
      );
      return cat.nomeCurto.toLowerCase().contains(termo) ||
          cat.titulo.toLowerCase().contains(termo) ||
          item.descricao.toLowerCase().contains(termo) ||
          item.statusColeta.toLowerCase().contains(termo);
    }).toList();
  }

  Future<void> _centralizar() async {
    final LatLng? ponto = await widget.onCentralizarGps();
    if (ponto != null && mounted) {
      _mapController.move(ponto, 16.0);
    }
  }

  void _alternarCategoria(String codigo) {
    setState(() {
      if (_categoriaFiltrada == codigo) {
        _categoriaFiltrada = null;
      } else {
        _categoriaFiltrada = codigo;
      }
    });
  }

  void _abrirSheetFiltro() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (BuildContext sheetContext) {
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    const Expanded(
                      child: Text(
                        'Filtrar ocorrências no mapa',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: EcoThemeTokens.ink,
                        ),
                      ),
                    ),
                    if (_categoriaFiltrada != null)
                      TextButton(
                        onPressed: () {
                          setState(() => _categoriaFiltrada = null);
                          Navigator.of(sheetContext).pop();
                        },
                        child: const Text('Limpar'),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: CategoriasResiduos.todas.map((
                    CategoriaResiduo cat,
                  ) {
                    final bool selecionado = _categoriaFiltrada == cat.codigo;
                    final Color cor = EcoThemeTokens.corDestaqueCategoria(cat);
                    return FilterChip(
                      selected: selecionado,
                      selectedColor: cor.withValues(alpha: 0.16),
                      checkmarkColor: cor,
                      avatar: CircleAvatar(backgroundColor: cor, radius: 6),
                      label: Text(cat.nomeCurto),
                      onSelected: (_) {
                        _alternarCategoria(cat.codigo);
                        Navigator.of(sheetContext).pop();
                      },
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<OcorrenciaModel> filtradas = _ocorrenciasFiltradas;

    return Column(
      children: <Widget>[
        EcoHeaderCurvo(
          subtitulo: 'Mapa de Ocorrências',
          temNotificacoes: widget.temNotificacoes,
          onNotificacoesTap: widget.onAbrirNotificacoes,
        ),
        Expanded(
          child: Stack(
            fit: StackFit.expand,
            children: <Widget>[
              FlutterMap(
                mapController: _mapController,
                options: MapOptions(
                  initialCenter: widget.posicaoUsuario ?? _centroPadrao,
                  initialZoom: 13.5,
                ),
                children: <Widget>[
                  TileLayer(
                    urlTemplate:
                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'br.edu.unifan.tcc.ecomapeia',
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
                  MarkerLayer(
                    markers: filtradas.map((OcorrenciaModel ocorrencia) {
                      final CategoriaResiduo categoria =
                          CategoriasResiduos.obterPorCodigo(
                            ocorrencia.categoriaResiduo,
                          );
                      return Marker(
                        point: LatLng(
                          ocorrencia.latitude,
                          ocorrencia.longitude,
                        ),
                        width: 44,
                        height: 52,
                        alignment: Alignment.topCenter,
                        child: Semantics(
                          button: true,
                          label:
                              'Ocorrência ${categoria.nomeCurto}, status ${ocorrencia.statusColeta}',
                          child: GestureDetector(
                            onTap: () =>
                                widget.onSelecionarOcorrencia(ocorrencia),
                            child: EcoMarcadorGota(
                              categoria: categoria,
                              selecionado:
                                  _categoriaFiltrada == categoria.codigo,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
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

              // Barra de busca superior esquerda + coluna de botões à direita
              Positioned(
                top: 12,
                left: 12,
                right: 12,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(
                      child: Material(
                        color: Colors.white.withValues(alpha: 0.96),
                        elevation: 3,
                        shadowColor: const Color(0x28000000),
                        borderRadius: BorderRadius.circular(24),
                        child: TextField(
                          controller: _buscaController,
                          onChanged: (String valor) {
                            setState(() {
                              _termoBusca = valor;
                            });
                          },
                          decoration: InputDecoration(
                            hintText: 'Buscar no mapa...',
                            hintStyle: const TextStyle(
                              fontSize: 14,
                              color: EcoThemeTokens.inkMuted,
                            ),
                            prefixIcon: const Icon(
                              Icons.search_rounded,
                              color: EcoThemeTokens.ink,
                            ),
                            suffixIcon: _termoBusca.isNotEmpty
                                ? IconButton(
                                    tooltip: 'Limpar busca',
                                    onPressed: () {
                                      _buscaController.clear();
                                      setState(() => _termoBusca = '');
                                    },
                                    icon: const Icon(
                                      Icons.close_rounded,
                                      size: 18,
                                    ),
                                  )
                                : null,
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Column(
                      children: <Widget>[
                        _BotaoAcaoMapa(
                          tooltip: 'Filtrar categorias',
                          icone: Icons.tune_rounded,
                          ativo: _categoriaFiltrada != null,
                          onTap: _abrirSheetFiltro,
                        ),
                        const SizedBox(height: 8),
                        _BotaoAcaoMapa(
                          tooltip: 'Centralizar na minha localização',
                          icone: Icons.my_location_rounded,
                          onTap: _centralizar,
                        ),
                        const SizedBox(height: 8),
                        _BotaoAcaoMapa(
                          tooltip: _exibirLegenda
                              ? 'Ocultar legenda'
                              : 'Mostrar legenda',
                          icone: Icons.layers_rounded,
                          ativo: _exibirLegenda,
                          onTap: () {
                            setState(() {
                              _exibirLegenda = !_exibirLegenda;
                            });
                          },
                        ),
                        const SizedBox(height: 8),
                        _BotaoAcaoMapa(
                          tooltip: 'Atualizar ocorrências',
                          icone: Icons.refresh_rounded,
                          onTap: widget.onAtualizarOcorrencias,
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Card flutuante de legenda + botão Registrar Ocorrência empilhados sem colisão
              Positioned(
                left: 12,
                right: 12,
                bottom: 14,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    if (_exibirLegenda &&
                        MediaQuery.viewInsetsOf(context).bottom == 0)
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Material(
                            color: Colors.white.withValues(alpha: 0.96),
                            elevation: 4,
                            shadowColor: const Color(0x30000000),
                            borderRadius: BorderRadius.circular(18),
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 184),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 8,
                                  horizontal: 6,
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: CategoriasResiduos.todas.map((
                                    CategoriaResiduo cat,
                                  ) {
                                    final bool selecionada =
                                        _categoriaFiltrada == cat.codigo;
                                    final Color cor =
                                        EcoThemeTokens.corDestaqueCategoria(
                                          cat,
                                        );
                                    return InkWell(
                                      borderRadius: BorderRadius.circular(10),
                                      onTap: () =>
                                          _alternarCategoria(cat.codigo),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 6,
                                        ),
                                        decoration: BoxDecoration(
                                          color: selecionada
                                              ? cor.withValues(alpha: 0.14)
                                              : Colors.transparent,
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                        ),
                                        child: Row(
                                          children: <Widget>[
                                            Container(
                                              width: 11,
                                              height: 11,
                                              decoration: BoxDecoration(
                                                color: cor,
                                                shape: BoxShape.circle,
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: Text(
                                                cat.nomeCurto,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                  fontSize: 12.5,
                                                  fontWeight: selecionada
                                                      ? FontWeight.w800
                                                      : FontWeight.w600,
                                                  color: EcoThemeTokens.ink,
                                                ),
                                              ),
                                            ),
                                            Icon(
                                              selecionada
                                                  ? Icons.close_rounded
                                                  : Icons.chevron_right_rounded,
                                              size: 16,
                                              color: EcoThemeTokens.inkMuted,
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 52),
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: EcoThemeTokens.ctaDark,
                          foregroundColor: Colors.white,
                          elevation: 4,
                          shadowColor: EcoThemeTokens.forest.withValues(
                            alpha: 0.4,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(26),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 14,
                          ),
                        ),
                        onPressed: widget.processandoAcao
                            ? null
                            : widget.onRegistrarOcorrencia,
                        icon: const Icon(Icons.photo_camera_rounded, size: 22),
                        label: const Text(
                          'Registrar Ocorrência',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _BotaoAcaoMapa extends StatelessWidget {
  const _BotaoAcaoMapa({
    required this.tooltip,
    required this.icone,
    required this.onTap,
    this.ativo = false,
  });

  final String tooltip;
  final IconData icone;
  final VoidCallback onTap;
  final bool ativo;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: ativo
            ? EcoThemeTokens.forest
            : Colors.white.withValues(alpha: 0.96),
        elevation: 3,
        shadowColor: const Color(0x28000000),
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: SizedBox(
            width: 42,
            height: 42,
            child: Icon(
              icone,
              color: ativo ? Colors.white : EcoThemeTokens.ink,
              size: 21,
            ),
          ),
        ),
      ),
    );
  }
}
