/// Modelo de dados representando um foco de descarte irregular retornado pela API.
class OcorrenciaModel {
  const OcorrenciaModel({
    required this.idOcorrencia,
    required this.latitude,
    required this.longitude,
    required this.categoriaResiduo,
    required this.descricao,
    required this.dataHoraRegistro,
    required this.statusColeta,
    required this.fotos,
  });

  final int idOcorrencia;
  final double latitude;
  final double longitude;
  final String categoriaResiduo;
  final String descricao;
  final String dataHoraRegistro;
  final String statusColeta;
  final List<String> fotos;

  /// Constrói uma instância de [OcorrenciaModel] tratando campos nulos com segurança.
  factory OcorrenciaModel.fromJson(Map<String, dynamic> json) {
    final String statusBruto = _parseString(json['status_coleta']);
    final String descricaoBruta = _parseString(json['descricao']);

    return OcorrenciaModel(
      idOcorrencia: _parseInt(json['id_ocorrencia']),
      latitude: _parseDouble(json['latitude']),
      longitude: _parseDouble(json['longitude']),
      categoriaResiduo: _parseString(json['categoria_residuo']),
      descricao: descricaoBruta.isEmpty
          ? 'Sem descrição informada.'
          : descricaoBruta,
      dataHoraRegistro: _parseString(json['data_hora_registro']),
      statusColeta: statusBruto.isEmpty ? 'PENDENTE' : statusBruto,
      fotos: _parseFotos(json['fotos']),
    );
  }

  /// Serializa a ocorrência para JSON.
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id_ocorrencia': idOcorrencia,
      'latitude': latitude,
      'longitude': longitude,
      'categoria_residuo': categoriaResiduo,
      'descricao': descricao,
      'data_hora_registro': dataHoraRegistro,
      'status_coleta': statusColeta,
      'fotos': fotos,
    };
  }

  static int _parseInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value.trim()) ?? 0;
    return 0;
  }

  static double _parseDouble(dynamic value) {
    if (value is double) return value;
    if (value is num) return value.toDouble();
    if (value is String) {
      return double.tryParse(value.trim().replaceAll(',', '.')) ?? 0.0;
    }
    return 0.0;
  }

  static String _parseString(dynamic value) {
    if (value == null) return '';
    return value.toString().trim();
  }

  static List<String> _parseFotos(dynamic value) {
    if (value is! List) return const <String>[];
    return List<String>.unmodifiable(
      value
          .where((dynamic item) => item != null)
          .map((dynamic item) => item.toString().trim())
          .where((String url) => url.isNotEmpty),
    );
  }
}

/// Resposta retornada pelo endpoint `POST /ocorrencias`.
class CriacaoOcorrenciaResponse {
  const CriacaoOcorrenciaResponse({
    required this.mensagem,
    required this.idOcorrencia,
    required this.urlFoto,
  });

  final String mensagem;
  final int idOcorrencia;
  final String urlFoto;

  factory CriacaoOcorrenciaResponse.fromJson(Map<String, dynamic> json) {
    final String msg = (json['mensagem']?.toString() ?? '').trim();
    return CriacaoOcorrenciaResponse(
      mensagem: msg.isEmpty ? 'Denúncia registrada com sucesso!' : msg,
      idOcorrencia: OcorrenciaModel._parseInt(json['id_ocorrencia']),
      urlFoto: (json['url_foto']?.toString() ?? '').trim(),
    );
  }
}
