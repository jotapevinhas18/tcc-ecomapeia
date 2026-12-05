import 'dart:io';

import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../constants/categorias_residuos.dart';
import '../services/ocorrencia_service.dart';
import '../utils/seguranca_validators.dart';

enum ResultadoNovaDenuncia { enviada, sessaoExpirada }

class NovaDenunciaSheet extends StatefulWidget {
  const NovaDenunciaSheet({
    super.key,
    required this.latitude,
    required this.longitude,
    required this.fotoInicial,
    required this.ocorrenciaService,
    required this.token,
    this.capturarFotoOverride,
  });

  final double latitude;
  final double longitude;
  final XFile fotoInicial;
  final OcorrenciaService ocorrenciaService;
  final String token;
  final Future<XFile?> Function()? capturarFotoOverride;

  @override
  State<NovaDenunciaSheet> createState() => _NovaDenunciaSheetState();
}

class _NovaDenunciaSheetState extends State<NovaDenunciaSheet> {
  final TextEditingController _observacaoController = TextEditingController();
  final ImagePicker _imagePicker = ImagePicker();

  late XFile _fotoAtual;
  String? _categoriaSelecionada;
  bool _enviando = false;
  String? _mensagemErro;

  @override
  void initState() {
    super.initState();
    _fotoAtual = widget.fotoInicial;
  }

  @override
  void dispose() {
    _observacaoController.dispose();
    super.dispose();
  }

  Future<void> _tirarOutraFoto() async {
    if (_enviando) return;
    try {
      final XFile? novaFoto = widget.capturarFotoOverride != null
          ? await widget.capturarFotoOverride!()
          : await _imagePicker.pickImage(
              source: ImageSource.camera,
              imageQuality: 70,
              maxWidth: 1600,
            );
      if (novaFoto != null && mounted) {
        setState(() {
          _fotoAtual = novaFoto;
          _mensagemErro = null;
        });
      }
    } on PlatformException {
      if (!mounted) return;
      setState(() {
        _mensagemErro =
            'Não foi possível acessar a câmera. Verifique as permissões do aparelho.';
      });
    }
  }

  Future<void> _enviarDenuncia() async {
    if (_enviando) return;

    if (SegurancaValidators.sanitizarLinhaUnica(widget.token).isEmpty) {
      Navigator.of(context).pop(ResultadoNovaDenuncia.sessaoExpirada);
      return;
    }

    final String? erroCoordenadas = SegurancaValidators.validarCoordenadas(
      latitude: widget.latitude,
      longitude: widget.longitude,
    );
    if (erroCoordenadas != null) {
      setState(() {
        _mensagemErro = erroCoordenadas;
      });
      return;
    }

    if (_categoriaSelecionada == null) {
      setState(() {
        _mensagemErro =
            'Selecione manualmente a categoria do resíduo antes de enviar.';
      });
      return;
    }

    final String? erroCategoria = SegurancaValidators.validarCategoriaResiduo(
      _categoriaSelecionada,
    );
    if (erroCategoria != null) {
      setState(() {
        _mensagemErro = erroCategoria;
      });
      return;
    }

    final String? erroDescricao =
        SegurancaValidators.validarDescricaoOcorrencia(
          _observacaoController.text,
        );
    if (erroDescricao != null) {
      setState(() {
        _mensagemErro = erroDescricao;
      });
      return;
    }

    final String? erroExtensao = SegurancaValidators.validarExtensaoImagem(
      _fotoAtual.path,
    );
    if (erroExtensao != null) {
      setState(() {
        _mensagemErro = erroExtensao;
      });
      return;
    }

    setState(() {
      _enviando = true;
      _mensagemErro = null;
    });

    try {
      await widget.ocorrenciaService.criarOcorrencia(
        latitude: widget.latitude,
        longitude: widget.longitude,
        categoriaResiduo: _categoriaSelecionada!,
        descricao: SegurancaValidators.sanitizarDescricaoOcorrencia(
          _observacaoController.text,
        ),
        fotoPath: _fotoAtual.path,
        token: widget.token,
      );

      if (!mounted) return;
      Navigator.of(context).pop(ResultadoNovaDenuncia.enviada);
    } on OcorrenciaApiException catch (e) {
      if (!mounted) return;
      if (e.isNaoAutorizado) {
        Navigator.of(context).pop(ResultadoNovaDenuncia.sessaoExpirada);
        return;
      }
      setState(() {
        _enviando = false;
        _mensagemErro = e.mensagem;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _enviando = false;
        _mensagemErro =
            'Ocorreu um erro inesperado ao enviar a denúncia. Tente novamente.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final double bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return PopScope(
      canPop: !_enviando,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.only(bottom: bottomInset),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFCBD5E1),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                Text(
                  'Nova Denúncia de Descarte',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 14),
                _PreviaFotoCard(
                  fotoPath: _fotoAtual.path,
                  desabilitado: _enviando,
                  onRetirarFoto: _tirarOutraFoto,
                ),
                const SizedBox(height: 14),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFCBD5E1)),
                  ),
                  child: Row(
                    children: <Widget>[
                      const Icon(
                        Icons.gps_fixed,
                        color: Color(0xFF15803D),
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'GPS Automático: ${widget.latitude.toStringAsFixed(5)}, ${widget.longitude.toStringAsFixed(5)}',
                          style: const TextStyle(
                            color: Color(0xFF334155),
                            fontWeight: FontWeight.w600,
                            fontSize: 13.5,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(
                        Icons.lock,
                        color: Color(0xFF64748B),
                        size: 18,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Selecione a categoria do resíduo (NBR 10.004)',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 8),
                Column(
                  children: CategoriasResiduos.todas.map((
                    CategoriaResiduo categoria,
                  ) {
                    final bool selecionada =
                        _categoriaSelecionada == categoria.codigo;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: _CategoriaSelectorCard(
                        categoria: categoria,
                        selecionada: selecionada,
                        desabilitada: _enviando,
                        onTap: () {
                          setState(() {
                            _categoriaSelecionada = categoria.codigo;
                            _mensagemErro = null;
                          });
                        },
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _observacaoController,
                  enabled: !_enviando,
                  maxLines: 2,
                  maxLength: SegurancaValidators.limiteMaximoDescricao,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    labelText: 'Observação (opcional)',
                    hintText:
                        'Observação (ex: próximo ao poste, terreno baldio)',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                ),
                if (_mensagemErro != null) ...<Widget>[
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEF2F2),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFFCA5A5)),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        const Icon(
                          Icons.error_outline,
                          color: Color(0xFFDC2626),
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _mensagemErro!,
                            style: const TextStyle(
                              color: Color(0xFF991B1B),
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF1B5E20),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: _enviando ? null : _enviarDenuncia,
                    child: _enviando
                        ? const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: <Widget>[
                              SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  color: Colors.white,
                                ),
                              ),
                              SizedBox(width: 12),
                              Flexible(
                                child: Text(
                                  'ENVIANDO DENÚNCIA...',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ),
                            ],
                          )
                        : const Text(
                            'ENVIAR DENÚNCIA',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.5,
                            ),
                          ),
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

class _PreviaFotoCard extends StatelessWidget {
  const _PreviaFotoCard({
    required this.fotoPath,
    required this.desabilitado,
    required this.onRetirarFoto,
  });

  final String fotoPath;
  final bool desabilitado;
  final VoidCallback onRetirarFoto;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: <Widget>[
        ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: Container(
            height: 190,
            width: double.infinity,
            color: const Color(0xFFE2E8F0),
            child: Image.file(
              File(fotoPath),
              fit: BoxFit.cover,
              errorBuilder:
                  (BuildContext context, Object error, StackTrace? stackTrace) {
                    return const Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Icon(
                            Icons.photo_outlined,
                            size: 40,
                            color: Color(0xFF64748B),
                          ),
                          SizedBox(height: 6),
                          Text(
                            'Prévia da foto indisponível',
                            style: TextStyle(color: Color(0xFF475569)),
                          ),
                        ],
                      ),
                    );
                  },
            ),
          ),
        ),
        Positioned(
          right: 10,
          bottom: 10,
          child: Material(
            color: Colors.black.withValues(alpha: 0.68),
            borderRadius: BorderRadius.circular(20),
            child: InkWell(
              onTap: desabilitado ? null : onRetirarFoto,
              borderRadius: BorderRadius.circular(20),
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(
                      Icons.camera_alt_outlined,
                      color: Colors.white,
                      size: 16,
                    ),
                    SizedBox(width: 6),
                    Text(
                      'Tirar outra foto',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _CategoriaSelectorCard extends StatelessWidget {
  const _CategoriaSelectorCard({
    required this.categoria,
    required this.selecionada,
    required this.desabilitada,
    required this.onTap,
  });

  final CategoriaResiduo categoria;
  final bool selecionada;
  final bool desabilitada;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selecionada
          ? categoria.cor.withValues(alpha: 0.10)
          : const Color(0xFFFFFFFF),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: desabilitada ? null : onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selecionada ? categoria.cor : const Color(0xFFE2E8F0),
              width: selecionada ? 2 : 1,
            ),
          ),
          child: Row(
            children: <Widget>[
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: categoria.cor,
                  shape: BoxShape.circle,
                ),
                child: Icon(categoria.icone, color: Colors.white, size: 20),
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
                        color: Color(0xFF0F172A),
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
              if (selecionada)
                Icon(Icons.check_circle, color: categoria.cor, size: 22)
              else
                const Icon(
                  Icons.radio_button_unchecked,
                  color: Color(0xFFCBD5E1),
                  size: 22,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
