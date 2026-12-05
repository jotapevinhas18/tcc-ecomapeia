import '../utils/seguranca_validators.dart';

class UsuarioModel {
  const UsuarioModel({
    required this.idUsuario,
    required this.nome,
    required this.email,
  });

  final int idUsuario;
  final String nome;
  final String email;

  factory UsuarioModel.fromJson(Map<String, dynamic> json) {
    return UsuarioModel(
      idUsuario: _parseInt(json['id_usuario']),
      nome: SegurancaValidators.sanitizarLinhaUnica(
        json['nome']?.toString() ?? '',
      ),
      email: SegurancaValidators.normalizarEmail(
        json['email']?.toString() ?? '',
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id_usuario': idUsuario,
      'nome': nome,
      'email': email,
    };
  }

  String get iniciais {
    final List<String> partes = nome
        .trim()
        .split(RegExp(r'\s+'))
        .where((String parte) => parte.isNotEmpty)
        .toList();
    if (partes.isEmpty) {
      return email.isNotEmpty ? email.substring(0, 1).toUpperCase() : 'U';
    }
    if (partes.length == 1) {
      return partes.first.substring(0, 1).toUpperCase();
    }
    final String primeira = partes.first.substring(0, 1).toUpperCase();
    final String ultima = partes.last.substring(0, 1).toUpperCase();
    return '$primeira$ultima';
  }

  static int _parseInt(dynamic value) {
    if (value is int) return value;
    if (value is num && value.isFinite) return value.toInt();
    if (value is String) return int.tryParse(value.trim()) ?? 0;
    return 0;
  }
}
