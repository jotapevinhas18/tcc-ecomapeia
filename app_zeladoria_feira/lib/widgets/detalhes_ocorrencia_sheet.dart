import 'package:material_ui/material_ui.dart';

import '../constants/categorias_residuos.dart';
import '../models/ocorrencia_model.dart';

/// BottomSheet exibido ao tocar em um marcador de ocorrência no mapa.
class DetalhesOcorrenciaSheet extends StatelessWidget {
  const DetalhesOcorrenciaSheet({super.key, required this.ocorrencia});

  final OcorrenciaModel ocorrencia;

  @override
  Widget build(BuildContext context) {
    final CategoriaResiduo categoria = CategoriasResiduos.obterPorCodigo(
      ocorrencia.categoriaResiduo,
    );
    final ThemeData theme = Theme.of(context);

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: const Color(0xFFCBD5E1),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: categoria.cor,
                    shape: BoxShape.circle,
                    boxShadow: const <BoxShadow>[
                      BoxShadow(
                        color: Color(0x26000000),
                        blurRadius: 6,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Icon(categoria.icone, color: Colors.white, size: 24),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        categoria.titulo,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF0F172A),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        categoria.subtitulo,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: const Color(0xFF475569),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                _StatusBadge(status: ocorrencia.statusColeta),
              ],
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 16,
              runSpacing: 8,
              children: <Widget>[
                _InfoMetaItem(
                  icone: Icons.schedule,
                  texto: ocorrencia.dataHoraRegistro.isNotEmpty
                      ? ocorrencia.dataHoraRegistro
                      : 'Data não informada',
                ),
                _InfoMetaItem(
                  icone: Icons.location_on_outlined,
                  texto:
                      '${ocorrencia.latitude.toStringAsFixed(5)}, ${ocorrencia.longitude.toStringAsFixed(5)}',
                ),
                if (ocorrencia.idOcorrencia > 0)
                  _InfoMetaItem(
                    icone: Icons.tag,
                    texto: 'Registro #${ocorrencia.idOcorrencia}',
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Descrição da ocorrência',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: const Color(0xFF475569),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    ocorrencia.descricao,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: const Color(0xFF1E293B),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Evidências fotográficas',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: const Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 10),
            if (ocorrencia.fotos.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  vertical: 20,
                  horizontal: 16,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Icon(
                      Icons.photo_library_outlined,
                      color: Color(0xFF94A3B8),
                    ),
                    SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        'Nenhuma foto disponível para este registro.',
                        style: TextStyle(color: Color(0xFF64748B)),
                      ),
                    ),
                  ],
                ),
              )
            else
              SizedBox(
                height: 152,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: ocorrencia.fotos.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 12),
                  itemBuilder: (BuildContext context, int index) {
                    final String urlFoto = ocorrencia.fotos[index];
                    return _MiniaturaFotoS3(
                      url: urlFoto,
                      onTap: () => _abrirFotoTelaCheia(context, urlFoto),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _abrirFotoTelaCheia(BuildContext context, String url) {
    showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return Dialog.fullscreen(
          backgroundColor: Colors.black,
          child: Stack(
            children: <Widget>[
              Center(
                child: InteractiveViewer(
                  minScale: 0.8,
                  maxScale: 5.0,
                  child: Image.network(
                    url,
                    fit: BoxFit.contain,
                    loadingBuilder:
                        (
                          BuildContext context,
                          Widget child,
                          ImageChunkEvent? loadingProgress,
                        ) {
                          if (loadingProgress == null) return child;
                          return const Center(
                            child: CircularProgressIndicator(
                              color: Colors.white,
                            ),
                          );
                        },
                    errorBuilder:
                        (
                          BuildContext context,
                          Object error,
                          StackTrace? stackTrace,
                        ) {
                          return const Column(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Icon(
                                Icons.broken_image_outlined,
                                color: Colors.white70,
                                size: 56,
                              ),
                              SizedBox(height: 12),
                              Text(
                                'Não foi possível carregar a imagem.',
                                style: TextStyle(color: Colors.white70),
                              ),
                            ],
                          );
                        },
                  ),
                ),
              ),
              Positioned(
                top: 12,
                right: 12,
                child: SafeArea(
                  child: IconButton.filled(
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.black54,
                      foregroundColor: Colors.white,
                    ),
                    tooltip: 'Fechar visualização',
                    onPressed: () => Navigator.of(dialogContext).pop(),
                    icon: const Icon(Icons.close),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final String normalizado = status.trim().toUpperCase();
    final (Color fundo, Color borda, Color texto) = switch (normalizado) {
      'COLETADO' || 'CONCLUIDO' || 'CONCLUÍDO' || 'RESOLVIDO' => (
        const Color(0xFFDCFCE7),
        const Color(0xFF86EFAC),
        const Color(0xFF15803D),
      ),
      'EM_ANDAMENTO' || 'EM ANDAMENTO' || 'EM_COLETA' => (
        const Color(0xFFDBEAFE),
        const Color(0xFF93C5FD),
        const Color(0xFF1D4ED8),
      ),
      _ => (
        const Color(0xFFFEF3C7),
        const Color(0xFFFCD34D),
        const Color(0xFFB45309),
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: fundo,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borda),
      ),
      child: Text(
        normalizado.isEmpty ? 'PENDENTE' : normalizado,
        style: TextStyle(
          color: texto,
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}

class _InfoMetaItem extends StatelessWidget {
  const _InfoMetaItem({required this.icone, required this.texto});

  final IconData icone;
  final String texto;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(icone, size: 16, color: const Color(0xFF64748B)),
        const SizedBox(width: 5),
        Flexible(
          child: Text(
            texto,
            style: const TextStyle(
              fontSize: 13,
              color: Color(0xFF475569),
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}

class _MiniaturaFotoS3 extends StatelessWidget {
  const _MiniaturaFotoS3({required this.url, required this.onTap});

  final String url;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: 190,
          height: 152,
          color: const Color(0xFFF1F5F9),
          child: Stack(
            fit: StackFit.expand,
            children: <Widget>[
              Image.network(
                url,
                fit: BoxFit.cover,
                loadingBuilder:
                    (
                      BuildContext context,
                      Widget child,
                      ImageChunkEvent? loadingProgress,
                    ) {
                      if (loadingProgress == null) return child;
                      final int? total = loadingProgress.expectedTotalBytes;
                      final double? progress = total != null
                          ? loadingProgress.cumulativeBytesLoaded / total
                          : null;
                      return Center(
                        child: CircularProgressIndicator(
                          value: progress,
                          strokeWidth: 2.5,
                        ),
                      );
                    },
                errorBuilder:
                    (
                      BuildContext context,
                      Object error,
                      StackTrace? stackTrace,
                    ) {
                      return const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          Icon(
                            Icons.broken_image_outlined,
                            color: Color(0xFF94A3B8),
                            size: 32,
                          ),
                          SizedBox(height: 6),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 8),
                            child: Text(
                              'Falha ao carregar foto',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 12,
                                color: Color(0xFF64748B),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
              ),
              Positioned(
                right: 8,
                bottom: 8,
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: const BoxDecoration(
                    color: Colors.black54,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.zoom_in,
                    color: Colors.white,
                    size: 16,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
