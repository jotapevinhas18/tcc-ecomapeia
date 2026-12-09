import 'package:shared_preferences/shared_preferences.dart';

class PreferenciasUsuario {
  const PreferenciasUsuario({
    required this.notificacoesAtivas,
    required this.usoLocalizacaoAtivo,
  });

  final bool notificacoesAtivas;
  final bool usoLocalizacaoAtivo;

  PreferenciasUsuario copyWith({
    bool? notificacoesAtivas,
    bool? usoLocalizacaoAtivo,
  }) {
    return PreferenciasUsuario(
      notificacoesAtivas: notificacoesAtivas ?? this.notificacoesAtivas,
      usoLocalizacaoAtivo: usoLocalizacaoAtivo ?? this.usoLocalizacaoAtivo,
    );
  }
}

class ConfiguracoesService {
  const ConfiguracoesService();

  static const String chaveNotificacoes = 'pref_notificacoes_v1';
  static const String chaveUsoLocalizacao = 'pref_uso_localizacao_v1';

  Future<PreferenciasUsuario> carregar() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      return PreferenciasUsuario(
        notificacoesAtivas: prefs.getBool(chaveNotificacoes) ?? true,
        usoLocalizacaoAtivo: prefs.getBool(chaveUsoLocalizacao) ?? true,
      );
    } catch (_) {
      return const PreferenciasUsuario(
        notificacoesAtivas: true,
        usoLocalizacaoAtivo: true,
      );
    }
  }

  Future<void> salvarNotificacoes(bool ativo) async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setBool(chaveNotificacoes, ativo);
    } catch (_) {
      // Falha silenciosa para não travar a interface.
    }
  }

  Future<void> salvarUsoLocalizacao(bool ativo) async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setBool(chaveUsoLocalizacao, ativo);
    } catch (_) {
      // Falha silenciosa para não travar a interface.
    }
  }
}

