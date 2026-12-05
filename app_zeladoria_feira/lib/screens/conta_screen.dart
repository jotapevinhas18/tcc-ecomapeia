import 'package:material_ui/material_ui.dart';

import '../constants/categorias_residuos.dart';
import '../models/ocorrencia_model.dart';
import '../models/usuario_model.dart';
import '../services/auth_service.dart';
import '../services/ocorrencia_service.dart';
import '../utils/seguranca_validators.dart';
import '../widgets/detalhes_ocorrencia_sheet.dart';
import 'auth_screen.dart';

class ContaScreen extends StatefulWidget {
  const ContaScreen({
    super.key,
    required this.authService,
    required this.ocorrenciaService,
    this.onOcorrenciaAtualizada,
    this.onLogoutRealizado,
  });

  final AuthService authService;
  final OcorrenciaService ocorrenciaService;
  final ValueChanged<OcorrenciaModel>? onOcorrenciaAtualizada;
  final Future<void> Function()? onLogoutRealizado;

  @override
  State<ContaScreen> createState() => _ContaScreenState();
}

class _ContaScreenState extends State<ContaScreen> {
  static const Color _corPrimaria = Color(0xFF1B5E20);

  List<OcorrenciaModel> _minhasDenuncias = const <OcorrenciaModel>[];
  bool _carregando = true;
  String? _mensagemErro;

  @override
  void initState() {
    super.initState();
    final String? token = widget.authService.token;
    if (!widget.authService.isLoggedIn || token == null || token.trim().isEmpty) {
      _carregando = false;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        Navigator.of(context).pushReplacement(
          MaterialPageRoute<bool>(
            builder: (_) => AuthScreen(
              authService: widget.authService,
              mensagemContexto:
                  'Entre na sua conta para visualizar suas denúncias.',
            ),
          ),
        );
      });
      return;
    }
    _carregarMinhasDenuncias();
  }

  Future<void> _carregarMinhasDenuncias() async {
    final String? token = widget.authService.token;
    if (!widget.authService.isLoggedIn || token == null || token.isEmpty) {
      if (!mounted) return;
      setState(() {
        _carregando = false;
        _minhasDenuncias = const <OcorrenciaModel>[];
      });
      return;
    }

    setState(() {
      _carregando = true;
      _mensagemErro = null;
    });

    try {
      final List<OcorrenciaModel> lista = await widget.ocorrenciaService
          .listarMinhasOcorrencias(token);
      if (!mounted) return;
      setState(() {
        _minhasDenuncias = lista;
        _carregando = false;
      });
    } on OcorrenciaApiException catch (e) {
      if (e.isNaoAutorizado) {
        await _tratarSessaoExpirada(e.mensagem);
        return;
      }
      if (!mounted) return;
      setState(() {
        _carregando = false;
        _mensagemErro = e.mensagem;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _carregando = false;
        _mensagemErro = 'Não foi possível carregar suas denúncias.';
      });
    }
  }

  Future<void> _tratarSessaoExpirada(String mensagem) async {
    await widget.authService.logout();
    if (widget.onLogoutRealizado != null) {
      await widget.onLogoutRealizado!();
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(mensagem),
          backgroundColor: const Color(0xFFB91C1C),
          behavior: SnackBarBehavior.floating,
        ),
      );
    await Navigator.of(context).pushReplacement(
      MaterialPageRoute<bool>(
        builder: (_) => AuthScreen(
          authService: widget.authService,
          mensagemContexto: 'Sua sessão expirou. Faça login novamente.',
        ),
      ),
    );
  }

  Future<void> _confirmarLogout() async {
    final bool? confirmar = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Sair da conta'),
          content: const Text('Deseja encerrar sua sessão atual?'),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFDC2626),
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Sair'),
            ),
          ],
        );
      },
    );

    if (confirmar != true) return;
    await widget.authService.logout();
    if (widget.onLogoutRealizado != null) {
      await widget.onLogoutRealizado!();
    }
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  void _abrirDetalhes(OcorrenciaModel ocorrencia) {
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
          authService: widget.authService,
          ocorrenciaService: widget.ocorrenciaService,
          onOcorrenciaAtualizada: (OcorrenciaModel atualizada) {
            if (mounted) {
              setState(() {
                _minhasDenuncias = _minhasDenuncias.map((OcorrenciaModel item) {
                  if (item.idOcorrencia == atualizada.idOcorrencia) {
                    return atualizada;
                  }
                  return item;
                }).toList();
              });
            }
            widget.onOcorrenciaAtualizada?.call(atualizada);
          },
          onSessaoExpirada: () async {
            if (widget.onLogoutRealizado != null) {
              await widget.onLogoutRealizado!();
            }
            if (!mounted) return;
            setState(() {
              _minhasDenuncias = const <OcorrenciaModel>[];
            });
            Navigator.of(context).pushReplacement(
              MaterialPageRoute<bool>(
                builder: (_) => AuthScreen(
                  authService: widget.authService,
                  mensagemContexto: 'Sua sessão expirou. Faça login novamente.',
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.authService,
      builder: (BuildContext context, _) {
        final UsuarioModel? usuario = widget.authService.usuario;

        return Scaffold(
          backgroundColor: const Color(0xFFF8FAFC),
          appBar: AppBar(
            backgroundColor: _corPrimaria,
            foregroundColor: Colors.white,
            title: const Text(
              'Minha Conta',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
          ),
          body: RefreshIndicator(
            color: _corPrimaria,
            onRefresh: _carregarMinhasDenuncias,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
              children: <Widget>[
                if (usuario != null)
                  _CardPerfilSuperior(
                    usuario: usuario,
                    onSairTap: _confirmarLogout,
                  ),
                const SizedBox(height: 20),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    'Minhas Denúncias',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                if (_carregando)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 48),
                    child: Center(
                      child: CircularProgressIndicator(color: _corPrimaria),
                    ),
                  )
                else if (_mensagemErro != null)
                  _CardErroMinhasDenuncias(
                    mensagem: _mensagemErro!,
                    onTentarNovamente: _carregarMinhasDenuncias,
                  )
                else if (_minhasDenuncias.isEmpty)
                  const _CardEstadoVazioDenuncias()
                else
                  ..._minhasDenuncias.map((OcorrenciaModel ocorrencia) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _CardMinhaDenunciaItem(
                        ocorrencia: ocorrencia,
                        onTap: () => _abrirDetalhes(ocorrencia),
                      ),
                    );
                  }),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _CardPerfilSuperior extends StatelessWidget {
  const _CardPerfilSuperior({
    required this.usuario,
    required this.onSairTap,
  });

  final UsuarioModel usuario;
  final VoidCallback onSairTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: <Widget>[
          CircleAvatar(
            radius: 26,
            backgroundColor: const Color(0xFF1B5E20),
            foregroundColor: Colors.white,
            child: Text(
              usuario.iniciais,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  usuario.nome,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  usuario.email,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF64748B),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFFDC2626),
              side: const BorderSide(color: Color(0xFFFCA5A5)),
            ),
            onPressed: onSairTap,
            icon: const Icon(Icons.logout, size: 17),
            label: const Text('Sair'),
          ),
        ],
      ),
    );
  }
}

class _CardErroMinhasDenuncias extends StatelessWidget {
  const _CardErroMinhasDenuncias({
    required this.mensagem,
    required this.onTentarNovamente,
  });

  final String mensagem;
  final VoidCallback onTentarNovamente;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFFECACA)),
      ),
      child: Column(
        children: <Widget>[
          const Icon(
            Icons.cloud_off_outlined,
            size: 40,
            color: Color(0xFFDC2626),
          ),
          const SizedBox(height: 10),
          Text(
            mensagem,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFF334155),
              fontSize: 13.5,
            ),
          ),
          const SizedBox(height: 14),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF1B5E20),
              foregroundColor: Colors.white,
            ),
            onPressed: onTentarNovamente,
            icon: const Icon(Icons.refresh, size: 18),
            label: const Text('Tentar novamente'),
          ),
        ],
      ),
    );
  }
}

class _CardEstadoVazioDenuncias extends StatelessWidget {
  const _CardEstadoVazioDenuncias();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: const Column(
        children: <Widget>[
          Icon(
            Icons.add_location_alt_outlined,
            size: 44,
            color: Color(0xFF94A3B8),
          ),
          SizedBox(height: 12),
          Text(
            "Você ainda não registrou nenhuma denúncia. Toque em 'Denunciar Foco' no mapa para começar.",
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Color(0xFF475569),
              fontSize: 14,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

class _CardMinhaDenunciaItem extends StatelessWidget {
  const _CardMinhaDenunciaItem({
    required this.ocorrencia,
    required this.onTap,
  });

  final OcorrenciaModel ocorrencia;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final CategoriaResiduo categoria = CategoriasResiduos.obterPorCodigo(
      ocorrencia.categoriaResiduo,
    );
    final String? primeiraFoto = ocorrencia.fotos
        .where(SegurancaValidators.urlImagemRemotaSegura)
        .firstOrNull;

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: SizedBox(
                  width: 76,
                  height: 76,
                  child: primeiraFoto != null
                      ? Image.network(
                          primeiraFoto,
                          fit: BoxFit.cover,
                          loadingBuilder:
                              (
                                BuildContext context,
                                Widget child,
                                ImageChunkEvent? progress,
                              ) {
                                if (progress == null) return child;
                                return Container(
                                  color: const Color(0xFFF1F5F9),
                                  alignment: Alignment.center,
                                  child: const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  ),
                                );
                              },
                          errorBuilder: (_, _, _) {
                            return _FallbackMiniaturaCategoria(
                              categoria: categoria,
                            );
                          },
                        )
                      : _FallbackMiniaturaCategoria(categoria: categoria),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Icon(categoria.icone, size: 16, color: categoria.cor),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            categoria.titulo,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      ocorrencia.descricao,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF475569),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: <Widget>[
                        StatusColetaBadge(status: ocorrencia.statusColeta),
                        if (ocorrencia.dataHoraRegistro.isNotEmpty)
                          Text(
                            ocorrencia.dataHoraRegistro,
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: Color(0xFF64748B),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FallbackMiniaturaCategoria extends StatelessWidget {
  const _FallbackMiniaturaCategoria({required this.categoria});

  final CategoriaResiduo categoria;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: categoria.cor.withValues(alpha: 0.14),
      alignment: Alignment.center,
      child: Icon(categoria.icone, color: categoria.cor, size: 30),
    );
  }
}
