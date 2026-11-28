import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import 'package:app_zeladoria_feira/models/ocorrencia_model.dart';
import 'package:app_zeladoria_feira/screens/mapa_principal_screen.dart';
import 'package:app_zeladoria_feira/services/ocorrencia_service.dart';
import 'package:app_zeladoria_feira/widgets/detalhes_ocorrencia_sheet.dart';
import 'package:app_zeladoria_feira/widgets/nova_denuncia_sheet.dart';

class _FakeOcorrenciaService extends OcorrenciaService {
  String? ultimaCategoria;
  String? ultimaDescricao;
  String? ultimoFotoPath;

  @override
  Future<CriacaoOcorrenciaResponse> criarOcorrencia({
    required double latitude,
    required double longitude,
    required String categoriaResiduo,
    required String descricao,
    required String fotoPath,
  }) async {
    ultimaCategoria = categoriaResiduo;
    ultimaDescricao = descricao;
    ultimoFotoPath = fotoPath;
    return const CriacaoOcorrenciaResponse(
      mensagem: 'Denúncia cadastrada',
      idOcorrencia: 99,
      urlFoto: 'https://example.com/foto.jpg',
    );
  }
}

void main() {
  testWidgets('MapaPrincipalScreen exibe título, botões e legenda semiótica', (
    WidgetTester tester,
  ) async {
    final MockClient mockClient = MockClient((http.Request request) async {
      return http.Response.bytes(utf8.encode('[]'), 200);
    });
    final OcorrenciaService service = OcorrenciaService(client: mockClient);

    await tester.pumpWidget(
      MaterialApp(home: MapaPrincipalScreen(ocorrenciaService: service)),
    );
    await tester.pump();

    expect(find.text('EcoMapeia • Feira de Santana'), findsOneWidget);
    expect(find.text('Denunciar Foco'), findsOneWidget);
    expect(find.byIcon(Icons.my_location), findsOneWidget);
    expect(find.byIcon(Icons.refresh), findsOneWidget);

    await tester.tap(find.byIcon(Icons.info_outline));
    await tester.pumpAndSettle();

    expect(find.text('Legenda das Categorias'), findsOneWidget);
    expect(find.text('Risco Biológico / Hospitalar'), findsOneWidget);
    expect(find.text('Entulho / Volumosos'), findsOneWidget);
    expect(find.text('Sucata Metálica / Veículo'), findsOneWidget);
    expect(find.text('Lixo Eletrônico / Químico'), findsOneWidget);
    expect(find.text('Orgânico / Domiciliar'), findsOneWidget);
  });

  testWidgets('MapaPrincipalScreen renderiza marcador da API e abre detalhes', (
    WidgetTester tester,
  ) async {
    final MockClient mockClient = MockClient((http.Request request) async {
      final List<int> bytesUtf8 = utf8.encode(
        jsonEncode(<Map<String, dynamic>>[
          <String, dynamic>{
            'id_ocorrencia': 9,
            'latitude': -12.2564,
            'longitude': -38.9560,
            'categoria_residuo': 'ENTULHO',
            'descricao': 'Restos de obra na avenida',
            'data_hora_registro': '28/11/2026 18:48',
            'status_coleta': 'PENDENTE',
            'fotos': <String>[],
          },
        ]),
      );
      return http.Response.bytes(bytesUtf8, 200);
    });
    final OcorrenciaService service = OcorrenciaService(client: mockClient);

    await tester.pumpWidget(
      MaterialApp(home: MapaPrincipalScreen(ocorrenciaService: service)),
    );
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.weekend), findsOneWidget);

    await tester.tap(find.byIcon(Icons.weekend));
    await tester.pumpAndSettle();

    expect(find.text('Entulho / Volumosos'), findsOneWidget);
    expect(find.text('Restos de obra na avenida'), findsOneWidget);
  });

  testWidgets('NovaDenunciaSheet exibe GPS bloqueado, valida e envia denúncia', (
    WidgetTester tester,
  ) async {
    final _FakeOcorrenciaService fakeService = _FakeOcorrenciaService();
    bool? resultadoModal;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (BuildContext context) {
              return ElevatedButton(
                onPressed: () async {
                  resultadoModal = await showModalBottomSheet<bool>(
                    context: context,
                    isScrollControlled: true,
                    builder: (_) => NovaDenunciaSheet(
                      latitude: -12.2564,
                      longitude: -38.9560,
                      fotoInicial: XFile('/caminho/simulado/foto.jpg'),
                      ocorrenciaService: fakeService,
                    ),
                  );
                },
                child: const Text('Abrir'),
              );
            },
          ),
        ),
      ),
    );

    await tester.tap(find.text('Abrir'));
    await tester.pumpAndSettle();

    expect(
      find.text('GPS Automático: -12.25640, -38.95600'),
      findsOneWidget,
    );
    expect(find.byIcon(Icons.lock), findsOneWidget);

    await tester.ensureVisible(find.text('ENVIAR DENÚNCIA'));
    await tester.tap(find.text('ENVIAR DENÚNCIA'));
    await tester.pump();

    expect(
      find.text(
        'Selecione manualmente a categoria do resíduo antes de enviar.',
      ),
      findsOneWidget,
    );

    await tester.ensureVisible(find.text('Entulho / Volumosos'));
    await tester.tap(find.text('Entulho / Volumosos'));
    await tester.pump();

    await tester.ensureVisible(find.text('ENVIAR DENÚNCIA'));
    await tester.tap(find.text('ENVIAR DENÚNCIA'));
    await tester.pumpAndSettle();

    expect(resultadoModal, isTrue);
    expect(fakeService.ultimaCategoria, 'ENTULHO');
    expect(fakeService.ultimoFotoPath, '/caminho/simulado/foto.jpg');
  });

  testWidgets('DetalhesOcorrenciaSheet exibe dados da ocorrência e status', (
    WidgetTester tester,
  ) async {
    const OcorrenciaModel ocorrencia = OcorrenciaModel(
      idOcorrencia: 7,
      latitude: -12.2564,
      longitude: -38.9560,
      categoriaResiduo: 'SUCATA',
      descricao: 'Carcaça abandonada na calçada',
      dataHoraRegistro: '28/11/2026 18:48',
      statusColeta: 'PENDENTE',
      fotos: <String>[],
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: DetalhesOcorrenciaSheet(ocorrencia: ocorrencia)),
      ),
    );

    expect(find.text('Sucata Metálica / Veículo'), findsOneWidget);
    expect(find.text('Foco de vetores / Metais'), findsOneWidget);
    expect(find.text('PENDENTE'), findsOneWidget);
    expect(find.text('-12.25640, -38.95600'), findsOneWidget);
    expect(find.text('Carcaça abandonada na calçada'), findsOneWidget);
  });
}
