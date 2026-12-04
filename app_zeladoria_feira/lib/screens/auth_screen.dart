import 'package:material_ui/material_ui.dart';

import '../services/auth_service.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({
    super.key,
    required this.authService,
    this.mensagemContexto,
    this.abaInicial = 0,
  });

  final AuthService authService;
  final String? mensagemContexto;
  final int abaInicial;

  static final RegExp _regexMaiuscula = RegExp(r'[A-ZÀ-Ý]');
  static final RegExp _regexMinuscula = RegExp(r'[a-zà-ý]');
  static final RegExp _regexCaractereEspecial = RegExp(r'[^a-zA-Z0-9À-ÿ\s]');

  static bool possuiTamanhoMinimo(String senha) => senha.length >= 8;

  static bool possuiLetraMaiuscula(String senha) =>
      _regexMaiuscula.hasMatch(senha);

  static bool possuiLetraMinuscula(String senha) =>
      _regexMinuscula.hasMatch(senha);

  static bool possuiCaractereEspecial(String senha) =>
      _regexCaractereEspecial.hasMatch(senha);

  static String? validarSenhaCadastro(String? valor) {
    final String senha = valor ?? '';
    if (!possuiTamanhoMinimo(senha)) {
      return 'A senha deve ter no mínimo 8 caracteres.';
    }
    if (!possuiLetraMaiuscula(senha)) {
      return 'Inclua pelo menos uma letra maiúscula.';
    }
    if (!possuiLetraMinuscula(senha)) {
      return 'Inclua pelo menos uma letra minúscula.';
    }
    if (!possuiCaractereEspecial(senha)) {
      return 'Inclua pelo menos um caractere especial (ex: @, #, !, _).';
    }
    return null;
  }

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen>
    with SingleTickerProviderStateMixin {
  static const Color _corPrimaria = Color(0xFF1B5E20);
  static final RegExp _regexEmail = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  late final TabController _tabController;

  final GlobalKey<FormState> _loginFormKey = GlobalKey<FormState>();
  final GlobalKey<FormState> _cadastroFormKey = GlobalKey<FormState>();

  final TextEditingController _loginEmailController = TextEditingController();
  final TextEditingController _loginSenhaController = TextEditingController();

  final TextEditingController _cadastroNomeController = TextEditingController();
  final TextEditingController _cadastroEmailController =
      TextEditingController();
  final TextEditingController _cadastroSenhaController =
      TextEditingController();
  final TextEditingController _cadastroConfirmarSenhaController =
      TextEditingController();

  bool _ocultarLoginSenha = true;
  bool _ocultarCadastroSenha = true;
  bool _ocultarConfirmarSenha = true;
  bool _carregando = false;
  String? _mensagemErro;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 2,
      vsync: this,
      initialIndex: widget.abaInicial.clamp(0, 1),
    );
    _tabController.addListener(() {
      if (!mounted) return;
      setState(() {
        _mensagemErro = null;
      });
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _loginEmailController.dispose();
    _loginSenhaController.dispose();
    _cadastroNomeController.dispose();
    _cadastroEmailController.dispose();
    _cadastroSenhaController.dispose();
    _cadastroConfirmarSenhaController.dispose();
    super.dispose();
  }

  String? _validarEmail(String? valor) {
    final String texto = (valor ?? '').trim();
    if (texto.isEmpty) {
      return 'Informe seu e-mail.';
    }
    if (!_regexEmail.hasMatch(texto)) {
      return 'Informe um e-mail válido.';
    }
    return null;
  }

  Future<void> _submeterLogin() async {
    if (_carregando) return;
    if (!(_loginFormKey.currentState?.validate() ?? false)) return;

    FocusScope.of(context).unfocus();
    setState(() {
      _carregando = true;
      _mensagemErro = null;
    });

    try {
      await widget.authService.login(
        email: _loginEmailController.text,
        senha: _loginSenhaController.text,
      );
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on AuthApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _carregando = false;
        _mensagemErro = e.mensagem;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _carregando = false;
        _mensagemErro = 'Não foi possível realizar o login. Tente novamente.';
      });
    }
  }

  Future<void> _submeterCadastro() async {
    if (_carregando) return;
    if (!(_cadastroFormKey.currentState?.validate() ?? false)) return;

    FocusScope.of(context).unfocus();
    setState(() {
      _carregando = true;
      _mensagemErro = null;
    });

    try {
      await widget.authService.cadastrar(
        nome: _cadastroNomeController.text,
        email: _cadastroEmailController.text,
        senha: _cadastroSenhaController.text,
      );
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on AuthApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _carregando = false;
        _mensagemErro = e.mensagem;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _carregando = false;
        _mensagemErro = 'Não foi possível concluir o cadastro. Tente novamente.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool exibindoCadastro = _tabController.index == 1;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: _corPrimaria,
        foregroundColor: Colors.white,
        title: const Text(
          'Acesso Cidadão',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          indicatorWeight: 3,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          labelStyle: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14.5,
          ),
          onTap: (int index) {
            if (_carregando) {
              _tabController.index = _tabController.previousIndex;
            }
          },
          tabs: const <Widget>[
            Tab(text: 'Entrar'),
            Tab(text: 'Criar Conta'),
          ],
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              if (widget.mensagemContexto != null &&
                  widget.mensagemContexto!.trim().isNotEmpty) ...<Widget>[
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFECFDF5),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFF86EFAC)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      const Icon(
                        Icons.info_outline,
                        color: _corPrimaria,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          widget.mensagemContexto!,
                          style: const TextStyle(
                            color: Color(0xFF14532D),
                            fontSize: 13.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
              ],
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                  boxShadow: const <BoxShadow>[
                    BoxShadow(
                      color: Color(0x0A000000),
                      blurRadius: 10,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: exibindoCadastro
                    ? _construirFormularioCadastro()
                    : _construirFormularioLogin(),
              ),
              if (_mensagemErro != null) ...<Widget>[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEF2F2),
                    borderRadius: BorderRadius.circular(12),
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
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _mensagemErro!,
                          style: const TextStyle(
                            color: Color(0xFF991B1B),
                            fontSize: 13.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _construirFormularioLogin() {
    return Form(
      key: _loginFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const Text(
            'Bem-vindo de volta',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Acesse sua conta para registrar denúncias e colaborar na validação comunitária.',
            style: TextStyle(fontSize: 13, color: Color(0xFF64748B)),
          ),
          const SizedBox(height: 20),
          TextFormField(
            controller: _loginEmailController,
            enabled: !_carregando,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            validator: _validarEmail,
            decoration: InputDecoration(
              labelText: 'E-mail',
              prefixIcon: const Icon(Icons.email_outlined),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _loginSenhaController,
            enabled: !_carregando,
            obscureText: _ocultarLoginSenha,
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => _submeterLogin(),
            validator: (String? valor) {
              if (valor == null || valor.isEmpty) {
                return 'Informe sua senha.';
              }
              return null;
            },
            decoration: InputDecoration(
              labelText: 'Senha',
              prefixIcon: const Icon(Icons.lock_outline),
              suffixIcon: IconButton(
                tooltip: _ocultarLoginSenha
                    ? 'Mostrar senha'
                    : 'Ocultar senha',
                onPressed: () {
                  setState(() {
                    _ocultarLoginSenha = !_ocultarLoginSenha;
                  });
                },
                icon: Icon(
                  _ocultarLoginSenha
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          const SizedBox(height: 22),
          _BotaoAcaoAuth(
            rotulo: 'ENTRAR',
            rotuloCarregando: 'ENTRANDO...',
            carregando: _carregando,
            onPressed: _submeterLogin,
          ),
        ],
      ),
    );
  }

  Widget _construirFormularioCadastro() {
    return Form(
      key: _cadastroFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const Text(
            'Criar conta gratuita',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Cadastro rápido e protegido para participação cidadã em Feira de Santana.',
            style: TextStyle(fontSize: 13, color: Color(0xFF64748B)),
          ),
          const SizedBox(height: 20),
          TextFormField(
            controller: _cadastroNomeController,
            enabled: !_carregando,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            validator: (String? valor) {
              final String texto = (valor ?? '').trim();
              if (texto.length < 3) {
                return 'Informe seu nome completo (mínimo 3 caracteres).';
              }
              return null;
            },
            decoration: InputDecoration(
              labelText: 'Nome completo',
              prefixIcon: const Icon(Icons.person_outline),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _cadastroEmailController,
            enabled: !_carregando,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            validator: _validarEmail,
            decoration: InputDecoration(
              labelText: 'E-mail',
              prefixIcon: const Icon(Icons.email_outlined),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _cadastroSenhaController,
            enabled: !_carregando,
            obscureText: _ocultarCadastroSenha,
            textInputAction: TextInputAction.next,
            validator: AuthScreen.validarSenhaCadastro,
            decoration: InputDecoration(
              labelText: 'Senha',
              errorMaxLines: 2,
              prefixIcon: const Icon(Icons.lock_outline),
              suffixIcon: IconButton(
                tooltip: _ocultarCadastroSenha
                    ? 'Mostrar senha'
                    : 'Ocultar senha',
                onPressed: () {
                  setState(() {
                    _ocultarCadastroSenha = !_ocultarCadastroSenha;
                  });
                },
                icon: Icon(
                  _ocultarCadastroSenha
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          const SizedBox(height: 10),
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: _cadastroSenhaController,
            builder: (BuildContext context, TextEditingValue value, _) {
              final String senhaAtual = value.text;
              return _ChecklistRequisitosSenha(senha: senhaAtual);
            },
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _cadastroConfirmarSenhaController,
            enabled: !_carregando,
            obscureText: _ocultarConfirmarSenha,
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => _submeterCadastro(),
            validator: (String? valor) {
              if (valor == null || valor.isEmpty) {
                return 'Confirme sua senha.';
              }
              if (valor != _cadastroSenhaController.text) {
                return 'As senhas não coincidem.';
              }
              return null;
            },
            decoration: InputDecoration(
              labelText: 'Confirmar senha',
              prefixIcon: const Icon(Icons.verified_user_outlined),
              suffixIcon: IconButton(
                tooltip: _ocultarConfirmarSenha
                    ? 'Mostrar confirmação'
                    : 'Ocultar confirmação',
                onPressed: () {
                  setState(() {
                    _ocultarConfirmarSenha = !_ocultarConfirmarSenha;
                  });
                },
                icon: Icon(
                  _ocultarConfirmarSenha
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Icon(
                  Icons.privacy_tip_outlined,
                  size: 18,
                  color: Color(0xFF475569),
                ),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Solicitamos apenas os dados essenciais (LGPD) para evitar spam e permitir acompanhar suas denúncias.',
                    style: TextStyle(
                      fontSize: 12,
                      color: Color(0xFF475569),
                      height: 1.35,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _BotaoAcaoAuth(
            rotulo: 'CRIAR CONTA',
            rotuloCarregando: 'CRIANDO CONTA...',
            carregando: _carregando,
            onPressed: _submeterCadastro,
          ),
        ],
      ),
    );
  }
}

class _ChecklistRequisitosSenha extends StatelessWidget {
  const _ChecklistRequisitosSenha({required this.senha});

  final String senha;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Text(
            'Requisitos da senha:',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Color(0xFF334155),
            ),
          ),
          const SizedBox(height: 6),
          _ItemRequisitoSenha(
            atendido: AuthScreen.possuiTamanhoMinimo(senha),
            texto: 'Mínimo de 8 caracteres',
          ),
          const SizedBox(height: 4),
          _ItemRequisitoSenha(
            atendido: AuthScreen.possuiLetraMaiuscula(senha),
            texto: 'Pelo menos uma letra maiúscula',
          ),
          const SizedBox(height: 4),
          _ItemRequisitoSenha(
            atendido: AuthScreen.possuiLetraMinuscula(senha),
            texto: 'Pelo menos uma letra minúscula',
          ),
          const SizedBox(height: 4),
          _ItemRequisitoSenha(
            atendido: AuthScreen.possuiCaractereEspecial(senha),
            texto: 'Pelo menos um caractere especial (ex: @, #, !, _)',
          ),
        ],
      ),
    );
  }
}

class _ItemRequisitoSenha extends StatelessWidget {
  const _ItemRequisitoSenha({required this.atendido, required this.texto});

  final bool atendido;
  final String texto;

  @override
  Widget build(BuildContext context) {
    final Color cor = atendido
        ? const Color(0xFF15803D)
        : const Color(0xFF64748B);

    return Row(
      children: <Widget>[
        Icon(
          atendido ? Icons.check_circle : Icons.radio_button_unchecked,
          size: 15,
          color: cor,
        ),
        const SizedBox(width: 7),
        Expanded(
          child: Text(
            texto,
            style: TextStyle(
              fontSize: 12,
              color: cor,
              fontWeight: atendido ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ),
      ],
    );
  }
}

class _BotaoAcaoAuth extends StatelessWidget {
  const _BotaoAcaoAuth({
    required this.rotulo,
    required this.rotuloCarregando,
    required this.carregando,
    required this.onPressed,
  });

  final String rotulo;
  final String rotuloCarregando;
  final bool carregando;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 50,
      child: FilledButton(
        style: FilledButton.styleFrom(
          backgroundColor: const Color(0xFF1B5E20),
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        onPressed: carregando ? null : onPressed,
        child: carregando
            ? Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Flexible(
                    child: Text(
                      rotuloCarregando,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              )
            : Text(
                rotulo,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.4,
                ),
              ),
      ),
    );
  }
}
