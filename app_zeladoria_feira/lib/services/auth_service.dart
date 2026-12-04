import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../config/api_config.dart';
import '../models/usuario_model.dart';

class AuthApiException implements Exception {
  const AuthApiException(this.mensagem, {this.statusCode});

  final String mensagem;
  final int? statusCode;

  bool get isNaoAutorizado => statusCode == 401;

  @override
  String toString() => mensagem;
}

class AuthService extends ChangeNotifier {
  AuthService({http.Client? client})
    : _client = client ?? http.Client(),
      _ownsClient = client == null;

  static const String _keyToken = 'access_token';
  static const String _keyIdUsuario = 'id_usuario';
  static const String _keyNome = 'nome';
  static const String _keyEmail = 'email';

  final http.Client _client;
  final bool _ownsClient;

  UsuarioModel? _usuario;
  String? _token;
  bool _sessaoCarregada = false;

  UsuarioModel? get usuario => _usuario;
  String? get token => _token;
  bool get sessaoCarregada => _sessaoCarregada;
  bool get isLoggedIn =>
      _token != null && _token!.trim().isNotEmpty && _usuario != null;

  Future<void> carregarSessao({bool validarNoServidor = true}) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? tokenSalvo = prefs.getString(_keyToken);
    final int? idSalvo = prefs.getInt(_keyIdUsuario);
    final String? nomeSalvo = prefs.getString(_keyNome);
    final String? emailSalvo = prefs.getString(_keyEmail);

    if (tokenSalvo != null &&
        tokenSalvo.trim().isNotEmpty &&
        emailSalvo != null &&
        emailSalvo.trim().isNotEmpty) {
      _token = tokenSalvo.trim();
      _usuario = UsuarioModel(
        idUsuario: idSalvo ?? 0,
        nome: (nomeSalvo ?? '').trim(),
        email: emailSalvo.trim(),
      );
    } else {
      _token = null;
      _usuario = null;
    }

    _sessaoCarregada = true;
    notifyListeners();

    if (validarNoServidor && isLoggedIn) {
      await atualizarPerfil(ignorarErroRede: true);
    }
  }

  Future<void> login({required String email, required String senha}) async {
    await _autenticar(
      uri: ApiConfig.authLoginUri,
      payload: <String, dynamic>{
        'email': email.trim(),
        'senha': senha,
      },
      erroPadrao: 'E-mail ou senha inválidos.',
    );
  }

  Future<void> cadastrar({
    required String nome,
    required String email,
    required String senha,
  }) async {
    await _autenticar(
      uri: ApiConfig.authCadastroUri,
      payload: <String, dynamic>{
        'nome': nome.trim(),
        'email': email.trim(),
        'senha': senha,
      },
      erroPadrao: 'Não foi possível criar sua conta.',
    );
  }

  Future<void> _autenticar({
    required Uri uri,
    required Map<String, dynamic> payload,
    required String erroPadrao,
  }) async {
    try {
      final http.Response response = await _client
          .post(
            uri,
            headers: const <String, String>{
              'Accept': 'application/json',
              'Content-Type': 'application/json; charset=utf-8',
            },
            body: jsonEncode(payload),
          )
          .timeout(ApiConfig.timeout);

      final String bodyUtf8 = utf8.decode(response.bodyBytes);

      if (response.statusCode != 200 && response.statusCode != 201) {
        throw AuthApiException(
          _extrairMensagemErro(bodyUtf8, fallback: erroPadrao),
          statusCode: response.statusCode,
        );
      }

      final dynamic decoded = jsonDecode(bodyUtf8);
      if (decoded is! Map<String, dynamic>) {
        throw const AuthApiException(
          'Resposta inesperada recebida do servidor de autenticação.',
        );
      }

      final String tokenRecebido =
          (decoded['access_token']?.toString() ?? '').trim();
      final dynamic usuarioRaw = decoded['usuario'];

      if (tokenRecebido.isEmpty || usuarioRaw is! Map<String, dynamic>) {
        throw const AuthApiException(
          'Dados de sessão incompletos retornados pelo servidor.',
        );
      }

      final UsuarioModel novoUsuario = UsuarioModel.fromJson(usuarioRaw);
      await _salvarSessaoLocal(token: tokenRecebido, usuario: novoUsuario);
      _token = tokenRecebido;
      _usuario = novoUsuario;
      _sessaoCarregada = true;
      notifyListeners();
    } on AuthApiException {
      rethrow;
    } on TimeoutException {
      throw const AuthApiException(
        'Tempo limite esgotado ao conectar ao servidor. Tente novamente.',
      );
    } on SocketException {
      throw const AuthApiException(
        'Sem conexão com a internet ou servidor indisponível no momento.',
      );
    } on http.ClientException {
      throw const AuthApiException(
        'Falha na comunicação com o servidor. Verifique sua conexão.',
      );
    } on FormatException {
      throw const AuthApiException(
        'Não foi possível interpretar a resposta do servidor.',
      );
    }
  }

  Future<void> atualizarPerfil({bool ignorarErroRede = false}) async {
    final String? tokenAtual = _token;
    if (tokenAtual == null || tokenAtual.trim().isEmpty) return;

    try {
      final http.Response response = await _client
          .get(
            ApiConfig.authMeUri,
            headers: <String, String>{
              'Accept': 'application/json',
              'Authorization': 'Bearer ${tokenAtual.trim()}',
            },
          )
          .timeout(ApiConfig.timeout);

      final String bodyUtf8 = utf8.decode(response.bodyBytes);

      if (response.statusCode == 401) {
        await logout();
        if (!ignorarErroRede) {
          throw const AuthApiException(
            'Sua sessão expirou. Faça login novamente.',
            statusCode: 401,
          );
        }
        return;
      }

      if (response.statusCode != 200) {
        if (ignorarErroRede) return;
        throw AuthApiException(
          _extrairMensagemErro(
            bodyUtf8,
            fallback: 'Não foi possível atualizar os dados do perfil.',
          ),
          statusCode: response.statusCode,
        );
      }

      final dynamic decoded = jsonDecode(bodyUtf8);
      if (decoded is Map<String, dynamic>) {
        final UsuarioModel perfilAtualizado = UsuarioModel.fromJson(decoded);
        await _salvarSessaoLocal(
          token: tokenAtual.trim(),
          usuario: perfilAtualizado,
        );
        _usuario = perfilAtualizado;
        notifyListeners();
      }
    } on AuthApiException {
      rethrow;
    } catch (_) {
      if (!ignorarErroRede) {
        throw const AuthApiException(
          'Não foi possível sincronizar os dados do seu perfil.',
        );
      }
    }
  }

  Future<void> logout() async {
    _token = null;
    _usuario = null;
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyToken);
    await prefs.remove(_keyIdUsuario);
    await prefs.remove(_keyNome);
    await prefs.remove(_keyEmail);
    notifyListeners();
  }

  Future<void> _salvarSessaoLocal({
    required String token,
    required UsuarioModel usuario,
  }) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyToken, token);
    await prefs.setInt(_keyIdUsuario, usuario.idUsuario);
    await prefs.setString(_keyNome, usuario.nome);
    await prefs.setString(_keyEmail, usuario.email);
  }

  @override
  void dispose() {
    if (_ownsClient) {
      _client.close();
    }
    super.dispose();
  }

  static String _extrairMensagemErro(
    String bodyUtf8, {
    required String fallback,
  }) {
    if (bodyUtf8.trim().isEmpty) return fallback;
    try {
      final dynamic decoded = jsonDecode(bodyUtf8);
      if (decoded is Map<String, dynamic>) {
        final dynamic raw =
            decoded['mensagem'] ?? decoded['detail'] ?? decoded['erro'];
        if (raw is String && raw.trim().isNotEmpty) {
          return raw.trim();
        }
        if (raw is List && raw.isNotEmpty) {
          final dynamic primeiro = raw.first;
          if (primeiro is Map<String, dynamic> && primeiro['msg'] is String) {
            return (primeiro['msg'] as String).trim();
          }
        }
      }
    } on FormatException {
      return fallback;
    }
    return fallback;
  }
}
