class ApiConfig {
  ApiConfig._();

  static const String baseUrl = 'http://18.217.178.170:8000';
  static const Duration timeout = Duration(seconds: 20);

  static Uri get authCadastroUri => Uri.parse('$baseUrl/auth/cadastro');
  static Uri get authLoginUri => Uri.parse('$baseUrl/auth/login');
  static Uri get authMeUri => Uri.parse('$baseUrl/auth/me');
  static Uri get ocorrenciasUri => Uri.parse('$baseUrl/ocorrencias');
  static Uri get minhasOcorrenciasUri =>
      Uri.parse('$baseUrl/ocorrencias/minhas');

  static Uri validacaoOcorrenciaUri(int idOcorrencia) =>
      Uri.parse('$baseUrl/ocorrencias/$idOcorrencia/validacao');
}
