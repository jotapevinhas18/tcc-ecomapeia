import 'package:material_ui/material_ui.dart';

import '../models/usuario_model.dart';
import '../services/auth_service.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({
    super.key,
    required this.authService,
    required this.onAbrirAuth,
    required this.onAbrirMinhaConta,
    required this.onAbrirAjuda,
    required this.onAbrirContatos,
    required this.onLogoutConfirmado,
  });

  final AuthService authService;
  final Future<void> Function() onAbrirAuth;
  final Future<void> Function() onAbrirMinhaConta;
  final Future<void> Function() onAbrirAjuda;
  final Future<void> Function() onAbrirContatos;
  final Future<void> Function() onLogoutConfirmado;

  static const Color _corPrimaria = Color(0xFF1B5E20);

  Future<void> _confirmarLogout(BuildContext context) async {
    final bool? confirmar = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Sair da conta'),
          content: const Text(
            'Deseja encerrar sua sessão atual? Você continuará podendo explorar o mapa em modo visitante.',
          ),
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

    if (confirmar == true && context.mounted) {
      Navigator.of(context).pop();
      await onLogoutConfirmado();
    }
  }

  void _exibirDialogoSobre(BuildContext context) {
    Navigator.of(context).pop();
    showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Row(
            children: <Widget>[
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.asset(
                  'assets/icon/ecomapeia_logo.png',
                  width: 32,
                  height: 32,
                  errorBuilder: (_, _, _) => const Icon(
                    Icons.eco_outlined,
                    color: _corPrimaria,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      'Sobre o EcoMapeia',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Versão 1.0',
                      style: TextStyle(
                        fontSize: 12,
                        color: Color(0xFF64748B),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          content: const SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'O EcoMapeia é uma iniciativa de Cidadania Digital baseada em Informação Geográfica Voluntária (VGI), voltada ao monitoramento colaborativo de focos de descarte irregular de resíduos sólidos em ambientes urbanos.',
                  style: TextStyle(
                    fontSize: 14,
                    color: Color(0xFF1E293B),
                    height: 1.4,
                  ),
                ),
                SizedBox(height: 12),
                Text(
                  'Por meio de georreferenciamento automático, registro fotográfico e classificação semiótica alinhada à ABNT NBR 10.004 e à Política Nacional de Resíduos Sólidos (Lei nº 12.305/2010), o aplicativo apoia a zeladoria em ambientes urbanos, a vigilância ambiental e a Saúde Única.',
                  style: TextStyle(
                    fontSize: 13.5,
                    color: Color(0xFF475569),
                    height: 1.4,
                  ),
                ),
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

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: authService,
      builder: (BuildContext context, _) {
        final bool logado = authService.isLoggedIn;
        final UsuarioModel? usuario = authService.usuario;

        return Drawer(
          backgroundColor: Colors.white,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              _CabecalhoDrawer(
                logado: logado,
                usuario: usuario,
                onEntrarTap: () async {
                  Navigator.of(context).pop();
                  await onAbrirAuth();
                },
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  children: <Widget>[
                    ListTile(
                      leading: const Icon(
                        Icons.map_outlined,
                        color: _corPrimaria,
                      ),
                      title: const Text(
                        'Mapa de Focos',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      onTap: () => Navigator.of(context).pop(),
                    ),
                    ListTile(
                      leading: const Icon(
                        Icons.person_outline,
                        color: Color(0xFF334155),
                      ),
                      title: const Text('Minha Conta'),
                      subtitle: Text(
                        logado
                            ? 'Perfil e histórico de denúncias'
                            : 'Entre para ver suas denúncias',
                        style: const TextStyle(fontSize: 12),
                      ),
                      onTap: () async {
                        Navigator.of(context).pop();
                        if (logado) {
                          await onAbrirMinhaConta();
                        } else {
                          await onAbrirAuth();
                        }
                      },
                    ),
                    ListTile(
                      leading: const Icon(
                        Icons.help_outline,
                        color: Color(0xFF334155),
                      ),
                      title: const Text('Ajuda e Categorias'),
                      onTap: () async {
                        Navigator.of(context).pop();
                        await onAbrirAjuda();
                      },
                    ),
                    ListTile(
                      leading: const Icon(
                        Icons.phone_in_talk_outlined,
                        color: Color(0xFF334155),
                      ),
                      title: const Text('Contatos Úteis'),
                      onTap: () async {
                        Navigator.of(context).pop();
                        await onAbrirContatos();
                      },
                    ),
                    ListTile(
                      leading: const Icon(
                        Icons.info_outline,
                        color: Color(0xFF334155),
                      ),
                      title: const Text('Sobre o EcoMapeia'),
                      onTap: () => _exibirDialogoSobre(context),
                    ),
                  ],
                ),
              ),
              if (logado)
                SafeArea(
                  top: false,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(
                          Icons.logout,
                          color: Color(0xFFDC2626),
                        ),
                        title: const Text(
                          'Sair da conta',
                          style: TextStyle(
                            color: Color(0xFFDC2626),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        onTap: () => _confirmarLogout(context),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _CabecalhoDrawer extends StatelessWidget {
  const _CabecalhoDrawer({
    required this.logado,
    required this.usuario,
    required this.onEntrarTap,
  });

  final bool logado;
  final UsuarioModel? usuario;
  final VoidCallback onEntrarTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF1B5E20),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
          child: logado && usuario != null
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: Colors.white,
                      foregroundColor: const Color(0xFF1B5E20),
                      child: Text(
                        usuario!.iniciais,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      usuario!.nome,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      usuario!.email,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                      ),
                    ),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.55),
                          width: 2,
                        ),
                      ),
                      child: ClipOval(
                        child: Image.asset(
                          'assets/icon/ecomapeia_logo.png',
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => const Icon(
                            Icons.person_outline,
                            color: Colors.white,
                            size: 28,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Modo Visitante',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'Você pode explorar o mapa livremente',
                      style: TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: const Color(0xFF1B5E20),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        onPressed: onEntrarTap,
                        icon: const Icon(Icons.login, size: 18),
                        label: const Text(
                          'Entrar ou Criar Conta',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
