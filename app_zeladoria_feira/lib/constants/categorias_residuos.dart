import 'package:material_ui/material_ui.dart';

/// Metadados semióticos de uma categoria de resíduo (ABNT NBR 10.004 / Lei 12.305/2010).
class CategoriaResiduo {
  const CategoriaResiduo({
    required this.codigo,
    required this.titulo,
    required this.subtitulo,
    required this.cor,
    required this.icone,
  });

  /// Código exato enviado e recebido pela API REST.
  final String codigo;

  /// Título legível exibido ao cidadão.
  final String titulo;

  /// Classificação técnica segundo a ABNT NBR 10.004 / Lei 12.305/2010.
  final String subtitulo;

  /// Cor semiótica associada à categoria.
  final Color cor;

  /// Ícone representativo exibido nos marcadores e seletores.
  final IconData icone;
}

/// Catálogo oficial das 5 categorias de resíduos suportadas pelo EcoMapeia.
class CategoriasResiduos {
  CategoriasResiduos._();

  static const CategoriaResiduo biologico = CategoriaResiduo(
    codigo: 'BIOLOGICO',
    titulo: 'Risco Biológico / Hospitalar',
    subtitulo: 'Classe I - Perigosos',
    cor: Color(0xFFDC2626),
    icone: Icons.biotech,
  );

  static const CategoriaResiduo entulho = CategoriaResiduo(
    codigo: 'ENTULHO',
    titulo: 'Entulho / Volumosos',
    subtitulo: 'Classe II B - Inertes',
    cor: Color(0xFFEA580C),
    icone: Icons.weekend,
  );

  static const CategoriaResiduo sucata = CategoriaResiduo(
    codigo: 'SUCATA',
    titulo: 'Sucata Metálica / Veículo',
    subtitulo: 'Foco de vetores / Metais',
    cor: Color(0xFF475569),
    icone: Icons.directions_car,
  );

  static const CategoriaResiduo eletronico = CategoriaResiduo(
    codigo: 'ELETRONICO',
    titulo: 'Lixo Eletrônico / Químico',
    subtitulo: 'Logística Reversa',
    cor: Color(0xFF7E22CE),
    icone: Icons.memory,
  );

  static const CategoriaResiduo organico = CategoriaResiduo(
    codigo: 'ORGANICO',
    titulo: 'Orgânico / Domiciliar',
    subtitulo: 'Classe II A - Não Inertes',
    cor: Color(0xFF15803D),
    icone: Icons.delete_sweep,
  );

  /// Lista ordenada das 5 categorias disponíveis para seleção manual.
  static const List<CategoriaResiduo> todas = <CategoriaResiduo>[
    biologico,
    entulho,
    sucata,
    eletronico,
    organico,
  ];

  static final Map<String, CategoriaResiduo> _mapaPorCodigo =
      <String, CategoriaResiduo>{
        for (final CategoriaResiduo categoria in todas)
          categoria.codigo: categoria,
      };

  /// Obtém os metadados da categoria a partir do código retornado pela API.
  static CategoriaResiduo obterPorCodigo(String codigo) {
    final String normalizado = codigo.trim().toUpperCase();
    return _mapaPorCodigo[normalizado] ??
        CategoriaResiduo(
          codigo: normalizado.isEmpty ? 'OUTRO' : normalizado,
          titulo: normalizado.isEmpty
              ? 'Resíduo Não Especificado'
              : normalizado,
          subtitulo: 'Classificação não identificada',
          cor: const Color(0xFF64748B),
          icone: Icons.warning_amber_rounded,
        );
  }
}
