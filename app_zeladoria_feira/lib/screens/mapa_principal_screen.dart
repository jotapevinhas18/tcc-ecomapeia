import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../constants/categorias_residuos.dart';
import '../models/ocorrencia_model.dart';
import '../services/auth_service.dart';
import '../services/ocorrencia_service.dart';
import '../utils/seguranca_validators.dart';
import '../widgets/app_drawer.dart';
import '../widgets/detalhes_ocorrencia_sheet.dart';
import '../widgets/nova_denuncia_sheet.dart';
import 'ajuda_screen.dart';
import 'auth_screen.dart';
import 'conta_screen.dart';
import 'contatos_screen.dart';
import 'sobre_onboarding_screen.dart';

class MapaPrincipalScreen extends StatefulWidget {
  const MapaPrincipalScreen({
    super.key,
    this.ocorrenciaService,
    this.authService,
    this.validarSessaoNoServidor = true,
    this.obterPosicaoGpsOverride,
    this.capturarFotoCameraOverride,
  });

  final OcorrenciaService? ocorrenciaService;
  final AuthService? authService;
  final bool validarSessaoNoServidor;
  final Future<Position> Function()? obterPosicaoGpsOverride;
  final Future<XFile?> Function()? capturarFotoCameraOverride;

  @override
  State<MapaPrincipalScreen> createState() => _MapaPrincipalScreenState();
}

class _MapaPrincipalScreenState extends State<MapaPrincipalScreen> {
  static const LatLng _centroUrbanoInicial = LatLng(-12.2564, -38.9560);
  static const double _zoomInicial = 13.5;

  final MapController _mapController = MapController();
  final ImagePicker _imagePicker = ImagePicker();

  late final OcorrenciaService _ocorrenciaService;
  late final AuthService _authService;
  late final bool _ownsOcorrenciaService;
  late final bool _ownsAuthService;

  List<OcorrenciaModel> _ocorrencias = const <OcorrenciaModel>[];
  LatLng? _posicaoUsuario;
  bool _carregandoOcorrencias = false;
  bool _processandoAcao = false;

  @override
  void initState() {
    super.initState();
    _ownsOcorrenciaService = widget.ocorrenciaService == null;
    _ownsAuthService = widget.authService == null;
    _ocorrenciaService = widget.ocorrenciaService ?? OcorrenciaService();
    _authService = widget.authService ?? AuthService();
    _inicializarAplicacao();
  }

  Future<void> _inicializarAplicacao() async {
    await _authService.carregarSessao(
      validarNoServidor: widget.validarSessaoNoServidor,
    );
    if (!mounted) return;
    await _carregarOcorrencias();
  }

  @override
  void dispose() {
    _mapController.dispose();
    if (_ownsOcorrenciaService) {
      _ocorrenciaService.dispose();
    }
    if (_ownsAuthService) {
      _authService.dispose();
    }
    super.dispose();
  }

  Future<void> _carregarOcorrencias() async {
    if (_carregandoOcorrencias) return;

    setState(() {
      _carregandoOcorrencias = true;
    });

    try {
      final List<OcorrenciaModel> lista = await _ocorrenciaService
          .listarOcorrencias(
            token: _authService.isLoggedIn ? _authService.token : null,
          );
      if (!mounted) return;
      setState(() {
        _ocorrencias = lista;
      });
    } on OcorrenciaApiException catch (e) {
      if (e.isNaoAutorizado && _authService.isLoggedIn) {
        await _authService.logout();
        _limparEstadoSensivelEmMemoria();
        if (!mounted) return;
        setState(() {
          _carregandoOcorrencias = false;
        });
        await _carregarOcorrencias();
        if (!mounted) return;
        _exibirSnackBarErro(e.mensagem);
        await _abrirTelaAuth(
          mensagemContexto: 'Sua sessão expirou. Faça login novamente.',
        );
        return;
      }
      if (!mounted) return;
      _exibirSnackBarErro(e.mensagem);
    } catch (_) {
      if (!mounted) return;
      _exibirSnackBarErro(
        'Erro inesperado ao carregar as ocorrências do servidor.',
      );
    } finally {
      if (mounted) {
        setState(() {
          _carregandoOcorrencias = false;
        });
      }
    }
  }

  Future<bool> _abrirTelaAuth({String? mensagemContexto}) async {
    final bool? autenticado = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => AuthScreen(
          authService: _authService,
          mensagemContexto: mensagemContexto,
        ),
      ),
    );
    if (autenticado == true && mounted) {
      await _carregarOcorrencias();
      return true;
    }
    return false;
  }

  void _limparEstadoSensivelEmMemoria() {
    if (!mounted) return;
    setState(() {
      _posicaoUsuario = null;
      _ocorrencias = _ocorrencias
          .map((OcorrenciaModel item) => item.copyWith(limparMeuVoto: true))
          .toList();
    });
  }

  Future<void> _abrirMinhaConta() async {
    if (!_authService.isLoggedIn) {
      await _abrirTelaAuth(
        mensagemContexto: 'Entre na sua conta para acessar suas denúncias.',
      );
      return;
    }
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => ContaScreen(
          authService: _authService,
          ocorrenciaService: _ocorrenciaService,
          onOcorrenciaAtualizada: _sincronizarOcorrenciaLocal,
          onLogoutRealizado: () async {
            _limparEstadoSensivelEmMemoria();
            await _carregarOcorrencias();
          },
        ),
      ),
    );
  }

  Future<void> _abrirAjuda() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => const AjudaScreen()),
    );
  }

  Future<void> _abrirContatos() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => const ContatosScreen()),
    );
  }

  Future<void> _abrirSobre() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => const SobreOnboardingScreen(modoPrimeiroAcesso: false),
      ),
    );
  }

  Future<void> _realizarLogoutDrawer() async {
    await _authService.logout();
    _limparEstadoSensivelEmMemoria();
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Sessão encerrada com sucesso.'),
          backgroundColor: Color(0xFF1B5E20),
          behavior: SnackBarBehavior.floating,
        ),
      );
    await _carregarOcorrencias();
  }

  void _sincronizarOcorrenciaLocal(OcorrenciaModel atualizada) {
    if (!mounted) return;
    setState(() {
      _ocorrencias = _ocorrencias.map((OcorrenciaModel item) {
        if (item.idOcorrencia == atualizada.idOcorrencia) {
          return atualizada;
        }
        return item;
      }).toList();
    });
  }

  Future<LatLng?> _obterLocalizacaoAtual() async {
    try {
      final Position posicao;
      if (widget.obterPosicaoGpsOverride != null) {
        posicao = await widget.obterPosicaoGpsOverride!();
      } else {
        final bool gpsAtivo = await Geolocator.isLocationServiceEnabled();
        if (!gpsAtivo) {
          if (mounted) {
            _exibirSnackBarErro(
              'O GPS está desativado. Ative a localização do aparelho para continuar.',
              acao: SnackBarAction(
                label: 'Configurar',
                textColor: Colors.white,
                onPressed: Geolocator.openLocationSettings,
              ),
            );
          }
          return null;
        }

        LocationPermission permissao = await Geolocator.checkPermission();
        if (permissao == LocationPermission.denied) {
          permissao = await Geolocator.requestPermission();
        }

        if (permissao == LocationPermission.denied) {
          if (mounted) {
            _exibirSnackBarErro(
              'Permissão de localização negada. Autorize o acesso ao GPS para registrar ou centralizar sua posição.',
            );
          }
          return null;
        }

        if (permissao == LocationPermission.deniedForever) {
          if (mounted) {
            _exibirSnackBarErro(
              'Permissão de localização bloqueada nas configurações do sistema.',
              acao: SnackBarAction(
                label: 'Abrir ajustes',
                textColor: Colors.white,
                onPressed: Geolocator.openAppSettings,
              ),
            );
          }
          return null;
        }

        posicao = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high,
            timeLimit: Duration(seconds: 15),
          ),
        );
      }

      final String? erroIntegridadeGps = SegurancaValidators.validarPosicaoGps(
        latitude: posicao.latitude,
        longitude: posicao.longitude,
        isMocked: posicao.isMocked,
      );
      if (erroIntegridadeGps != null) {
        if (mounted) {
          setState(() {
            _posicaoUsuario = null;
          });
          _exibirSnackBarErro(erroIntegridadeGps);
        }
        return null;
      }

      final LatLng ponto = LatLng(posicao.latitude, posicao.longitude);
      if (mounted) {
        setState(() {
          _posicaoUsuario = ponto;
        });
      }
      return ponto;
    } on TimeoutException {
      if (mounted) {
        _exibirSnackBarErro(
          'Não foi possível obter o sinal de GPS a tempo. Tente em local aberto.',
        );
      }
      return null;
    } catch (_) {
      if (mounted) {
        _exibirSnackBarErro('Erro ao acessar o GPS do dispositivo.');
      }
      return null;
    }
  }

  Future<void> _centralizarNoUsuario() async {
    if (_processandoAcao) return;

    setState(() {
      _processandoAcao = true;
    });

    try {
      final LatLng? ponto = await _obterLocalizacaoAtual();
      if (ponto != null && mounted) {
        _mapController.move(ponto, 16.0);
      }
    } finally {
      if (mounted) {
        setState(() {
          _processandoAcao = false;
        });
      }
    }
  }

  Future<void> _iniciarFluxoDenuncia() async {
    if (_processandoAcao) return;

    if (!_authService.isLoggedIn) {
      final bool autenticado = await _abrirTelaAuth(
        mensagemContexto:
            'Entre ou crie sua conta gratuita para registrar uma denúncia.',
      );
      if (!autenticado || !mounted || !_authService.isLoggedIn) {
        return;
      }
    }

    final String? tokenAtual = _authService.token;
    if (tokenAtual == null || tokenAtual.isEmpty) return;

    setState(() {
      _processandoAcao = true;
    });

    try {
      final LatLng? pontoAtual = await _obterLocalizacaoAtual();
      if (pontoAtual == null || !mounted) return;

      XFile? fotoCapturada;
      try {
        fotoCapturada = widget.capturarFotoCameraOverride != null
            ? await widget.capturarFotoCameraOverride!()
            : await _imagePicker.pickImage(
                source: ImageSource.camera,
                imageQuality: 70,
                maxWidth: 1600,
              );
      } on PlatformException {
        if (mounted) {
          _exibirSnackBarErro(
            'Não foi possível abrir a câmera. Verifique a permissão de câmera do aplicativo.',
            acao: SnackBarAction(
              label: 'Abrir ajustes',
              textColor: Colors.white,
              onPressed: Geolocator.openAppSettings,
            ),
          );
        }
        return;
      }

      if (fotoCapturada == null || !mounted) return;

      final ResultadoNovaDenuncia? resultado =
          await showModalBottomSheet<ResultadoNovaDenuncia>(
            context: context,
            isScrollControlled: true,
            useSafeArea: true,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            builder: (BuildContext modalContext) {
              return NovaDenunciaSheet(
                latitude: pontoAtual.latitude,
                longitude: pontoAtual.longitude,
                fotoInicial: fotoCapturada!,
                ocorrenciaService: _ocorrenciaService,
                token: tokenAtual,
              );
            },
          );

      if (!mounted) return;

      if (resultado == ResultadoNovaDenuncia.sessaoExpirada) {
        await _authService.logout();
        _limparEstadoSensivelEmMemoria();
        if (!mounted) return;
        await _carregarOcorrencias();
        if (!mounted) return;
        _exibirSnackBarErro(
          'Sua sessão expirou. Faça login novamente para enviar a denúncia.',
        );
        await _abrirTelaAuth(
          mensagemContexto:
              'Sua sessão expirou. Entre novamente para concluir sua denúncia.',
        );
        return;
      }

      if (resultado == ResultadoNovaDenuncia.enviada) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Denúncia registrada com sucesso!'),
            backgroundColor: Color(0xFF15803D),
            behavior: SnackBarBehavior.floating,
          ),
        );
        await _carregarOcorrencias();
        if (mounted) {
          _mapController.move(pontoAtual, 16.0);
        }
      }
    } finally {
      if (mounted) {
        setState(() {
          _processandoAcao = false;
        });
      }
    }
  }

  void _abrirDetalhesOcorrencia(OcorrenciaModel ocorrencia) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext modalContext) {
        return DetalhesOcorrenciaSheet(
          ocorrencia: ocorrencia,
          authService: _authService,
          ocorrenciaService: _ocorrenciaService,
          onOcorrenciaAtualizada: _sincronizarOcorrenciaLocal,
          onSessaoExpirada: () {
            _limparEstadoSensivelEmMemoria();
            _carregarOcorrencias();
            _abrirTelaAuth(
              mensagemContexto: 'Sua sessão expirou. Faça login novamente.',
            );
          },
        );
      },
    );
  }

  void _abrirLegendaSemiotica() {
    showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Row(
            children: <Widget>[
              Icon(Icons.palette_outlined, color: Color(0xFF1B5E20)),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Legenda das Categorias',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Text(
                  'Classificação baseada na ABNT NBR 10.004 e Lei 12.305/2010:',
                  style: TextStyle(fontSize: 13, color: Color(0xFF475569)),
                ),
                const SizedBox(height: 14),
                ...CategoriasResiduos.todas.map((CategoriaResiduo categoria) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      children: <Widget>[
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: categoria.cor,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                            boxShadow: const <BoxShadow>[
                              BoxShadow(
                                color: Color(0x26000000),
                                blurRadius: 4,
                                offset: Offset(0, 1),
                              ),
                            ],
                          ),
                          child: Icon(
                            categoria.icone,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                categoria.titulo,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                ),
                              ),
                              Text(
                                categoria.subtitulo,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Fechar'),
            ),
          ],
        );
      },
    );
  }

  void _exibirSnackBarErro(String mensagem, {SnackBarAction? acao}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(mensagem),
          backgroundColor: const Color(0xFFB91C1C),
          behavior: SnackBarBehavior.floating,
          action: acao,
        ),
      );
  }

  List<Marker> _construirMarcadoresOcorrencias() {
    return _ocorrencias
        .where(
          (OcorrenciaModel ocorrencia) => SegurancaValidators.coordenadasValidas(
            ocorrencia.latitude,
            ocorrencia.longitude,
          ),
        )
        .map((OcorrenciaModel ocorrencia) {
      final CategoriaResiduo categoria = CategoriasResiduos.obterPorCodigo(
        ocorrencia.categoriaResiduo,
      );
      return Marker(
        point: LatLng(ocorrencia.latitude, ocorrencia.longitude),
        width: 44,
        height: 44,
        child: Semantics(
          button: true,
          label:
              'Ocorrência ${categoria.titulo}, status ${ocorrencia.statusColeta}',
          child: GestureDetector(
            onTap: () => _abrirDetalhesOcorrencia(ocorrencia),
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: categoria.cor,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2.5),
                boxShadow: const <BoxShadow>[
                  BoxShadow(
                    color: Color(0x40000000),
                    blurRadius: 6,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Icon(categoria.icone, color: Colors.white, size: 22),
            ),
          ),
        ),
      );
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final bool exibindoProgresso = _carregandoOcorrencias || _processandoAcao;

    return Scaffold(
      drawer: AppDrawer(
        authService: _authService,
        onAbrirAuth: _abrirTelaAuth,
        onAbrirMinhaConta: _abrirMinhaConta,
        onAbrirAjuda: _abrirAjuda,
        onAbrirContatos: _abrirContatos,
        onAbrirSobre: _abrirSobre,
        onLogoutConfirmado: _realizarLogoutDrawer,
      ),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1B5E20),
        foregroundColor: Colors.white,
        title: const Text(
          'EcoMapeia 1.0',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
        actions: <Widget>[
          IconButton(
            tooltip: 'Legenda das categorias',
            onPressed: _abrirLegendaSemiotica,
            icon: const Icon(Icons.info_outline),
          ),
          IconButton(
            tooltip: 'Atualizar ocorrências',
            onPressed: _carregandoOcorrencias ? null : _carregarOcorrencias,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Stack(
        children: <Widget>[
          FlutterMap(
            mapController: _mapController,
            options: const MapOptions(
              initialCenter: _centroUrbanoInicial,
              initialZoom: _zoomInicial,
            ),
            children: <Widget>[
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'br.edu.unifan.tcc.ecomapeia',
              ),
              if (_posicaoUsuario != null)
                MarkerLayer(
                  markers: <Marker>[
                    Marker(
                      point: _posicaoUsuario!,
                      width: 28,
                      height: 28,
                      child: Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFF2563EB).withValues(alpha: 0.2),
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: Container(
                          width: 14,
                          height: 14,
                          decoration: BoxDecoration(
                            color: const Color(0xFF2563EB),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2.5),
                            boxShadow: const <BoxShadow>[
                              BoxShadow(
                                color: Color(0x33000000),
                                blurRadius: 4,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              MarkerLayer(markers: _construirMarcadoresOcorrencias()),
            ],
          ),
          if (exibindoProgresso)
            Positioned(
              top: 12,
              left: 0,
              right: 0,
              child: Center(
                child: Material(
                  elevation: 3,
                  borderRadius: BorderRadius.circular(24),
                  color: Colors.white.withValues(alpha: 0.95),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.2,
                            color: Color(0xFF1B5E20),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Flexible(
                          child: Text(
                            _processandoAcao
                                ? 'Obtendo localização...'
                                : 'Atualizando ocorrências...',
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF1E293B),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          Positioned.fill(
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Stack(
                  children: <Widget>[
                    Align(
                      alignment: Alignment.bottomCenter,
                      child: FloatingActionButton.extended(
                        heroTag: 'fab_denunciar_foco',
                        backgroundColor: const Color(0xFF1B5E20),
                        foregroundColor: Colors.white,
                        onPressed: _processandoAcao
                            ? null
                            : _iniciarFluxoDenuncia,
                        icon: const Icon(Icons.add_a_photo),
                        label: const Text(
                          'Denunciar Foco',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                    Positioned(
                      right: 0,
                      bottom: 72,
                      child: FloatingActionButton.small(
                        heroTag: 'fab_minha_localizacao',
                        tooltip: 'Minha localização',
                        backgroundColor: Colors.white,
                        foregroundColor: const Color(0xFF1B5E20),
                        onPressed: _processandoAcao
                            ? null
                            : _centralizarNoUsuario,
                        child: const Icon(Icons.my_location),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
