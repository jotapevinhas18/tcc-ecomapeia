import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../utils/seguranca_validators.dart';

class ContatosScreen extends StatelessWidget {
  const ContatosScreen({super.key, this.launchUrlOverride});

  final Future<bool> Function(Uri uri)? launchUrlOverride;

  static const Color _corPrimaria = Color(0xFF1B5E20);
  static const String _emailSuporte = 'contato@ecomapeia.com.br';

  Future<bool> _abrirUriPermitida(Uri uri) async {
    if (!SegurancaValidators.uriContatoPermitida(uri)) {
      return false;
    }
    if (launchUrlOverride != null) {
      return launchUrlOverride!(uri);
    }
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Future<void> _copiarTexto(
    BuildContext context, {
    required String valor,
    required String rotulo,
  }) async {
    await Clipboard.setData(ClipboardData(text: valor));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('$rotulo copiado para a área de transferência.'),
          backgroundColor: _corPrimaria,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  Future<void> _discarTelefone(BuildContext context, String numero) async {
    final Uri uri = Uri(scheme: 'tel', path: numero);
    try {
      final bool abriu = await _abrirUriPermitida(uri);
      if (!abriu && context.mounted) {
        await _copiarTexto(context, valor: numero, rotulo: 'Telefone $numero');
      }
    } catch (_) {
      if (context.mounted) {
        await _copiarTexto(context, valor: numero, rotulo: 'Telefone $numero');
      }
    }
  }

  Future<void> _abrirEmailSuporte(BuildContext context) async {
    final Uri uri = Uri(
      scheme: 'mailto',
      path: _emailSuporte,
      queryParameters: const <String, String>{
        'subject': 'Suporte EcoMapeia 1.0 - Ambientes Urbanos',
      },
    );
    try {
      final bool abriu = await _abrirUriPermitida(uri);
      if (!abriu && context.mounted) {
        await _copiarTexto(
          context,
          valor: _emailSuporte,
          rotulo: 'E-mail de suporte',
        );
      }
    } catch (_) {
      if (context.mounted) {
        await _copiarTexto(
          context,
          valor: _emailSuporte,
          rotulo: 'E-mail de suporte',
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: _corPrimaria,
        foregroundColor: Colors.white,
        title: const Text(
          'Contatos Úteis',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
        children: <Widget>[
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              'Canais Públicos de Zeladoria Urbana',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0F172A),
              ),
            ),
          ),
          const SizedBox(height: 12),
          _CardCanalPublico(
            icone: Icons.support_agent_outlined,
            corIcone: const Color(0xFF1B5E20),
            titulo: 'Central de Atendimento 156',
            subtitulo: 'Atendimento Municipal ao Cidadão — Telefone 156',
            descricao:
                'Canal oficial municipal para abertura de protocolos de limpeza urbana, remoção de entulho, manutenção de espaços públicos e serviços de zeladoria em ambientes urbanos.',
            acoes: <Widget>[
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: _corPrimaria,
                  foregroundColor: Colors.white,
                ),
                onPressed: () => _discarTelefone(context, '156'),
                icon: const Icon(Icons.call, size: 18),
                label: const Text('Ligar 156'),
              ),
              OutlinedButton.icon(
                onPressed: () => _copiarTexto(
                  context,
                  valor: '156',
                  rotulo: 'Número 156',
                ),
                icon: const Icon(Icons.copy, size: 17),
                label: const Text('Copiar 156'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _CardCanalPublico(
            icone: Icons.cleaning_services_outlined,
            corIcone: const Color(0xFFEA580C),
            titulo: 'SESP — Secretaria Municipal de Serviços Públicos',
            subtitulo: 'Gestão de Limpeza Pública e Coleta Domiciliar',
            descricao:
                'Órgão responsável pelo cronograma de coleta regular, mutirões de limpeza, manutenção de vias públicas e atendimento a pontos críticos de descarte irregular.',
            acoes: <Widget>[
              OutlinedButton.icon(
                onPressed: () => _discarTelefone(context, '156'),
                icon: const Icon(Icons.phone_forwarded_outlined, size: 17),
                label: const Text('Solicitar via 156'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _CardCanalPublico(
            icone: Icons.coronavirus_outlined,
            corIcone: const Color(0xFFDC2626),
            titulo: 'Vigilância Sanitária e Controle de Zoonoses (SMS)',
            subtitulo: 'Secretaria Municipal de Saúde',
            descricao:
                'Acionamento prioritário em ocorrências críticas com risco biológico, descartes hospitalares em via pública e focos de vetores como Aedes aegypti, escorpiões e roedores.',
            acoes: <Widget>[
              OutlinedButton.icon(
                onPressed: () => _discarTelefone(context, '156'),
                icon: const Icon(Icons.medical_services_outlined, size: 17),
                label: const Text('Comunicar via 156'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const _CardCanalPublico(
            icone: Icons.recycling_outlined,
            corIcone: Color(0xFF7E22CE),
            titulo: 'Pontos de Entrega Voluntária (Logística Reversa)',
            subtitulo: 'Art. 33 da Política Nacional de Resíduos Sólidos',
            descricao:
                'Pilhas, baterias, lâmpadas fluorescentes, pneus e eletroeletrônicos não devem ir para a coleta comum. Entregue esses materiais em supermercados, farmácias, revendas e ecopontos credenciados.',
          ),
          const SizedBox(height: 22),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              'Contato e Suporte do Aplicativo',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0F172A),
              ),
            ),
          ),
          const SizedBox(height: 12),
          _CardCanalPublico(
            icone: Icons.eco_outlined,
            corIcone: _corPrimaria,
            titulo: 'EcoMapeia 1.0',
            subtitulo: _emailSuporte,
            descricao:
                'Iniciativa voltada à Cidadania Digital, participação comunitária e conscientização ambiental para apoio à zeladoria e sustentabilidade em ambientes urbanos.',
            acoes: <Widget>[
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: _corPrimaria,
                  foregroundColor: Colors.white,
                ),
                onPressed: () => _abrirEmailSuporte(context),
                icon: const Icon(Icons.mail_outline, size: 18),
                label: const Text('Enviar e-mail'),
              ),
              OutlinedButton.icon(
                onPressed: () => _copiarTexto(
                  context,
                  valor: _emailSuporte,
                  rotulo: 'E-mail $_emailSuporte',
                ),
                icon: const Icon(Icons.copy, size: 17),
                label: const Text('Copiar e-mail'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CardCanalPublico extends StatelessWidget {
  const _CardCanalPublico({
    required this.icone,
    required this.corIcone,
    required this.titulo,
    required this.subtitulo,
    required this.descricao,
    this.acoes = const <Widget>[],
  });

  final IconData icone;
  final Color corIcone;
  final String titulo;
  final String subtitulo;
  final String descricao;
  final List<Widget> acoes;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x08000000),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: corIcone.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(icone, color: corIcone, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      titulo,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitulo,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: Color(0xFF475569),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            descricao,
            style: const TextStyle(
              fontSize: 13.5,
              color: Color(0xFF334155),
              height: 1.4,
            ),
          ),
          if (acoes.isNotEmpty) ...<Widget>[
            const SizedBox(height: 14),
            Wrap(
              spacing: 10,
              runSpacing: 8,
              children: acoes,
            ),
          ],
        ],
      ),
    );
  }
}
