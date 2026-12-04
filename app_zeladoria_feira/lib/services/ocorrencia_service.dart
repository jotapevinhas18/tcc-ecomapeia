import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/ocorrencia_model.dart';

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
      erroPadrao: 'Não foi possível carregar as ocorrências',
    );
  }

  Future<List<OcorrenciaModel>> listarMinhasOcorrencias(String token) async {
    return _buscarListaOcorrencias(
      uri: ApiConfig.minhasOcorrenciasUri,
      token: token,
      erroPadrao: 'Não foi possível carregar suas denúncias',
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
      if (token != null && token.trim().isNotEmpty) {
        headers['Authorization'] = 'Bearer ${token.trim()}';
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
            fallback: '$erroPadrao (HTTP ${response.statusCode}).',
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
    final String descricaoTratada = descricao.trim().isEmpty
        ? descricaoPadrao
        : descricao.trim();

    try {
      final http.MultipartRequest request = http.MultipartRequest(
        'POST',
        ApiConfig.ocorrenciasUri,
      );

      request.headers['Accept'] = 'application/json';
      request.headers['Authorization'] = 'Bearer ${token.trim()}';
      request.fields['latitude'] = latitude.toString();
      request.fields['longitude'] = longitude.toString();
      request.fields['categoria_residuo'] = categoriaResiduo;
      request.fields['descricao'] = descricaoTratada;

      request.files.add(
        await http.MultipartFile.fromPath(
          'foto',
          fotoPath,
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
            fallback:
                'Não foi possível registrar a denúncia (HTTP ${response.statusCode}).',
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
    try {
      final http.Response response = await _client
          .post(
            ApiConfig.validacaoOcorrenciaUri(idOcorrencia),
            headers: <String, String>{
              'Accept': 'application/json',
              'Content-Type': 'application/json; charset=utf-8',
              'Authorization': 'Bearer ${token.trim()}',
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
          ),
          statusCode: 409,
        );
      }

      if (response.statusCode != 200 && response.statusCode != 201) {
        throw OcorrenciaApiException(
          _extrairMensagemErro(
            bodyUtf8,
            fallback:
                'Não foi possível registrar a validação (HTTP ${response.statusCode}).',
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
    final String lower = path.toLowerCase();
    if (lower.endsWith('.png')) {
      return http.MediaType('image', 'png');
    }
    if (lower.endsWith('.webp')) {
      return http.MediaType('image', 'webp');
    }
    if (lower.endsWith('.heic') || lower.endsWith('.heif')) {
      return http.MediaType('image', 'heic');
    }
    return http.MediaType('image', 'jpeg');
  }

  static String _extrairMensagemErro(
    String bodyUtf8, {
    required String fallback,
  }) {
    if (bodyUtf8.trim().isEmpty) return fallback;
    try {
      final dynamic decoded = jsonDecode(bodyUtf8);
      if (decoded is Map<String, dynamic>) {
        final dynamic mensagem =
            decoded['mensagem'] ?? decoded['detail'] ?? decoded['erro'];
        if (mensagem is String && mensagem.trim().isNotEmpty) {
          return mensagem.trim();
        }
      }
    } on FormatException {
      return fallback;
    }
    return fallback;
  }
}
