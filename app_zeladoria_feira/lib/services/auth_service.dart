import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../config/api_config.dart';
import '../models/usuario_model.dart';
import '../utils/seguranca_validators.dart';

class AuthApiException implements Exception {
  const AuthApiException(this.mensagem, {this.statusCode});

  final String mensagem;
  final int? statusCode;

  bool get isNaoAutorizado => statusCode == 401;

  @override
  String toString() => mensagem;
}

class AuthService extends ChangeNotifier {
  AuthService({http.Client? client, FlutterSecureStorage? secureStorage})
    : _client = client ?? http.Client(),
      _ownsClient = client == null,
      _secureStorage = secureStorage ?? const FlutterSecureStorage();

  static const String _keyToken = 'access_token';
  static const String _keyIdUsuario = 'id_usuario';
  static const String _keyNome = 'nome';
  static const String _keyEmail = 'email';

  final http.Client _client;
  final bool _ownsClient;
  final FlutterSecureStorage _secureStorage;

  UsuarioModel? _usuario;
  String? _token;
  bool _sessaoCarregada = false;

  UsuarioModel? get usuario => _usuario;
  String? get token => _token;
  bool get sessaoCarregada => _sessaoCarregada;
  bool get isLoggedIn =>
      _token != null && _token!.trim().isNotEmpty && _usuario != null;

  Future<void> carregarSessao({bool validarNoServidor = true}) async {
    await _limparResiduosTextoPuroLegado();

    try {
      final String? tokenSalvo = await _secureStorage.read(key: _keyToken);
      final String? idSalvoStr = await _secureStorage.read(key: _keyIdUsuario);
      final String? nomeSalvo = await _secureStorage.read(key: _keyNome);
      final String? emailSalvo = await _secureStorage.read(key: _keyEmail);

      final String emailNormalizado = SegurancaValidators.normalizarEmail(
        emailSalvo ?? '',
      );

      if (tokenSalvo != null &&
          tokenSalvo.trim().isNotEmpty &&
          SegurancaValidators.validarEmail(emailNormalizado) == null) {
        _token = tokenSalvo.trim();
        _usuario = UsuarioModel(
          idUsuario: int.tryParse((idSalvoStr ?? '').trim()) ?? 0,
          nome: SegurancaValidators.sanitizarLinhaUnica(nomeSalvo ?? ''),
          email: emailNormalizado,
        );
      } else {
        _token = null;
        _usuario = null;
      }
    } on PlatformException {
      _token = null;
      _usuario = null;
      try {
        await _secureStorage.deleteAll();
      } catch (_) {}
    }

    _sessaoCarregada = true;
    notifyListeners();

    if (validarNoServidor && isLoggedIn) {
      await atualizarPerfil(ignorarErroRede: true);
    }
  }

  Future<void> login({required String email, required String senha}) async {
    final String emailNormalizado = SegurancaValidators.normalizarEmail(email);
    final String? erroEmail = SegurancaValidators.validarEmail(
      emailNormalizado,
    );
    if (erroEmail != null) {
      throw AuthApiException(erroEmail, statusCode: 400);
    }

    final String? erroSenha = SegurancaValidators.validarSenhaLogin(senha);
    if (erroSenha != null) {
      throw AuthApiException(erroSenha, statusCode: 400);
    }

    await _autenticar(
      uri: ApiConfig.authLoginUri,
      payload: <String, dynamic>{
        'email': emailNormalizado,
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
    final String? erroNome = SegurancaValidators.validarNome(nome);
    if (erroNome != null) {
      throw AuthApiException(erroNome, statusCode: 400);
    }

    final String emailNormalizado = SegurancaValidators.normalizarEmail(email);
    final String? erroEmail = SegurancaValidators.validarEmail(
      emailNormalizado,
    );
    if (erroEmail != null) {
      throw AuthApiException(erroEmail, statusCode: 400);
    }

    final String? erroSenha = SegurancaValidators.validarSenhaCadastro(senha);
    if (erroSenha != null) {
      throw AuthApiException(erroSenha, statusCode: 400);
    }

    await _autenticar(
      uri: ApiConfig.authCadastroUri,
      payload: <String, dynamic>{
        'nome': SegurancaValidators.sanitizarLinhaUnica(nome),
        'email': emailNormalizado,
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
          _extrairMensagemErro(
            bodyUtf8,
            fallback: erroPadrao,
            statusCode: response.statusCode,
          ),
          statusCode: response.statusCode,
        );
      }

      final dynamic decoded = jsonDecode(bodyUtf8);
      if (decoded is! Map<String, dynamic>) {
        throw const AuthApiException(
          'Resposta inesperada recebida do servidor de autenticação.',
        );
      }

      final String tokenRecebido = SegurancaValidators.sanitizarLinhaUnica(
        decoded['access_token']?.toString() ?? '',
      );
      final dynamic usuarioRaw = decoded['usuario'];

      if (tokenRecebido.isEmpty || usuarioRaw is! Map<String, dynamic>) {
        throw const AuthApiException(
          'Dados de sessão incompletos retornados pelo servidor.',
        );
      }

      final UsuarioModel novoUsuario = UsuarioModel.fromJson(usuarioRaw);
      await _salvarSessaoSegura(token: tokenRecebido, usuario: novoUsuario);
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
            statusCode: response.statusCode,
          ),
          statusCode: response.statusCode,
        );
      }

      final dynamic decoded = jsonDecode(bodyUtf8);
      if (decoded is Map<String, dynamic>) {
        final UsuarioModel perfilAtualizado = UsuarioModel.fromJson(decoded);
        await _salvarSessaoSegura(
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
    try {
      await _secureStorage.delete(key: _keyToken);
      await _secureStorage.delete(key: _keyIdUsuario);
      await _secureStorage.delete(key: _keyNome);
      await _secureStorage.delete(key: _keyEmail);
    } catch (_) {}
    await _limparResiduosTextoPuroLegado();
    notifyListeners();
  }

  Future<void> _salvarSessaoSegura({
    required String token,
    required UsuarioModel usuario,
  }) async {
    await _secureStorage.write(key: _keyToken, value: token);
    await _secureStorage.write(
      key: _keyIdUsuario,
      value: usuario.idUsuario.toString(),
    );
    await _secureStorage.write(key: _keyNome, value: usuario.nome);
    await _secureStorage.write(key: _keyEmail, value: usuario.email);
    await _limparResiduosTextoPuroLegado();
  }

  Future<void> _limparResiduosTextoPuroLegado() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.remove(_keyToken);
      await prefs.remove(_keyIdUsuario);
      await prefs.remove(_keyNome);
      await prefs.remove(_keyEmail);
    } catch (_) {}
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
    int? statusCode,
  }) {
    if (statusCode != null && statusCode >= 500) {
      return SegurancaValidators.sanitizarMensagemServidor(
        null,
        fallback: fallback,
        statusCode: statusCode,
      );
    }
    if (bodyUtf8.trim().isEmpty) return fallback;
    try {
      final dynamic decoded = jsonDecode(bodyUtf8);
      if (decoded is Map<String, dynamic>) {
        final dynamic raw =
            decoded['mensagem'] ?? decoded['detail'] ?? decoded['erro'];
        if (raw is String && raw.trim().isNotEmpty) {
          return SegurancaValidators.sanitizarMensagemServidor(
            raw,
            fallback: fallback,
            statusCode: statusCode,
          );
        }
        if (raw is List && raw.isNotEmpty) {
          final dynamic primeiro = raw.first;
          if (primeiro is Map<String, dynamic> && primeiro['msg'] is String) {
            return SegurancaValidators.sanitizarMensagemServidor(
              primeiro['msg'] as String,
              fallback: fallback,
              statusCode: statusCode,
            );
          }
        }
      }
    } on FormatException {
      return fallback;
    }
    return fallback;
  }
}
