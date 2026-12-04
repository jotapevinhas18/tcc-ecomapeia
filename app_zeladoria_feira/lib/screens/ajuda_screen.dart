import 'package:material_ui/material_ui.dart';

import '../constants/categorias_residuos.dart';

class AjudaScreen extends StatelessWidget {
  const AjudaScreen({super.key});

  static const Color _corPrimaria = Color(0xFF1B5E20);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: _corPrimaria,
        foregroundColor: Colors.white,
        title: const Text(
          'Ajuda e Categorias',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
        children: <Widget>[
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: <Color>[Color(0xFF1B5E20), Color(0xFF2E7D32)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Icon(
                      Icons.health_and_safety_outlined,
                      color: Colors.white,
                      size: 24,
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Zeladoria Urbana e Saúde Única',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 10),
                Text(
                  'Classificar corretamente cada foco de resíduo agiliza o envio da equipe e do equipamento adequados, reduz a proliferação de vetores urbanos e protege o meio ambiente, a população e a segurança ocupacional de garis e catadores.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 13.5,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              'Categorias Oficiais (ABNT NBR 10.004 / Lei nº 12.305/2010)',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0F172A),
              ),
            ),
          ),
          const SizedBox(height: 10),
          ...CategoriasResiduos.todas.map((CategoriaResiduo categoria) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _CardCategoriaEducativa(categoria: categoria),
            );
          }),
          const SizedBox(height: 10),
          const _CardBoasPraticas(),
        ],
      ),
    );
  }
}

class _CardCategoriaEducativa extends StatelessWidget {
  const _CardCategoriaEducativa({required this.categoria});

  final CategoriaResiduo categoria;

  @override
  Widget build(BuildContext context) {
    final ThemeData temaSemDivisor = Theme.of(
      context,
    ).copyWith(dividerColor: Colors.transparent);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: categoria.cor.withValues(alpha: 0.35),
          width: 1.2,
        ),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x08000000),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Theme(
        data: temaSemDivisor,
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          leading: Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: categoria.cor,
              shape: BoxShape.circle,
            ),
            child: Icon(categoria.icone, color: Colors.white, size: 22),
          ),
          title: Text(
            categoria.titulo,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14.5,
              color: Color(0xFF0F172A),
            ),
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Wrap(
              spacing: 8,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: <Widget>[
                Text(
                  categoria.subtitulo,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: Color(0xFF475569),
                  ),
                ),
                if (categoria.altoRisco)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEF2F2),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFFCA5A5)),
                    ),
                    child: const Text(
                      'Alto Risco',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFB91C1C),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          children: <Widget>[
            const Divider(height: 16),
            _BlocoDetalheCategoria(
              icone: Icons.inventory_2_outlined,
              titulo: 'O que inclui',
              descricao: categoria.exemplos,
              corDestaque: categoria.cor,
            ),
            const SizedBox(height: 10),
            _BlocoDetalheCategoria(
              icone: Icons.compare_arrows_outlined,
              titulo: 'Como diferenciar',
              descricao: categoria.diferenca,
              corDestaque: const Color(0xFF475569),
            ),
            const SizedBox(height: 10),
            _BlocoDetalheCategoria(
              icone: Icons.public_outlined,
              titulo: 'Riscos ambientais e à saúde pública',
              descricao: categoria.riscosAmbientaisESaude,
              corDestaque: const Color(0xFFB45309),
            ),
            const SizedBox(height: 10),
            _BlocoDetalheCategoria(
              icone: Icons.engineering_outlined,
              titulo: 'Impacto na saúde ocupacional',
              descricao: categoria.riscosOcupacionais,
              corDestaque: const Color(0xFFB91C1C),
            ),
            const SizedBox(height: 10),
            _BlocoDetalheCategoria(
              icone: Icons.check_circle_outline,
              titulo: 'Orientação',
              descricao: categoria.orientacaoDescarte,
              corDestaque: const Color(0xFF15803D),
            ),
          ],
        ),
      ),
    );
  }
}

class _BlocoDetalheCategoria extends StatelessWidget {
  const _BlocoDetalheCategoria({
    required this.icone,
    required this.titulo,
    required this.descricao,
    required this.corDestaque,
  });

  final IconData icone;
  final String titulo;
  final String descricao;
  final Color corDestaque;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(icone, size: 18, color: corDestaque),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                titulo,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E293B),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                descricao,
                style: const TextStyle(
                  fontSize: 13,
                  color: Color(0xFF475569),
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CardBoasPraticas extends StatelessWidget {
  const _CardBoasPraticas();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF0FDF4),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFBBF7D0)),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(
                Icons.tips_and_updates_outlined,
                color: Color(0xFF15803D),
                size: 22,
              ),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Boas práticas ao denunciar',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF14532D),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 12),
          _ItemBoaPratica(
            texto:
                'Enquadre bem o foco de resíduo na foto, mantendo distância segura e evitando fotografar rostos ou placas de terceiros.',
          ),
          SizedBox(height: 8),
          _ItemBoaPratica(
            texto:
                'Registre a denúncia no local exato do descarte, pois o GPS é automático e bloqueado contra edição manual.',
          ),
          SizedBox(height: 8),
          _ItemBoaPratica(
            texto:
                'Escolha a categoria correspondente ao resíduo predominante ou de maior potencial de risco sanitário.',
          ),
        ],
      ),
    );
  }
}

class _ItemBoaPratica extends StatelessWidget {
  const _ItemBoaPratica({required this.texto});

  final String texto;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const Padding(
          padding: EdgeInsets.only(top: 3),
          child: Icon(
            Icons.check_circle,
            size: 16,
            color: Color(0xFF15803D),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            texto,
            style: const TextStyle(
              fontSize: 13,
              color: Color(0xFF166534),
              height: 1.35,
            ),
          ),
        ),
      ],
    );
  }
}
