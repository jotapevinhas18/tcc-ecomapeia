import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/ocorrencia_model.dart';

/// Exceção amigável para falhas de comunicação com a API REST do EcoMapeia.
class OcorrenciaApiException implements Exception {
  const OcorrenciaApiException(this.mensagem, {this.statusCode});

  final String mensagem;
  final int? statusCode;

  @override
  String toString() => mensagem;
}

/// Serviço responsável pela comunicação HTTP com a API REST na AWS EC2.
class OcorrenciaService {
  OcorrenciaService({http.Client? client})
    : _client = client ?? http.Client(),
      _ownsClient = client == null;

  static const String descricaoPadrao =
      'Foco de descarte irregular reportado via aplicativo';

  final http.Client _client;
  final bool _ownsClient;

  /// Busca todas as ocorrências registradas via `GET /ocorrencias`.
  Future<List<OcorrenciaModel>> listarOcorrencias() async {
    try {
      final http.Response response = await _client
          .get(
            ApiConfig.ocorrenciasUri,
            headers: const <String, String>{'Accept': 'application/json'},
          )
          .timeout(ApiConfig.timeout);

      final String bodyUtf8 = utf8.decode(response.bodyBytes);

      if (response.statusCode != 200) {
        throw OcorrenciaApiException(
          _extrairMensagemErro(
            bodyUtf8,
            fallback:
                'Não foi possível carregar as ocorrências (HTTP ${response.statusCode}).',
          ),
          statusCode: response.statusCode,
        );
      }

      final dynamic decoded = jsonDecode(bodyUtf8);
      if (decoded is! List<dynamic>) {
        throw const OcorrenciaApiException(
          'Formato inesperado recebido do servidor ao listar ocorrências.',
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
        'Tempo limite esgotado ao carregar os pontos do mapa. Tente novamente.',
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

  /// Envia uma nova ocorrência via `POST /ocorrencias` (`multipart/form-data`).
  Future<CriacaoOcorrenciaResponse> criarOcorrencia({
    required double latitude,
    required double longitude,
    required String categoriaResiduo,
    required String descricao,
    required String fotoPath,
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

  /// Libera recursos do cliente HTTP quando criado internamente pelo serviço.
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
        final dynamic mensagem = decoded['mensagem'] ?? decoded['detail'];
        if (mensagem is String && mensagem.trim().isNotEmpty) {
          return mensagem.trim();
        }
      }
    } on FormatException {
      // Ignora corpo não-JSON e utiliza a mensagem padrão amigável.
    }
    return fallback;
  }
}
