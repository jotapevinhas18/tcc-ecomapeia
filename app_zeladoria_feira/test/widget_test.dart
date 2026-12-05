import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:app_zeladoria_feira/models/ocorrencia_model.dart';
import 'package:app_zeladoria_feira/screens/ajuda_screen.dart';
import 'package:app_zeladoria_feira/screens/auth_screen.dart';
import 'package:app_zeladoria_feira/screens/conta_screen.dart';
import 'package:app_zeladoria_feira/screens/contatos_screen.dart';
import 'package:app_zeladoria_feira/screens/mapa_principal_screen.dart';
import 'package:app_zeladoria_feira/services/auth_service.dart';
import 'package:app_zeladoria_feira/services/ocorrencia_service.dart';
import 'package:app_zeladoria_feira/widgets/detalhes_ocorrencia_sheet.dart';
import 'package:app_zeladoria_feira/widgets/nova_denuncia_sheet.dart';

class _FakeOcorrenciaService extends OcorrenciaService {
  String? ultimaCategoria;
  String? ultimoToken;

  @override
  Future<CriacaoOcorrenciaResponse> criarOcorrencia({
    required double latitude,
    required double longitude,
    required String categoriaResiduo,
    required String descricao,
    required String fotoPath,
    required String token,
  }) async {
    ultimaCategoria = categoriaResiduo;
    ultimoToken = token;
    return const CriacaoOcorrenciaResponse(
      mensagem: 'Denúncia cadastrada',
      idOcorrencia: 99,
      urlFoto: 'https://example.com/foto.jpg',
    );
  }

  @override
  Future<ValidacaoOcorrenciaResponse> enviarValidacao({
    required int idOcorrencia,
    required bool lixoPresente,
    required String token,
  }) async {
    return ValidacaoOcorrenciaResponse(
      mensagem: 'Validação registrada com sucesso!',
      meuVoto: lixoPresente ? 'PRESENTE' : 'COLETADO',
    );
  }
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    FlutterSecureStorage.setMockInitialValues(<String, String>{});
  });

  testWidgets(
    'MapaPrincipalScreen abre sem login, exibe Modo Visitante no Drawer e barreira ao denunciar',
    (WidgetTester tester) async {
      final MockClient mockClient = MockClient((http.Request request) async {
        return http.Response.bytes(utf8.encode('[]'), 200);
      });
      final OcorrenciaService ocorrenciaService = OcorrenciaService(
        client: mockClient,
      );
      final AuthService authService = AuthService(client: mockClient);

      await tester.pumpWidget(
        MaterialApp(
          home: MapaPrincipalScreen(
            ocorrenciaService: ocorrenciaService,
            authService: authService,
            validarSessaoNoServidor: false,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('EcoMapeia 1.0'), findsOneWidget);
      expect(find.text('Denunciar Foco'), findsOneWidget);

      await tester.tap(find.byTooltip('Open navigation menu'));
      await tester.pumpAndSettle();

      expect(find.text('Modo Visitante'), findsOneWidget);
      expect(find.text('Entrar ou Criar Conta'), findsOneWidget);

      Navigator.of(tester.element(find.byType(Drawer))).pop();
      await tester.pumpAndSettle();

      await tester.tap(find.text('Denunciar Foco'));
      await tester.pumpAndSettle();

      expect(
        find.text('Entre ou crie sua conta gratuita para registrar uma denúncia.'),
        findsOneWidget,
      );
      expect(find.text('Entrar'), findsOneWidget);
      expect(find.text('Criar Conta'), findsOneWidget);
    },
  );

  testWidgets(
    'DetalhesOcorrenciaSheet oculta validacao para visitante e permite voto individual para logado',
    (WidgetTester tester) async {
      const OcorrenciaModel ocorrenciaPerigosa = OcorrenciaModel(
        idOcorrencia: 10,
        latitude: -12.2564,
        longitude: -38.9560,
        categoriaResiduo: 'BIOLOGICO',
        descricao: 'Seringas descartadas em terreno baldio',
        dataHoraRegistro: '28/11/2026 18:48',
        statusColeta: 'PENDENTE',
        fotos: <String>[],
      );

      final _FakeOcorrenciaService fakeOcorrencia = _FakeOcorrenciaService();
      final AuthService authVisitante = AuthService();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DetalhesOcorrenciaSheet(
              ocorrencia: ocorrenciaPerigosa,
              authService: authVisitante,
              ocorrenciaService: fakeOcorrencia,
            ),
          ),
        ),
      );

      expect(
        find.textContaining('Alerta de Risco (NBR 10.004)'),
        findsOneWidget,
      );
      expect(find.text('Ajude a manter o mapa atualizado'), findsNothing);

      FlutterSecureStorage.setMockInitialValues(<String, String>{
        'access_token': 'jwt_valido',
        'id_usuario': '2',
        'nome': 'Maria Silva',
        'email': 'maria@email.com',
      });
      final AuthService authLogado = AuthService();
      await authLogado.carregarSessao(validarNoServidor: false);

      OcorrenciaModel? sincronizada;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DetalhesOcorrenciaSheet(
              ocorrencia: ocorrenciaPerigosa,
              authService: authLogado,
              ocorrenciaService: fakeOcorrencia,
              onOcorrenciaAtualizada: (OcorrenciaModel nova) {
                sincronizada = nova;
              },
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Ajude a manter o mapa atualizado'), findsOneWidget);
      await tester.ensureVisible(find.text('Lixo não está mais presente'));
      await tester.tap(find.text('Lixo não está mais presente'));
      await tester.pumpAndSettle();

      expect(sincronizada?.meuVoto, 'COLETADO');
      expect(
        find.text(
          'Você informou: Lixo não está mais presente. Sua contribuição foi enviada à moderação.',
        ),
        findsOneWidget,
      );
      expect(find.text('Lixo ainda está presente'), findsNothing);
    },
  );

  testWidgets('NovaDenunciaSheet valida categoria e envia com token JWT', (
    WidgetTester tester,
  ) async {
    final _FakeOcorrenciaService fakeService = _FakeOcorrenciaService();
    ResultadoNovaDenuncia? resultadoModal;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (BuildContext context) {
              return ElevatedButton(
                onPressed: () async {
                  resultadoModal =
                      await showModalBottomSheet<ResultadoNovaDenuncia>(
                        context: context,
                        isScrollControlled: true,
                        builder: (_) => NovaDenunciaSheet(
                          latitude: -12.2564,
                          longitude: -38.9560,
                          fotoInicial: XFile('/caminho/simulado/foto.jpg'),
                          ocorrenciaService: fakeService,
                          token: 'jwt_denuncia',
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

    await tester.ensureVisible(find.text('Entulho / Volumosos'));
    await tester.tap(find.text('Entulho / Volumosos'));
    await tester.pump();

    await tester.ensureVisible(find.text('ENVIAR DENÚNCIA'));
    await tester.tap(find.text('ENVIAR DENÚNCIA'));
    await tester.pumpAndSettle();

    expect(resultadoModal, ResultadoNovaDenuncia.enviada);
    expect(fakeService.ultimaCategoria, 'ENTULHO');
    expect(fakeService.ultimoToken, 'jwt_denuncia');
  });

  testWidgets('Telas AjudaScreen, ContatosScreen e ContaScreen renderizam conteudo', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: AjudaScreen()));
    expect(find.text('Zeladoria Urbana e Saúde Única'), findsOneWidget);
    expect(find.text('Boas práticas ao denunciar'), findsOneWidget);

    await tester.pumpWidget(const MaterialApp(home: ContatosScreen()));
    expect(find.text('Central de Atendimento 156'), findsOneWidget);
    expect(find.text('contato@ecomapeia.com.br'), findsOneWidget);

    FlutterSecureStorage.setMockInitialValues(<String, String>{
      'access_token': 'jwt_conta',
      'id_usuario': '4',
      'nome': 'João Feira',
      'email': 'joao@email.com',
    });
    final MockClient mockClient = MockClient((http.Request request) async {
      return http.Response.bytes(utf8.encode('[]'), 200);
    });
    final AuthService authService = AuthService(client: mockClient);
    await authService.carregarSessao(validarNoServidor: false);
    final OcorrenciaService ocorrenciaService = OcorrenciaService(
      client: mockClient,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: ContaScreen(
          authService: authService,
          ocorrenciaService: ocorrenciaService,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('João Feira'), findsOneWidget);
    expect(
      find.text(
        "Você ainda não registrou nenhuma denúncia. Toque em 'Denunciar Foco' no mapa para começar.",
      ),
      findsOneWidget,
    );
  });

  testWidgets(
    'AuthScreen exige senha forte apenas no cadastro e permite login de contas antigas',
    (WidgetTester tester) async {
      expect(
        AuthScreen.validarSenhaCadastro('curta'),
        'A senha deve ter no mínimo 8 caracteres.',
      );
      expect(
        AuthScreen.validarSenhaCadastro('minusculas@1'),
        'Inclua pelo menos uma letra maiúscula.',
      );
      expect(
        AuthScreen.validarSenhaCadastro('MAIUSCULAS@1'),
        'Inclua pelo menos uma letra minúscula.',
      );
      expect(
        AuthScreen.validarSenhaCadastro('SemEspecial1'),
        'Inclua pelo menos um caractere especial (ex: @, #, !, _).',
      );
      expect(AuthScreen.validarSenhaCadastro('Eco@2026'), isNull);

      final MockClient mockClient = MockClient((http.Request request) async {
        return http.Response.bytes(
          utf8.encode(
            jsonEncode(<String, dynamic>{
              'access_token': 'jwt_antigo_ok',
              'token_type': 'bearer',
              'usuario': <String, dynamic>{
                'id_usuario': 1,
                'nome': 'Conta Antiga',
                'email': 'antiga@email.com',
              },
            }),
          ),
          200,
        );
      });
      final AuthService authService = AuthService(client: mockClient);

      await tester.pumpWidget(
        MaterialApp(home: AuthScreen(authService: authService)),
      );

      await tester.enterText(
        find.widgetWithText(TextFormField, 'E-mail'),
        'antiga@email.com',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Senha'),
        '123456',
      );
      await tester.tap(find.text('ENTRAR'));
      await tester.pumpAndSettle();

      expect(authService.isLoggedIn, isTrue);
      expect(authService.token, 'jwt_antigo_ok');
    },
  );
}
