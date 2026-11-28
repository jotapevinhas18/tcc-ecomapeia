/// Configurações centrais de conexão com a API REST do EcoMapeia.
class ApiConfig {
  ApiConfig._();

  /// URL base da API REST hospedada na AWS EC2.
  static const String baseUrl = 'http://18.191.141.97:8000';

  /// Timeout padrão de 20 segundos para requisições de rede.
  static const Duration timeout = Duration(seconds: 20);

  /// Endpoint para listagem e cadastro de ocorrências.
  static Uri get ocorrenciasUri => Uri.parse('$baseUrl/ocorrencias');
}
