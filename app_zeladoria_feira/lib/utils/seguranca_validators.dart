import 'dart:io';

class SegurancaValidators {
  SegurancaValidators._();

  static const int limiteMinimoNome = 3;
  static const int limiteMaximoNome = 120;
  static const int limiteMaximoEmail = 180;
  static const int limiteMinimoSenhaLogin = 6;
  static const int limiteMinimoSenhaCadastro = 8;
  static const int limiteMaximoSenha = 128;
  static const int limiteMaximoDescricao = 255;
  static const int tamanhoMaximoImagemBytes = 5 * 1024 * 1024;

  static const Set<String> categoriasPermitidas = <String>{
    'BIOLOGICO',
    'ENTULHO',
    'SUCATA',
    'ELETRONICO',
    'ORGANICO',
  };

  static const Set<String> extensoesImagemPermitidas = <String>{
    '.jpg',
    '.jpeg',
    '.png',
    '.webp',
  };

  static final RegExp _regexControle = RegExp(r'[\x00-\x1F\x7F]');
  static final RegExp _regexControlePreservandoQuebra = RegExp(
    r'[\x00-\x08\x0B\x0C\x0E-\x1F\x7F]',
  );
  static final RegExp _regexEmailEstrito = RegExp(
    r'^[a-z0-9](?:[a-z0-9._%+-]{0,62}[a-z0-9])?@(?:[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?\.)+[a-z]{2,24}$',
  );
  static final RegExp _regexMaiuscula = RegExp(r'[A-ZÀ-Ý]');
  static final RegExp _regexMinuscula = RegExp(r'[a-zà-ý]');
  static final RegExp _regexCaractereEspecial = RegExp(r'[^a-zA-Z0-9À-ÿ\s]');
  static final RegExp _regexTelefonePermitido = RegExp(r'^\+?[0-9]{3,15}$');

  static String sanitizarLinhaUnica(String valor) {
    return valor.replaceAll(_regexControle, '').trim();
  }

  static String sanitizarDescricaoOcorrencia(String valor) {
    return valor
        .replaceAll(_regexControlePreservandoQuebra, '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  static String normalizarEmail(String valor) {
    return valor.trim().toLowerCase();
  }

  static String? validarNome(String? valor) {
    if (valor == null) {
      return 'Informe seu nome completo.';
    }
    if (_regexControle.hasMatch(valor)) {
      return 'O nome contém caracteres inválidos.';
    }
    final String limpo = valor.trim();
    if (limpo.isEmpty) {
      return 'Informe seu nome completo.';
    }
    if (limpo.length < limiteMinimoNome) {
      return 'Informe seu nome completo (mínimo 3 caracteres).';
    }
    if (limpo.length > limiteMaximoNome) {
      return 'O nome deve ter no máximo 120 caracteres.';
    }
    return null;
  }

  static String? validarEmail(String? valor) {
    final String email = normalizarEmail(valor ?? '');
    if (email.isEmpty) {
      return 'Informe seu e-mail.';
    }
    if (email.length > limiteMaximoEmail) {
      return 'O e-mail deve ter no máximo 180 caracteres.';
    }
    if (_regexControle.hasMatch(email) || email.contains('..')) {
      return 'Informe um e-mail válido.';
    }
    if (!_regexEmailEstrito.hasMatch(email)) {
      return 'Informe um e-mail válido.';
    }
    return null;
  }

  static String? validarSenhaLogin(String? valor) {
    if (valor == null || valor.isEmpty) {
      return 'Informe sua senha.';
    }
    if (valor.trim().isEmpty) {
      return 'A senha não pode conter apenas espaços.';
    }
    if (valor.length < limiteMinimoSenhaLogin) {
      return 'A senha deve ter no mínimo 6 caracteres.';
    }
    if (valor.length > limiteMaximoSenha) {
      return 'A senha deve ter no máximo 128 caracteres.';
    }
    return null;
  }

  static bool possuiTamanhoMinimoCadastro(String senha) =>
      senha.length >= limiteMinimoSenhaCadastro &&
      senha.length <= limiteMaximoSenha &&
      senha.trim().isNotEmpty;

  static bool possuiLetraMaiuscula(String senha) =>
      _regexMaiuscula.hasMatch(senha);

  static bool possuiLetraMinuscula(String senha) =>
      _regexMinuscula.hasMatch(senha);

  static bool possuiCaractereEspecial(String senha) =>
      _regexCaractereEspecial.hasMatch(senha);

  static String? validarSenhaCadastro(String? valor) {
    final String senha = valor ?? '';
    if (senha.isEmpty || senha.trim().isEmpty) {
      return 'A senha não pode estar vazia ou conter apenas espaços.';
    }
    if (senha.length < limiteMinimoSenhaCadastro) {
      return 'A senha deve ter no mínimo 8 caracteres.';
    }
    if (senha.length > limiteMaximoSenha) {
      return 'A senha deve ter no máximo 128 caracteres.';
    }
    if (!possuiLetraMaiuscula(senha)) {
      return 'Inclua pelo menos uma letra maiúscula.';
    }
    if (!possuiLetraMinuscula(senha)) {
      return 'Inclua pelo menos uma letra minúscula.';
    }
    if (!possuiCaractereEspecial(senha)) {
      return 'Inclua pelo menos um caractere especial (ex: @, #, !, _).';
    }
    return null;
  }

  static String? validarPosicaoGps({
    required double latitude,
    required double longitude,
    required bool isMocked,
  }) {
    if (isMocked) {
      return 'Localização simulada detectada. Desative aplicativos de GPS falso para registrar uma denúncia.';
    }
    return validarCoordenadas(latitude: latitude, longitude: longitude);
  }

  static String? validarCoordenadas({
    required double latitude,
    required double longitude,
  }) {
    if (!latitude.isFinite || !longitude.isFinite) {
      return 'Coordenadas geográficas inválidas.';
    }
    if (latitude < -90.0 || latitude > 90.0) {
      return 'Latitude fora do intervalo geográfico permitido.';
    }
    if (longitude < -180.0 || longitude > 180.0) {
      return 'Longitude fora do intervalo geográfico permitido.';
    }
    if (latitude.abs() < 0.000001 && longitude.abs() < 0.000001) {
      return 'Coordenada nula (0, 0) não permitida. Aguarde a estabilização do GPS.';
    }
    return null;
  }

  static bool coordenadasValidas(double latitude, double longitude) {
    return validarCoordenadas(latitude: latitude, longitude: longitude) == null;
  }

  static String? validarCategoriaResiduo(String? codigo) {
    final String normalizado = (codigo ?? '').trim().toUpperCase();
    if (!categoriasPermitidas.contains(normalizado)) {
      return 'Categoria de resíduo inválida. Selecione uma das 5 opções oficiais.';
    }
    return null;
  }

  static String? validarDescricaoOcorrencia(String? descricao) {
    if (descricao == null || descricao.trim().isEmpty) {
      return null;
    }
    final String sanitizada = sanitizarDescricaoOcorrencia(descricao);
    if (sanitizada.length > limiteMaximoDescricao) {
      return 'A observação deve ter no máximo 255 caracteres.';
    }
    return null;
  }

  static String? validarExtensaoImagem(String fotoPath) {
    final String caminho = fotoPath.trim();
    if (caminho.isEmpty || _regexControle.hasMatch(caminho)) {
      return 'Caminho da imagem inválido.';
    }
    final int ultimoPonto = caminho.lastIndexOf('.');
    if (ultimoPonto < 0) {
      return 'Formato de imagem não permitido. Use JPG, PNG ou WEBP.';
    }
    final String extensao = caminho.substring(ultimoPonto).toLowerCase();
    if (!extensoesImagemPermitidas.contains(extensao)) {
      return 'Formato de imagem não permitido. Use JPG, PNG ou WEBP.';
    }
    return null;
  }

  static String? validarArquivoImagem(String fotoPath) {
    final String? erroExtensao = validarExtensaoImagem(fotoPath);
    if (erroExtensao != null) {
      return erroExtensao;
    }

    final File arquivo = File(fotoPath.trim());
    if (!arquivo.existsSync()) {
      return 'O arquivo da foto não foi encontrado no dispositivo.';
    }

    final int tamanho = arquivo.lengthSync();
    if (tamanho <= 0) {
      return 'O arquivo da foto capturada está vazio ou corrompido.';
    }
    if (tamanho > tamanhoMaximoImagemBytes) {
      return 'A imagem excede o limite máximo permitido de 5 MB.';
    }
    return null;
  }

  static bool urlImagemRemotaSegura(String? rawUrl) {
    if (rawUrl == null) return false;
    final String limpa = rawUrl.trim();
    if (limpa.isEmpty || limpa.length > 2048 || _regexControle.hasMatch(limpa)) {
      return false;
    }
    if (limpa.contains(' ')) return false;
    final Uri? uri = Uri.tryParse(limpa);
    if (uri == null || !uri.hasScheme || uri.host.isEmpty) {
      return false;
    }
    final String scheme = uri.scheme.toLowerCase();
    return scheme == 'https' || scheme == 'http';
  }

  static bool uriContatoPermitida(Uri uri) {
    final String scheme = uri.scheme.toLowerCase();
    if (scheme == 'tel') {
      return _regexTelefonePermitido.hasMatch(uri.path.trim());
    }
    if (scheme == 'mailto') {
      return validarEmail(uri.path) == null;
    }
    return false;
  }

  static String sanitizarMensagemServidor(
    String? mensagemBruta, {
    required String fallback,
    int? statusCode,
  }) {
    if (statusCode != null && statusCode >= 500) {
      return 'Serviço temporariamente indisponível no servidor. Tente novamente em instantes.';
    }
    if (mensagemBruta == null) return fallback;
    final String limpa = sanitizarLinhaUnica(mensagemBruta);
    if (limpa.isEmpty || limpa.length > 220) {
      return fallback;
    }
    final String lower = limpa.toLowerCase();
    const List<String> padroesSensiveis = <String>[
      'traceback',
      'stacktrace',
      'sqlalchemy',
      'psycopg',
      'syntaxerror',
      'exception:',
      'http://',
      'https://',
      'bearer ',
      'select ',
      'insert ',
      '/usr/',
      '/home/',
    ];
    for (final String padrao in padroesSensiveis) {
      if (lower.contains(padrao)) {
        return fallback;
      }
    }
    return limpa;
  }
}
