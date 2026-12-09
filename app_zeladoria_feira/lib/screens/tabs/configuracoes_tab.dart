import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../models/usuario_model.dart';
import '../../services/configuracoes_service.dart';
import '../../widgets/eco_header_curvo.dart';

class ConfiguracoesTab extends StatelessWidget {
  const ConfiguracoesTab({
    super.key,
    required this.estaLogado,
    required this.usuario,
    required this.preferencias,
    required this.temNotificacoes,
    required this.onNotificacoesChanged,
    required this.onLocalizacaoChanged,
    required this.onAbrirNotificacoes,
    required this.onAbrirPerfilOuAuth,
    required this.onAbrirSobre,
    required this.onAbrirAjuda,
    required this.onConfirmarLogout,
  });

  final bool estaLogado;
  final UsuarioModel? usuario;
  final PreferenciasUsuario preferencias;
  final bool temNotificacoes;
  final ValueChanged<bool> onNotificacoesChanged;
  final ValueChanged<bool> onLocalizacaoChanged;
  final VoidCallback onAbrirNotificacoes;
  final Future<void> Function() onAbrirPerfilOuAuth;
  final Future<void> Function() onAbrirSobre;
  final Future<void> Function() onAbrirAjuda;
  final Future<void> Function() onConfirmarLogout;

  void _abrirModalPrivacidade(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (BuildContext modalContext) {
        final double alturaMaxima =
            MediaQuery.sizeOf(modalContext).height * 0.78;
        return ConstrainedBox(
          constraints: BoxConstraints(maxHeight: alturaMaxima),
          child: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(22, 18, 22, 22),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const Row(
                    children: <Widget>[
                      Icon(
                        Icons.verified_user_rounded,
                        color: EcoThemeTokens.forest,
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Privacidade e Segurança (LGPD)',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: EcoThemeTokens.ink,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    '• Minimização de dados (LGPD): solicitamos apenas nome, e-mail e senha forte — nunca CPF, telefone ou endereço residencial.\n'
                    '• Armazenamento seguro (OWASP MASVS): credenciais de sessão são criptografadas via FlutterSecureStorage.\n'
                    '• Integridade geográfica: coordenadas GPS reais e validação comunitária sem exposição pública de votantes.',
                    style: TextStyle(
                      fontSize: 13.5,
                      color: EcoThemeTokens.inkMuted,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Align(
                    alignment: Alignment.centerRight,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: EcoThemeTokens.forest,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () => Navigator.of(modalContext).pop(),
                      child: const Text('Entendi'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _compartilharApp(BuildContext context) async {
    await Clipboard.setData(
      const ClipboardData(
        text:
            'Conheça o EcoMapeia 1.0 — aplicativo colaborativo para mapear focos de descarte irregular de resíduos e cuidar da nossa cidade!',
      ),
    );
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text(
            'Mensagem de divulgação copiada! Cole para compartilhar o EcoMapeia.',
          ),
          backgroundColor: EcoThemeTokens.forest,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: EcoThemeTokens.surface,
      child: Column(
        children: <Widget>[
          EcoHeaderCurvo(
            temNotificacoes: temNotificacoes,
            onNotificacoesTap: onAbrirNotificacoes,
          ),
          Expanded(
            child: ListView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 22),
              children: <Widget>[
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Configurações',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.4,
                          color: EcoThemeTokens.ink,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Personalize sua experiência',
                        style: TextStyle(
                          fontSize: 13.5,
                          color: EcoThemeTokens.inkMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Card de Perfil / Modo Visitante
                Material(
                  color: Colors.white,
                  elevation: 1.5,
                  shadowColor: Colors.black.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(18),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: onAbrirPerfilOuAuth,
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: <Widget>[
                          Container(
                            width: 52,
                            height: 52,
                            decoration: const BoxDecoration(
                              color: EcoThemeTokens.mintTile,
                              shape: BoxShape.circle,
                            ),
                            alignment: Alignment.center,
                            child: estaLogado && usuario != null
                                ? Text(
                                    usuario!.iniciais,
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w800,
                                      color: EcoThemeTokens.forest,
                                    ),
                                  )
                                : const Icon(
                                    Icons.person_rounded,
                                    color: EcoThemeTokens.forest,
                                    size: 28,
                                  ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  estaLogado && usuario != null
                                      ? usuario!.nome
                                      : 'Modo Visitante',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                    color: EcoThemeTokens.ink,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  estaLogado && usuario != null
                                      ? usuario!.email
                                      : 'Entre ou crie sua conta gratuita',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: EcoThemeTokens.inkMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.chevron_right_rounded,
                            color: EcoThemeTokens.inkMuted,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 14),

                // Card de Preferências (Switches)
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: <BoxShadow>[
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Column(
                    children: <Widget>[
                      _ItemSwitchConfig(
                        icone: Icons.notifications_rounded,
                        titulo: 'Notificações',
                        subtitulo: 'Receba alertas de novas ocorrências',
                        valor: preferencias.notificacoesAtivas,
                        onChanged: onNotificacoesChanged,
                      ),
                      const Divider(height: 1, indent: 56, endIndent: 16),
                      _ItemSwitchConfig(
                        icone: Icons.location_on_rounded,
                        titulo: 'Uso de Localização',
                        subtitulo:
                            'Permita o uso do GPS para registrar ocorrências',
                        valor: preferencias.usoLocalizacaoAtivo,
                        onChanged: onLocalizacaoChanged,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 14),

                // Card Institucional e Suporte
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: <BoxShadow>[
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Column(
                    children: <Widget>[
                      _ItemNavegacaoConfig(
                        icone: Icons.verified_user_rounded,
                        titulo: 'Privacidade e Segurança',
                        subtitulo: 'Seus dados protegidos (LGPD)',
                        onTap: () => _abrirModalPrivacidade(context),
                      ),
                      const Divider(height: 1, indent: 56, endIndent: 16),
                      _ItemNavegacaoConfig(
                        icone: Icons.menu_book_rounded,
                        titulo: 'Sobre o EcoMapeia',
                        subtitulo: 'Versão 1.0',
                        onTap: onAbrirSobre,
                      ),
                      const Divider(height: 1, indent: 56, endIndent: 16),
                      _ItemNavegacaoConfig(
                        icone: Icons.help_rounded,
                        titulo: 'Ajuda e Suporte',
                        subtitulo: 'Tire suas dúvidas',
                        onTap: onAbrirAjuda,
                      ),
                      const Divider(height: 1, indent: 56, endIndent: 16),
                      _ItemNavegacaoConfig(
                        icone: Icons.share_rounded,
                        titulo: 'Compartilhar o App',
                        subtitulo: 'Ajude a tornar sua cidade mais limpa',
                        onTap: () => _compartilharApp(context),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 18),

                // Botão inferior: Sair da Conta (logado) ou Entrar (visitante)
                if (estaLogado)
                  ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 48),
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: EcoThemeTokens.forest,
                        backgroundColor: Colors.white,
                        side: const BorderSide(
                          color: EcoThemeTokens.forest,
                          width: 1.4,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 12,
                        ),
                      ),
                      onPressed: onConfirmarLogout,
                      icon: const Icon(Icons.logout_rounded, size: 20),
                      label: const Text(
                        'Sair da Conta',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  )
                else
                  ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 48),
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: EcoThemeTokens.forest,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 12,
                        ),
                      ),
                      onPressed: onAbrirPerfilOuAuth,
                      icon: const Icon(Icons.login_rounded, size: 20),
                      label: const Text(
                        'Entrar ou Criar Conta',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ItemSwitchConfig extends StatelessWidget {
  const _ItemSwitchConfig({
    required this.icone,
    required this.titulo,
    required this.subtitulo,
    required this.valor,
    required this.onChanged,
  });

  final IconData icone;
  final String titulo;
  final String subtitulo;
  final bool valor;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        children: <Widget>[
          Icon(icone, color: EcoThemeTokens.ink, size: 24),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  titulo,
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: EcoThemeTokens.ink,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitulo,
                  style: const TextStyle(
                    fontSize: 12,
                    color: EcoThemeTokens.inkMuted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Switch(
            value: valor,
            activeTrackColor: EcoThemeTokens.forest,
            activeThumbColor: Colors.white,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

class _ItemNavegacaoConfig extends StatelessWidget {
  const _ItemNavegacaoConfig({
    required this.icone,
    required this.titulo,
    required this.subtitulo,
    required this.onTap,
  });

  final IconData icone;
  final String titulo;
  final String subtitulo;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: <Widget>[
            Icon(icone, color: EcoThemeTokens.forest, size: 24),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    titulo,
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      color: EcoThemeTokens.ink,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitulo,
                    style: const TextStyle(
                      fontSize: 12,
                      color: EcoThemeTokens.inkMuted,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: EcoThemeTokens.inkMuted,
            ),
          ],
        ),
      ),
    );
  }
}
