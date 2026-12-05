import '../utils/seguranca_validators.dart';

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
    this.meuVoto,
  });

  final int idOcorrencia;
  final double latitude;
  final double longitude;
  final String categoriaResiduo;
  final String descricao;
  final String dataHoraRegistro;
  final String statusColeta;
  final List<String> fotos;
  final String? meuVoto;

  factory OcorrenciaModel.fromJson(Map<String, dynamic> json) {
    final String statusBruto = _parseString(json['status_coleta']);
    final String descricaoBruta = SegurancaValidators.sanitizarDescricaoOcorrencia(
      json['descricao']?.toString() ?? '',
    );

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
      meuVoto: _parseMeuVoto(json['meu_voto']),
    );
  }

  OcorrenciaModel copyWith({
    int? idOcorrencia,
    double? latitude,
    double? longitude,
    String? categoriaResiduo,
    String? descricao,
    String? dataHoraRegistro,
    String? statusColeta,
    List<String>? fotos,
    String? meuVoto,
    bool limparMeuVoto = false,
  }) {
    return OcorrenciaModel(
      idOcorrencia: idOcorrencia ?? this.idOcorrencia,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      categoriaResiduo: categoriaResiduo ?? this.categoriaResiduo,
      descricao: descricao ?? this.descricao,
      dataHoraRegistro: dataHoraRegistro ?? this.dataHoraRegistro,
      statusColeta: statusColeta ?? this.statusColeta,
      fotos: fotos ?? this.fotos,
      meuVoto: limparMeuVoto ? null : (meuVoto ?? this.meuVoto),
    );
  }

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
      'meu_voto': meuVoto,
    };
  }

  static int _parseInt(dynamic value) {
    if (value is int) return value;
    if (value is num && value.isFinite) return value.toInt();
    if (value is String) return int.tryParse(value.trim()) ?? 0;
    return 0;
  }

  static double _parseDouble(dynamic value) {
    if (value is double) return value.isFinite ? value : 0.0;
    if (value is num) return value.isFinite ? value.toDouble() : 0.0;
    if (value is String) {
      final double? parsed = double.tryParse(
        value.trim().replaceAll(',', '.'),
      );
      if (parsed != null && parsed.isFinite) return parsed;
    }
    return 0.0;
  }

  static String _parseString(dynamic value) {
    if (value == null) return '';
    return SegurancaValidators.sanitizarLinhaUnica(value.toString());
  }

  static String? _parseMeuVoto(dynamic value) {
    if (value == null) return null;
    final String normalizado = value.toString().trim().toUpperCase();
    if (normalizado == 'PRESENTE' || normalizado == 'COLETADO') {
      return normalizado;
    }
    return null;
  }

  static List<String> _parseFotos(dynamic value) {
    if (value is! List) return const <String>[];
    return List<String>.unmodifiable(
      value
          .where((dynamic item) => item != null)
          .map((dynamic item) => item.toString().trim())
          .where(SegurancaValidators.urlImagemRemotaSegura),
    );
  }
}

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
    final String msg = SegurancaValidators.sanitizarLinhaUnica(
      json['mensagem']?.toString() ?? '',
    );
    final String rawUrl = (json['url_foto']?.toString() ?? '').trim();
    return CriacaoOcorrenciaResponse(
      mensagem: msg.isEmpty ? 'Denúncia registrada com sucesso!' : msg,
      idOcorrencia: OcorrenciaModel._parseInt(json['id_ocorrencia']),
      urlFoto: SegurancaValidators.urlImagemRemotaSegura(rawUrl) ? rawUrl : '',
    );
  }
}

class ValidacaoOcorrenciaResponse {
  const ValidacaoOcorrenciaResponse({
    required this.mensagem,
    required this.meuVoto,
  });

  final String mensagem;
  final String meuVoto;

  factory ValidacaoOcorrenciaResponse.fromJson(
    Map<String, dynamic> json, {
    required bool lixoPresenteFallback,
  }) {
    final String msg = SegurancaValidators.sanitizarLinhaUnica(
      json['mensagem']?.toString() ?? '',
    );
    final String? votoApi = OcorrenciaModel._parseMeuVoto(json['meu_voto']);
    return ValidacaoOcorrenciaResponse(
      mensagem: msg.isEmpty ? 'Validação registrada com sucesso!' : msg,
      meuVoto: votoApi ?? (lixoPresenteFallback ? 'PRESENTE' : 'COLETADO'),
    );
  }
}
