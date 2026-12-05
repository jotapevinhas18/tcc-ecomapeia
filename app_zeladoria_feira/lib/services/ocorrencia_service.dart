import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/ocorrencia_model.dart';
import '../utils/seguranca_validators.dart';

class OcorrenciaApiException implements Exception {
  const OcorrenciaApiException(this.mensagem, {this.statusCode});

  final String mensagem;
  final int? statusCode;

  bool get isNaoAutorizado => statusCode == 401;
  bool get isConflito => statusCode == 409;

  @override
  String toString() => mensagem;
}

class OcorrenciaService {
  OcorrenciaService({http.Client? client})
    : _client = client ?? http.Client(),
      _ownsClient = client == null;

  static const String descricaoPadrao =
      'Foco de descarte irregular reportado via aplicativo';

  final http.Client _client;
  final bool _ownsClient;

  Future<List<OcorrenciaModel>> listarOcorrencias({String? token}) async {
    return _buscarListaOcorrencias(
      uri: ApiConfig.ocorrenciasUri,
      token: token,
      erroPadrao: 'Não foi possível carregar as ocorrências.',
    );
  }

  Future<List<OcorrenciaModel>> listarMinhasOcorrencias(String token) async {
    final String tokenLimpo = SegurancaValidators.sanitizarLinhaUnica(token);
    if (tokenLimpo.isEmpty) {
      throw const OcorrenciaApiException(
        'Autenticação necessária para consultar suas denúncias.',
        statusCode: 401,
      );
    }
    return _buscarListaOcorrencias(
      uri: ApiConfig.minhasOcorrenciasUri,
      token: tokenLimpo,
      erroPadrao: 'Não foi possível carregar suas denúncias.',
    );
  }

  Future<List<OcorrenciaModel>> _buscarListaOcorrencias({
    required Uri uri,
    required String erroPadrao,
    String? token,
  }) async {
    try {
      final Map<String, String> headers = <String, String>{
        'Accept': 'application/json',
      };
      final String tokenLimpo = SegurancaValidators.sanitizarLinhaUnica(
        token ?? '',
      );
      if (tokenLimpo.isNotEmpty) {
        headers['Authorization'] = 'Bearer $tokenLimpo';
      }

      final http.Response response = await _client
          .get(uri, headers: headers)
          .timeout(ApiConfig.timeout);

      final String bodyUtf8 = utf8.decode(response.bodyBytes);

      if (response.statusCode == 401) {
        throw const OcorrenciaApiException(
          'Sua sessão expirou. Entre novamente na sua conta.',
          statusCode: 401,
        );
      }

      if (response.statusCode != 200) {
        throw OcorrenciaApiException(
          _extrairMensagemErro(
            bodyUtf8,
            fallback: erroPadrao,
            statusCode: response.statusCode,
          ),
          statusCode: response.statusCode,
        );
      }

      final dynamic decoded = jsonDecode(bodyUtf8);
      if (decoded is! List<dynamic>) {
        throw const OcorrenciaApiException(
          'Formato inesperado recebido do servidor.',
        );
      }

      return decoded
          .whereType<Map<String, dynamic>>()
          .map(OcorrenciaModel.fromJson)
          .toList();
    } on OcorrenciaApiException {
      rethrow;
    } on TimeoutException {
      throw const OcorrenciaApiException(
        'Tempo limite esgotado ao comunicar com o servidor. Tente novamente.',
      );
    } on SocketException {
      throw const OcorrenciaApiException(
        'Não foi possível conectar ao servidor. Verifique sua conexão com a internet.',
      );
    } on http.ClientException {
      throw const OcorrenciaApiException(
        'Falha na comunicação com o servidor. Verifique sua conexão.',
      );
    } on FormatException {
      throw const OcorrenciaApiException(
        'Não foi possível interpretar os dados retornados pelo servidor.',
      );
    }
  }

  Future<CriacaoOcorrenciaResponse> criarOcorrencia({
    required double latitude,
    required double longitude,
    required String categoriaResiduo,
    required String descricao,
    required String fotoPath,
    required String token,
  }) async {
    final String tokenLimpo = SegurancaValidators.sanitizarLinhaUnica(token);
    if (tokenLimpo.isEmpty) {
      throw const OcorrenciaApiException(
        'Autenticação necessária para registrar uma denúncia.',
        statusCode: 401,
      );
    }

    final String? erroCoordenadas = SegurancaValidators.validarCoordenadas(
      latitude: latitude,
      longitude: longitude,
    );
    if (erroCoordenadas != null) {
      throw OcorrenciaApiException(erroCoordenadas, statusCode: 400);
    }

    final String categoriaNormalizada = categoriaResiduo.trim().toUpperCase();
    final String? erroCategoria = SegurancaValidators.validarCategoriaResiduo(
      categoriaNormalizada,
    );
    if (erroCategoria != null) {
      throw OcorrenciaApiException(erroCategoria, statusCode: 400);
    }

    final String? erroDescricao =
        SegurancaValidators.validarDescricaoOcorrencia(descricao);
    if (erroDescricao != null) {
      throw OcorrenciaApiException(erroDescricao, statusCode: 400);
    }

    final String? erroImagem = SegurancaValidators.validarArquivoImagem(
      fotoPath,
    );
    if (erroImagem != null) {
      throw OcorrenciaApiException(erroImagem, statusCode: 400);
    }

    final String descricaoSanitizada =
        SegurancaValidators.sanitizarDescricaoOcorrencia(descricao);
    final String descricaoTratada = descricaoSanitizada.isEmpty
        ? descricaoPadrao
        : descricaoSanitizada;

    try {
      final http.MultipartRequest request = http.MultipartRequest(
        'POST',
        ApiConfig.ocorrenciasUri,
      );

      request.headers['Accept'] = 'application/json';
      request.headers['Authorization'] = 'Bearer $tokenLimpo';
      request.fields['latitude'] = latitude.toString();
      request.fields['longitude'] = longitude.toString();
      request.fields['categoria_residuo'] = categoriaNormalizada;
      request.fields['descricao'] = descricaoTratada;

      request.files.add(
        await http.MultipartFile.fromPath(
          'foto',
          fotoPath.trim(),
          contentType: _inferirMediaType(fotoPath),
        ),
      );

      final http.StreamedResponse streamedResponse = await _client
          .send(request)
          .timeout(ApiConfig.timeout);

      final http.Response response = await http.Response.fromStream(
        streamedResponse,
      ).timeout(ApiConfig.timeout);

      final String bodyUtf8 = utf8.decode(response.bodyBytes);

      if (response.statusCode == 401) {
        throw const OcorrenciaApiException(
          'Sua sessão expirou. Faça login novamente para enviar a denúncia.',
          statusCode: 401,
        );
      }

      if (response.statusCode != 200 && response.statusCode != 201) {
        throw OcorrenciaApiException(
          _extrairMensagemErro(
            bodyUtf8,
            fallback: 'Não foi possível registrar a denúncia.',
            statusCode: response.statusCode,
          ),
          statusCode: response.statusCode,
        );
      }

      if (bodyUtf8.trim().isEmpty) {
        return const CriacaoOcorrenciaResponse(
          mensagem: 'Denúncia registrada com sucesso!',
          idOcorrencia: 0,
          urlFoto: '',
        );
      }

      final dynamic decoded = jsonDecode(bodyUtf8);
      if (decoded is Map<String, dynamic>) {
        return CriacaoOcorrenciaResponse.fromJson(decoded);
      }

      return const CriacaoOcorrenciaResponse(
        mensagem: 'Denúncia registrada com sucesso!',
        idOcorrencia: 0,
        urlFoto: '',
      );
    } on OcorrenciaApiException {
      rethrow;
    } on TimeoutException {
      throw const OcorrenciaApiException(
        'O envio demorou mais que o esperado. Verifique sua internet e tente novamente.',
      );
    } on SocketException {
      throw const OcorrenciaApiException(
        'Sem conexão com a internet ou servidor indisponível no momento.',
      );
    } on http.ClientException {
      throw const OcorrenciaApiException(
        'Falha ao enviar os dados da denúncia para o servidor.',
      );
    } on FileSystemException {
      throw const OcorrenciaApiException(
        'Não foi possível ler o arquivo da foto capturada.',
      );
    } on FormatException {
      throw const OcorrenciaApiException(
        'Resposta inesperada do servidor ao registrar a denúncia.',
      );
    }
  }

  Future<ValidacaoOcorrenciaResponse> enviarValidacao({
    required int idOcorrencia,
    required bool lixoPresente,
    required String token,
  }) async {
    final String tokenLimpo = SegurancaValidators.sanitizarLinhaUnica(token);
    if (tokenLimpo.isEmpty) {
      throw const OcorrenciaApiException(
        'Autenticação necessária para validar ocorrências.',
        statusCode: 401,
      );
    }
    if (idOcorrencia <= 0) {
      throw const OcorrenciaApiException(
        'Identificador de ocorrência inválido.',
        statusCode: 400,
      );
    }

    try {
      final http.Response response = await _client
          .post(
            ApiConfig.validacaoOcorrenciaUri(idOcorrencia),
            headers: <String, String>{
              'Accept': 'application/json',
              'Content-Type': 'application/json; charset=utf-8',
              'Authorization': 'Bearer $tokenLimpo',
            },
            body: jsonEncode(<String, dynamic>{
              'lixo_presente': lixoPresente,
            }),
          )
          .timeout(ApiConfig.timeout);

      final String bodyUtf8 = utf8.decode(response.bodyBytes);

      if (response.statusCode == 401) {
        throw const OcorrenciaApiException(
          'Sua sessão expirou. Entre novamente para validar ocorrências.',
          statusCode: 401,
        );
      }

      if (response.statusCode == 409) {
        throw OcorrenciaApiException(
          _extrairMensagemErro(
            bodyUtf8,
            fallback: 'Você já registrou sua validação para esta ocorrência.',
            statusCode: 409,
          ),
          statusCode: 409,
        );
      }

      if (response.statusCode != 200 && response.statusCode != 201) {
        throw OcorrenciaApiException(
          _extrairMensagemErro(
            bodyUtf8,
            fallback: 'Não foi possível registrar a validação.',
            statusCode: response.statusCode,
          ),
          statusCode: response.statusCode,
        );
      }

      if (bodyUtf8.trim().isEmpty) {
        return ValidacaoOcorrenciaResponse(
          mensagem: 'Validação registrada com sucesso!',
          meuVoto: lixoPresente ? 'PRESENTE' : 'COLETADO',
        );
      }

      final dynamic decoded = jsonDecode(bodyUtf8);
      if (decoded is Map<String, dynamic>) {
        return ValidacaoOcorrenciaResponse.fromJson(
          decoded,
          lixoPresenteFallback: lixoPresente,
        );
      }

      return ValidacaoOcorrenciaResponse(
        mensagem: 'Validação registrada com sucesso!',
        meuVoto: lixoPresente ? 'PRESENTE' : 'COLETADO',
      );
    } on OcorrenciaApiException {
      rethrow;
    } on TimeoutException {
      throw const OcorrenciaApiException(
        'Tempo limite esgotado ao enviar sua validação. Tente novamente.',
      );
    } on SocketException {
      throw const OcorrenciaApiException(
        'Sem conexão com a internet ou servidor indisponível no momento.',
      );
    } on http.ClientException {
      throw const OcorrenciaApiException(
        'Falha na comunicação ao enviar a validação.',
      );
    } on FormatException {
      throw const OcorrenciaApiException(
        'Resposta inesperada do servidor ao registrar validação.',
      );
    }
  }

  void dispose() {
    if (_ownsClient) {
      _client.close();
    }
  }

  static http.MediaType _inferirMediaType(String path) {
    final String lower = path.trim().toLowerCase();
    if (lower.endsWith('.png')) {
      return http.MediaType('image', 'png');
    }
    if (lower.endsWith('.webp')) {
      return http.MediaType('image', 'webp');
    }
    return http.MediaType('image', 'jpeg');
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
