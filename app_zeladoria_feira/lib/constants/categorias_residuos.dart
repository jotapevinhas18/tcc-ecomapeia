import 'package:material_ui/material_ui.dart';

class CategoriaResiduo {
  const CategoriaResiduo({
    required this.codigo,
    required this.nomeCurto,
    required this.titulo,
    required this.subtitulo,
    required this.cor,
    required this.icone,
    required this.exemplos,
    required this.diferenca,
    required this.riscosAmbientaisESaude,
    required this.riscosOcupacionais,
    required this.orientacaoDescarte,
    required this.altoRisco,
  });

  final String codigo;
  final String nomeCurto;
  final String titulo;
  final String subtitulo;
  final Color cor;
  final IconData icone;
  final String exemplos;
  final String diferenca;
  final String riscosAmbientaisESaude;
  final String riscosOcupacionais;
  final String orientacaoDescarte;
  final bool altoRisco;
}

class CategoriasResiduos {
  CategoriasResiduos._();

  static const CategoriaResiduo biologico = CategoriaResiduo(
    codigo: 'BIOLOGICO',
    nomeCurto: 'Perigoso',
    titulo: 'Risco Biológico / Hospitalar',
    subtitulo: 'Classe I - Perigosos',
    cor: Color(0xFFDC2626),
    icone: Icons.biotech,
    exemplos:
        'Seringas, agulhas, luvas, curativos, medicamentos vencidos e resíduos clínicos ou farmacêuticos.',
    diferenca:
        'Diferencia-se do lixo domiciliar comum por conter agentes biológicos ou princípios ativos capazes de causar infecção ou intoxicação direta.',
    riscosAmbientaisESaude:
        'Contaminação biológica e risco de transmissão de doenças infecciosas graves, como hepatite B e HIV.',
    riscosOcupacionais:
        'Altíssimo risco de acidentes com perfurocortantes para garis e catadores de materiais recicláveis.',
    orientacaoDescarte:
        'Nunca manusear sem Equipamento de Proteção Individual (EPI); denunciar imediatamente para coleta especializada.',
    altoRisco: true,
  );

  static const CategoriaResiduo entulho = CategoriaResiduo(
    codigo: 'ENTULHO',
    nomeCurto: 'Entulho',
    titulo: 'Entulho / Volumosos',
    subtitulo: 'Classe II B - Inertes',
    cor: Color(0xFFEA580C),
    icone: Icons.weekend,
    exemplos:
        'Sofás, móveis velhos, restos de obra ou demolição, telhas, madeiras e podas volumosas.',
    diferenca:
        'Resíduos minerais ou de grande porte que não se degradam rapidamente como o lixo orgânico e não são atendidos pela coleta domiciliar comum.',
    riscosAmbientaisESaude:
        'Acúmulo de água parada favorecendo criadouros do mosquito Aedes aegypti (dengue, zika e chikungunya), abrigo para escorpiões, aranhas e roedores, além de obstrução de drenagem e enchentes.',
    riscosOcupacionais:
        'Risco de ferimentos físicos, peso excessivo e ataques de animais peçonhentos durante a remoção.',
    orientacaoDescarte:
        'Não depositar em calçadas, canais ou terrenos baldios; solicitar orientação pelos canais públicos municipais ou encaminhar a pontos autorizados.',
    altoRisco: false,
  );

  static const CategoriaResiduo sucata = CategoriaResiduo(
    codigo: 'SUCATA',
    nomeCurto: 'Sucata',
    titulo: 'Sucata Metálica / Veículo Abandonado',
    subtitulo: 'Foco de vetores / Metais',
    cor: Color(0xFF475569),
    icone: Icons.directions_car,
    exemplos:
        'Carcaças de carros e motos, chapas metálicas, ferragens enferrujadas e pneus velhos.',
    diferenca:
        'Distingue-se do entulho de construção por concentrar estruturas metálicas oxidáveis, pneumáticos e peças automotivas.',
    riscosAmbientaisESaude:
        'Retenção prolongada de água da chuva (foco crítico do Aedes aegypti) e liberação de resíduos metálicos e óleos no solo.',
    riscosOcupacionais:
        'Cortes graves provocados por metal cortante ou enferrujado e risco de tétano.',
    orientacaoDescarte:
        'Evitar contato direto com chapas oxidadas; registrar a localização exata para remoção adequada ou destinação a ecopontos e cooperativas.',
    altoRisco: false,
  );

  static const CategoriaResiduo eletronico = CategoriaResiduo(
    codigo: 'ELETRONICO',
    nomeCurto: 'Eletrônico',
    titulo: 'Lixo Eletrônico / Químico',
    subtitulo: 'Logística Reversa',
    cor: Color(0xFF7E22CE),
    icone: Icons.memory,
    exemplos:
        'Pilhas, baterias, lâmpadas fluorescentes, monitores, placas eletrônicas, tintas, solventes e óleos.',
    diferenca:
        'Diferente da sucata comum, possui componentes químicos perigosos e metais pesados que exigem logística reversa e descontaminação.',
    riscosAmbientaisESaude:
        'Liberação de metais pesados cumulativos (chumbo, cádmio e mercúrio) que contaminam o solo e os lençóis freáticos, causando danos neurológicos e intoxicações.',
    riscosOcupacionais:
        'Exposição tóxica por inalação ou contato direto por catadores e coletores.',
    orientacaoDescarte:
        'Sujeito à logística reversa (Art. 33 da PNRS); deve ser encaminhado a Pontos de Entrega Voluntária (PEVs).',
    altoRisco: true,
  );

  static const CategoriaResiduo organico = CategoriaResiduo(
    codigo: 'ORGANICO',
    nomeCurto: 'Orgânico',
    titulo: 'Orgânico / Domiciliar',
    subtitulo: 'Classe II A - Não Inertes',
    cor: Color(0xFF15803D),
    icone: Icons.delete_sweep,
    exemplos:
        'Restos de alimentos, sacos de lixo comum e embalagens domésticas descartadas irregularmente em via pública.',
    diferenca:
        'Resíduo de rápida decomposição biológica, distinto dos inertes e volumosos por gerar chorume em poucas horas.',
    riscosAmbientaisESaude:
        'Rápida putrefação, produção de chorume e metano, mau cheiro, obstrução de bueiros e atração de ratos e moscas (leptospirose e doenças gastrointestinais).',
    riscosOcupacionais:
        'Contato com líquidos percolados, odores intensos, vetores transmissores de doenças e sacos rompidos.',
    orientacaoDescarte:
        'Acondicionar em sacos bem fechados respeitando os dias e horários da coleta domiciliar regular da sua rua.',
    altoRisco: false,
  );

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

  static CategoriaResiduo obterPorCodigo(String codigo) {
    final String normalizado = codigo.trim().toUpperCase();
    return _mapaPorCodigo[normalizado] ??
        CategoriaResiduo(
          codigo: normalizado.isEmpty ? 'OUTRO' : normalizado,
          nomeCurto: normalizado.isEmpty ? 'Outro' : normalizado,
          titulo: normalizado.isEmpty
              ? 'Resíduo Não Especificado'
              : normalizado,
          subtitulo: 'Classificação não identificada',
          cor: const Color(0xFF64748B),
          icone: Icons.warning_amber_rounded,
          exemplos: 'Resíduos diversos aguardando triagem.',
          diferenca: 'Categoria fora do catálogo padrão.',
          riscosAmbientaisESaude: 'Potencial poluição visual e sanitária.',
          riscosOcupacionais: 'Manusear apenas com proteção adequada.',
          orientacaoDescarte: 'Acionar os canais municipais de limpeza urbana.',
          altoRisco: false,
        );
  }
}
