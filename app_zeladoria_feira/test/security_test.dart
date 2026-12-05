import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:app_zeladoria_feira/models/ocorrencia_model.dart';
import 'package:app_zeladoria_feira/screens/auth_screen.dart';
import 'package:app_zeladoria_feira/screens/conta_screen.dart';
import 'package:app_zeladoria_feira/screens/contatos_screen.dart';
import 'package:app_zeladoria_feira/screens/mapa_principal_screen.dart';
import 'package:app_zeladoria_feira/services/auth_service.dart';
import 'package:app_zeladoria_feira/services/ocorrencia_service.dart';
import 'package:app_zeladoria_feira/utils/seguranca_validators.dart';
import 'package:app_zeladoria_feira/widgets/detalhes_ocorrencia_sheet.dart';
import 'package:app_zeladoria_feira/widgets/nova_denuncia_sheet.dart';

class _ControlledOcorrenciaService extends OcorrenciaService {
  int chamadasCriar = 0;
  int chamadasValidacao = 0;
  int chamadasMinhas = 0;
  Completer<CriacaoOcorrenciaResponse>? completerCriar;
  Completer<ValidacaoOcorrenciaResponse>? completerValidacao;
  OcorrenciaApiException? erroValidacao;
  OcorrenciaApiException? erroCriar;

  @override
  Future<List<OcorrenciaModel>> listarMinhasOcorrencias(String token) async {
    chamadasMinhas++;
    return super.listarMinhasOcorrencias(token);
  }

  @override
  Future<CriacaoOcorrenciaResponse> criarOcorrencia({
    required double latitude,
    required double longitude,
    required String categoriaResiduo,
    required String descricao,
    required String fotoPath,
    required String token,
  }) async {
    chamadasCriar++;
    if (erroCriar != null) {
      throw erroCriar!;
    }
    if (completerCriar != null) {
      return completerCriar!.future;
    }
    return const CriacaoOcorrenciaResponse(
      mensagem: 'Denúncia registrada com sucesso!',
      idOcorrencia: 77,
      urlFoto: '',
    );
  }

  @override
  Future<ValidacaoOcorrenciaResponse> enviarValidacao({
    required int idOcorrencia,
    required bool lixoPresente,
    required String token,
  }) async {
    chamadasValidacao++;
    if (erroValidacao != null) {
      throw erroValidacao!;
    }
    if (completerValidacao != null) {
      return completerValidacao!.future;
    }
    return ValidacaoOcorrenciaResponse(
      mensagem: 'Validação registrada com sucesso!',
      meuVoto: lixoPresente ? 'PRESENTE' : 'COLETADO',
    );
  }
}

Position _criarPosicaoTeste({
  required double latitude,
  required double longitude,
  bool isMocked = false,
}) {
  return Position(
    latitude: latitude,
    longitude: longitude,
    timestamp: DateTime.utc(2026, 12, 5, 12),
    accuracy: 5.0,
    altitude: 210.0,
    altitudeAccuracy: 3.0,
    heading: 0.0,
    headingAccuracy: 1.0,
    speed: 0.0,
    speedAccuracy: 0.5,
    isMocked: isMocked,
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    FlutterSecureStorage.setMockInitialValues(<String, String>{});
  });

  group('Validacao de autenticacao, limites e campos de senha', () {
    test('rejeita entradas malformadas ou fora de limite em nome, email e senha', () {
      expect(SegurancaValidators.validarNome(''), isNotNull);
      expect(SegurancaValidators.validarNome('   '), isNotNull);
      expect(SegurancaValidators.validarNome('Ab'), isNotNull);
      expect(SegurancaValidators.validarNome('A' * 121), isNotNull);
      expect(SegurancaValidators.validarNome('João\nSilva'), isNotNull);
      expect(SegurancaValidators.validarNome('Maria da Silva'), isNull);

      expect(SegurancaValidators.validarEmail(''), isNotNull);
      expect(SegurancaValidators.validarEmail('email_invalido'), isNotNull);
      expect(SegurancaValidators.validarEmail('user..duplo@feira.br'), isNotNull);
      expect(SegurancaValidators.validarEmail('user@dominio'), isNotNull);
      expect(
        SegurancaValidators.validarEmail('${'a' * 175}@feira.br'),
        isNotNull,
      );
      expect(
        SegurancaValidators.normalizarEmail('  Cidadao@Feira.BR '),
        'cidadao@feira.br',
      );
      expect(SegurancaValidators.validarEmail('cidadao@feira.br'), isNull);

      expect(SegurancaValidators.validarSenhaCadastro(''), isNotNull);
      expect(SegurancaValidators.validarSenhaCadastro('        '), isNotNull);
      expect(SegurancaValidators.validarSenhaCadastro('Eco@12'), isNotNull);
      expect(
        SegurancaValidators.validarSenhaCadastro('${'A' * 127}a@'),
        isNotNull,
      );
      expect(SegurancaValidators.validarSenhaCadastro('minuscula@1'), isNotNull);
      expect(SegurancaValidators.validarSenhaCadastro('MAIUSCULA@1'), isNotNull);
      expect(SegurancaValidators.validarSenhaCadastro('SemEspecial1'), isNotNull);
      expect(SegurancaValidators.validarSenhaCadastro('Eco@2026'), isNull);

      expect(SegurancaValidators.validarSenhaLogin(''), isNotNull);
      expect(SegurancaValidators.validarSenhaLogin('      '), isNotNull);
      expect(SegurancaValidators.validarSenhaLogin('12345'), isNotNull);
      expect(SegurancaValidators.validarSenhaLogin('x' * 129), isNotNull);
      expect(SegurancaValidators.validarSenhaLogin('123456'), isNull);
    });

    testWidgets(
      'AuthScreen desabilita sugestoes/autocorrecao em senhas e valida confirmacao',
      (WidgetTester tester) async {
        final AuthService authService = AuthService();

        await tester.pumpWidget(
          MaterialApp(
            home: AuthScreen(authService: authService, abaInicial: 1),
          ),
        );

        final Iterable<EditableText> editables = tester.widgetList<EditableText>(
          find.byType(EditableText),
        );
        final List<EditableText> camposSenha = editables
            .where((EditableText item) => item.obscureText)
            .toList();

        expect(camposSenha, hasLength(2));
        for (final EditableText campo in camposSenha) {
          expect(campo.enableSuggestions, isFalse);
          expect(campo.autocorrect, isFalse);
        }

        await tester.enterText(
          find.widgetWithText(TextFormField, 'Nome completo'),
          'Maria Oliveira',
        );
        await tester.enterText(
          find.widgetWithText(TextFormField, 'E-mail'),
          'maria@feira.br',
        );
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Senha'),
          'Eco@2026',
        );
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Confirmar senha'),
          'Outra@2026',
        );

        await tester.ensureVisible(find.text('CRIAR CONTA'));
        await tester.tap(find.text('CRIAR CONTA'));
        await tester.pump();

        expect(find.text('As senhas não coincidem.'), findsOneWidget);
      },
    );
  });

  group('Armazenamento criptografado de sessao (MASVS-STORAGE)', () {
    test(
      'persiste JWT no FlutterSecureStorage e expurga residuos em texto puro do SharedPreferences',
      () async {
        SharedPreferences.setMockInitialValues(<String, Object>{
          'access_token': 'token_legado_texto_puro',
          'email': 'legado@feira.br',
        });

        final AuthService sessaoInicial = AuthService();
        await sessaoInicial.carregarSessao(validarNoServidor: false);
        expect(sessaoInicial.isLoggedIn, isFalse);

        final SharedPreferences prefsAposLimpeza =
            await SharedPreferences.getInstance();
        expect(prefsAposLimpeza.getString('access_token'), isNull);
        expect(prefsAposLimpeza.getString('email'), isNull);

        final MockClient mockClient = MockClient((http.Request request) async {
          return http.Response.bytes(
            utf8.encode(
              jsonEncode(<String, dynamic>{
                'access_token': 'jwt_criptografado_seguro',
                'token_type': 'bearer',
                'usuario': <String, dynamic>{
                  'id_usuario': 21,
                  'nome': 'Lucas Ferreira',
                  'email': 'lucas@feira.br',
                },
              }),
            ),
            200,
          );
        });

        const FlutterSecureStorage secureStorage = FlutterSecureStorage();
        final AuthService authLogin = AuthService(
          client: mockClient,
          secureStorage: secureStorage,
        );
        await authLogin.login(email: 'LUCAS@FEIRA.BR ', senha: 'Eco@2026');

        expect(
          await secureStorage.read(key: 'access_token'),
          'jwt_criptografado_seguro',
        );
        expect(prefsAposLimpeza.getString('access_token'), isNull);

        await authLogin.logout();
        expect(await secureStorage.read(key: 'access_token'), isNull);
        expect(authLogin.isLoggedIn, isFalse);
        expect(authLogin.usuario, isNull);
      },
    );
  });

  group('Controle de acesso client-side para visitantes', () {
    test('OcorrenciaService bloqueia chamadas autenticadas quando token esta vazio', () async {
      final OcorrenciaService service = OcorrenciaService(
        client: MockClient((_) async => http.Response('[]', 200)),
      );

      expect(
        () => service.listarMinhasOcorrencias('   '),
        throwsA(
          isA<OcorrenciaApiException>().having(
            (OcorrenciaApiException e) => e.isNaoAutorizado,
            'isNaoAutorizado',
            isTrue,
          ),
        ),
      );

      expect(
        () => service.criarOcorrencia(
          latitude: -12.2564,
          longitude: -38.9560,
          categoriaResiduo: 'ENTULHO',
          descricao: 'Teste',
          fotoPath: 'foto.jpg',
          token: '',
        ),
        throwsA(
          isA<OcorrenciaApiException>().having(
            (OcorrenciaApiException e) => e.isNaoAutorizado,
            'isNaoAutorizado',
            isTrue,
          ),
        ),
      );

      expect(
        () => service.enviarValidacao(
          idOcorrencia: 5,
          lixoPresente: true,
          token: '',
        ),
        throwsA(
          isA<OcorrenciaApiException>().having(
            (OcorrenciaApiException e) => e.isNaoAutorizado,
            'isNaoAutorizado',
            isTrue,
          ),
        ),
      );
    });

    testWidgets(
      'ContaScreen redireciona visitante nao autenticado sem requisitar /ocorrencias/minhas',
      (WidgetTester tester) async {
        final _ControlledOcorrenciaService ocorrenciaService =
            _ControlledOcorrenciaService();
        final AuthService authVisitante = AuthService();

        await tester.pumpWidget(
          MaterialApp(
            home: ContaScreen(
              authService: authVisitante,
              ocorrenciaService: ocorrenciaService,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(ocorrenciaService.chamadasMinhas, 0);
        expect(find.text('Acesso Cidadão'), findsOneWidget);
        expect(
          find.text('Entre na sua conta para visualizar suas denúncias.'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'DetalhesOcorrenciaSheet oculta botoes de validacao para visitante',
      (WidgetTester tester) async {
        const OcorrenciaModel ocorrencia = OcorrenciaModel(
          idOcorrencia: 9,
          latitude: -12.2564,
          longitude: -38.9560,
          categoriaResiduo: 'ENTULHO',
          descricao: 'Entulho acumulado na esquina',
          dataHoraRegistro: '05/12/2026 09:00',
          statusColeta: 'PENDENTE',
          fotos: <String>[],
        );

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: DetalhesOcorrenciaSheet(
                ocorrencia: ocorrencia,
                authService: AuthService(),
                ocorrenciaService: _ControlledOcorrenciaService(),
              ),
            ),
          ),
        );

        expect(find.text('Lixo não está mais presente'), findsNothing);
        expect(find.text('Lixo ainda está presente'), findsNothing);
        expect(find.text('Ajude a manter o mapa atualizado'), findsNothing);
      },
    );
  });

  group('Integridade geografica e deteccao de Fake GPS', () {
    test('rejeita coordenadas (0.0, 0.0), NaN, Infinity e valores fora de faixa', () {
      expect(
        SegurancaValidators.validarCoordenadas(latitude: 0.0, longitude: 0.0),
        isNotNull,
      );
      expect(
        SegurancaValidators.validarCoordenadas(
          latitude: double.nan,
          longitude: -38.9560,
        ),
        isNotNull,
      );
      expect(
        SegurancaValidators.validarCoordenadas(
          latitude: -12.2564,
          longitude: double.infinity,
        ),
        isNotNull,
      );
      expect(
        SegurancaValidators.validarCoordenadas(
          latitude: 91.5,
          longitude: -38.9560,
        ),
        isNotNull,
      );
      expect(
        SegurancaValidators.validarCoordenadas(
          latitude: -12.2564,
          longitude: -181.0,
        ),
        isNotNull,
      );
      expect(
        SegurancaValidators.validarPosicaoGps(
          latitude: -12.2564,
          longitude: -38.9560,
          isMocked: true,
        ),
        contains('Localização simulada detectada'),
      );
      expect(
        SegurancaValidators.validarPosicaoGps(
          latitude: -12.2564,
          longitude: -38.9560,
          isMocked: false,
        ),
        isNull,
      );
    });

    testWidgets(
      'MapaPrincipalScreen bloqueia denuncia quando GPS simulado (isMocked == true) e detectado',
      (WidgetTester tester) async {
        FlutterSecureStorage.setMockInitialValues(<String, String>{
          'access_token': 'jwt_gps_teste',
          'id_usuario': '7',
          'nome': 'Cidadão Feira',
          'email': 'cidadao@feira.br',
        });

        final MockClient mockClient = MockClient((_) async {
          return http.Response.bytes(utf8.encode('[]'), 200);
        });
        final AuthService authService = AuthService(client: mockClient);
        final OcorrenciaService ocorrenciaService = OcorrenciaService(
          client: mockClient,
        );
        bool abriuCamera = false;

        await tester.pumpWidget(
          MaterialApp(
            home: MapaPrincipalScreen(
              authService: authService,
              ocorrenciaService: ocorrenciaService,
              validarSessaoNoServidor: false,
              obterPosicaoGpsOverride: () async => _criarPosicaoTeste(
                latitude: -12.2564,
                longitude: -38.9560,
                isMocked: true,
              ),
              capturarFotoCameraOverride: () async {
                abriuCamera = true;
                return XFile('/simulado/foto.jpg');
              },
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Denunciar Foco'));
        await tester.pumpAndSettle();

        expect(abriuCamera, isFalse);
        expect(find.byType(NovaDenunciaSheet), findsNothing);
        expect(
          find.text(
            'Localização simulada detectada. Desative aplicativos de GPS falso para registrar uma denúncia.',
          ),
          findsOneWidget,
        );
      },
    );
  });

  group('Validacao de categoria, descricao e upload seguro de imagem', () {
    test('valida whitelist de categorias e limite de 255 caracteres na descricao', () {
      for (final String valida in <String>[
        'BIOLOGICO',
        'ENTULHO',
        'SUCATA',
        'ELETRONICO',
        'ORGANICO',
      ]) {
        expect(SegurancaValidators.validarCategoriaResiduo(valida), isNull);
      }

      expect(SegurancaValidators.validarCategoriaResiduo('QUIMICO'), isNotNull);
      expect(SegurancaValidators.validarCategoriaResiduo(''), isNotNull);

      expect(
        SegurancaValidators.validarDescricaoOcorrencia('a' * 255),
        isNull,
      );
      expect(
        SegurancaValidators.validarDescricaoOcorrencia('a' * 256),
        isNotNull,
      );
      expect(
        SegurancaValidators.sanitizarDescricaoOcorrencia('Foco\x00  na\trua'),
        'Foco na rua',
      );
    });

    test(
      'rejeita imagem inexistente, vazia, com extensao proibida ou maior que 5 MB',
      () async {
        final Directory tempDir = await Directory.systemTemp.createTemp(
          'ecomapeia_sec_img_',
        );
        try {
          final File arquivoExe = File('${tempDir.path}/payload.exe');
          await arquivoExe.writeAsBytes(<int>[1, 2, 3, 4]);

          final File arquivoVazio = File('${tempDir.path}/vazia.jpg');
          await arquivoVazio.writeAsBytes(const <int>[]);

          final File arquivoAcima5Mb = File('${tempDir.path}/gigante.png');
          await arquivoAcima5Mb.writeAsBytes(
            List<int>.filled(
              SegurancaValidators.tamanhoMaximoImagemBytes + 128,
              0x41,
            ),
          );

          final File arquivoValido = File('${tempDir.path}/valida.webp');
          await arquivoValido.writeAsBytes(<int>[82, 73, 70, 70, 1, 2, 3, 4]);

          expect(
            SegurancaValidators.validarArquivoImagem(
              '${tempDir.path}/nao_existe.jpg',
            ),
            isNotNull,
          );
          expect(
            SegurancaValidators.validarArquivoImagem(arquivoExe.path),
            isNotNull,
          );
          expect(
            SegurancaValidators.validarArquivoImagem(arquivoVazio.path),
            isNotNull,
          );
          expect(
            SegurancaValidators.validarArquivoImagem(arquivoAcima5Mb.path),
            contains('5 MB'),
          );
          expect(
            SegurancaValidators.validarArquivoImagem(arquivoValido.path),
            isNull,
          );

          final OcorrenciaService service = OcorrenciaService(
            client: MockClient((_) async => http.Response('{}', 200)),
          );
          await expectLater(
            () => service.criarOcorrencia(
              latitude: -12.2564,
              longitude: -38.9560,
              categoriaResiduo: 'SUCATA',
              descricao: 'Teste tamanho',
              fotoPath: arquivoAcima5Mb.path,
              token: 'jwt_ok',
            ),
            throwsA(
              isA<OcorrenciaApiException>().having(
                (OcorrenciaApiException e) => e.mensagem,
                'mensagem',
                contains('5 MB'),
              ),
            ),
          );
        } finally {
          await tempDir.delete(recursive: true);
        }
      },
    );
  });

  group('Ciclo de vida HTTP 401, conflito HTTP 409 e sanitizacao de erros', () {
    test('HTTP 401 em /auth/me limpa sessao segura automaticamente', () async {
      FlutterSecureStorage.setMockInitialValues(<String, String>{
        'access_token': 'jwt_expirado',
        'id_usuario': '3',
        'nome': 'Usuário Expirado',
        'email': 'expirado@feira.br',
      });

      final MockClient mock401 = MockClient((http.Request request) async {
        return http.Response.bytes(
          utf8.encode('{"detail":"Token expirado"}'),
          401,
        );
      });

      const FlutterSecureStorage storage = FlutterSecureStorage();
      final AuthService authService = AuthService(
        client: mock401,
        secureStorage: storage,
      );
      await authService.carregarSessao(validarNoServidor: true);

      expect(authService.isLoggedIn, isFalse);
      expect(authService.token, isNull);
      expect(await storage.read(key: 'access_token'), isNull);
    });

    testWidgets(
      'DetalhesOcorrenciaSheet limpa sessao no HTTP 401 e bloqueia novo voto no HTTP 409',
      (WidgetTester tester) async {
        const OcorrenciaModel ocorrencia = OcorrenciaModel(
          idOcorrencia: 33,
          latitude: -12.2564,
          longitude: -38.9560,
          categoriaResiduo: 'ORGANICO',
          descricao: 'Resíduos orgânicos na via',
          dataHoraRegistro: '05/12/2026 10:15',
          statusColeta: 'PENDENTE',
          fotos: <String>[],
        );

        FlutterSecureStorage.setMockInitialValues(<String, String>{
          'access_token': 'jwt_conflito',
          'id_usuario': '11',
          'nome': 'Ana Teste',
          'email': 'ana@feira.br',
        });
        final AuthService auth409 = AuthService();
        await auth409.carregarSessao(validarNoServidor: false);

        final _ControlledOcorrenciaService service409 =
            _ControlledOcorrenciaService()
              ..erroValidacao = const OcorrenciaApiException(
                'Você já registrou sua validação para esta ocorrência.',
                statusCode: 409,
              );

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: DetalhesOcorrenciaSheet(
                ocorrencia: ocorrencia,
                authService: auth409,
                ocorrenciaService: service409,
              ),
            ),
          ),
        );

        await tester.ensureVisible(find.text('Lixo ainda está presente'));
        await tester.tap(find.text('Lixo ainda está presente'));
        await tester.pumpAndSettle();

        expect(
          find.text('Você já registrou sua validação para esta ocorrência.'),
          findsOneWidget,
        );
        expect(find.text('Lixo ainda está presente'), findsNothing);
        expect(find.text('Lixo não está mais presente'), findsNothing);

        final _ControlledOcorrenciaService service401 =
            _ControlledOcorrenciaService()
              ..erroValidacao = const OcorrenciaApiException(
                'Sua sessão expirou.',
                statusCode: 401,
              );
        bool callbackExpiracaoAcionado = false;

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Builder(
                builder: (BuildContext context) {
                  return ElevatedButton(
                    onPressed: () {
                      showModalBottomSheet<void>(
                        context: context,
                        isScrollControlled: true,
                        builder: (_) => DetalhesOcorrenciaSheet(
                          ocorrencia: ocorrencia,
                          authService: auth409,
                          ocorrenciaService: service401,
                          onSessaoExpirada: () {
                            callbackExpiracaoAcionado = true;
                          },
                        ),
                      );
                    },
                    child: const Text('Abrir Detalhes'),
                  );
                },
              ),
            ),
          ),
        );

        await tester.tap(find.text('Abrir Detalhes'));
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text('Lixo não está mais presente'));
        await tester.tap(find.text('Lixo não está mais presente'));
        await tester.pumpAndSettle();

        expect(auth409.isLoggedIn, isFalse);
        expect(callbackExpiracaoAcionado, isTrue);
      },
    );

    test('mascara erros HTTP 500, stack traces e SQL sem expor infraestrutura', () {
      final String msg500 = SegurancaValidators.sanitizarMensagemServidor(
        'Traceback (most recent call last): psycopg2.OperationalError',
        fallback: 'Erro padrão.',
        statusCode: 500,
      );
      expect(msg500, isNot(contains('Traceback')));
      expect(msg500, isNot(contains('psycopg')));

      final String msgVazamento = SegurancaValidators.sanitizarMensagemServidor(
        'Falha em SELECT * FROM usuarios em http://18.217.178.170:8000',
        fallback: 'Falha ao processar solicitação.',
        statusCode: 400,
      );
      expect(msgVazamento, 'Falha ao processar solicitação.');
    });
  });

  group('Prevencao de duplo envio concorrente (double-tap)', () {
    testWidgets(
      'NovaDenunciaSheet impede requisicoes duplicadas ao tocar duas vezes em ENVIAR DENUNCIA',
      (WidgetTester tester) async {
        final Completer<CriacaoOcorrenciaResponse> completer =
            Completer<CriacaoOcorrenciaResponse>();
        final _ControlledOcorrenciaService service =
            _ControlledOcorrenciaService()..completerCriar = completer;

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: NovaDenunciaSheet(
                latitude: -12.2564,
                longitude: -38.9560,
                fotoInicial: XFile('/simulado/evidencia.jpg'),
                ocorrenciaService: service,
                token: 'jwt_unico',
              ),
            ),
          ),
        );

        await tester.ensureVisible(find.text('Sucata / Metais'));
        await tester.tap(find.text('Sucata / Metais'));
        await tester.pump();

        final Finder botaoEnviar = find.widgetWithText(
          FilledButton,
          'ENVIAR DENÚNCIA',
        );
        await tester.ensureVisible(botaoEnviar);
        await tester.tap(botaoEnviar);
        await tester.tap(botaoEnviar, warnIfMissed: false);
        await tester.pump();

        expect(service.chamadasCriar, 1);

        completer.complete(
          const CriacaoOcorrenciaResponse(
            mensagem: 'OK',
            idOcorrencia: 88,
            urlFoto: '',
          ),
        );
        await tester.pumpAndSettle();
      },
    );

    testWidgets(
      'DetalhesOcorrenciaSheet impede votos concorrentes em duplo toque rapido',
      (WidgetTester tester) async {
        FlutterSecureStorage.setMockInitialValues(<String, String>{
          'access_token': 'jwt_voto_unico',
          'id_usuario': '14',
          'nome': 'Pedro Souza',
          'email': 'pedro@feira.br',
        });
        final AuthService authService = AuthService();
        await authService.carregarSessao(validarNoServidor: false);

        final Completer<ValidacaoOcorrenciaResponse> completer =
            Completer<ValidacaoOcorrenciaResponse>();
        final _ControlledOcorrenciaService service =
            _ControlledOcorrenciaService()..completerValidacao = completer;

        const OcorrenciaModel ocorrencia = OcorrenciaModel(
          idOcorrencia: 44,
          latitude: -12.2564,
          longitude: -38.9560,
          categoriaResiduo: 'ELETRONICO',
          descricao: 'Monitores quebrados na calçada',
          dataHoraRegistro: '05/12/2026 11:00',
          statusColeta: 'PENDENTE',
          fotos: <String>[],
        );

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: DetalhesOcorrenciaSheet(
                ocorrencia: ocorrencia,
                authService: authService,
                ocorrenciaService: service,
              ),
            ),
          ),
        );

        final Finder botaoPresente = find.text('Lixo ainda está presente');
        await tester.ensureVisible(botaoPresente);
        await tester.tap(botaoPresente);
        await tester.tap(botaoPresente, warnIfMissed: false);
        await tester.pump();

        expect(service.chamadasValidacao, 1);

        completer.complete(
          const ValidacaoOcorrenciaResponse(
            mensagem: 'Validação registrada com sucesso!',
            meuVoto: 'PRESENTE',
          ),
        );
        await tester.pumpAndSettle();
      },
    );
  });

  group('Regra anti-vies e whitelist de esquemas e URLs externas', () {
    testWidgets(
      'nunca renderiza contadores publicos de votos nem expoe URLs de foto inseguras',
      (WidgetTester tester) async {
        final OcorrenciaModel model = OcorrenciaModel.fromJson(<String, dynamic>{
          'id_ocorrencia': 50,
          'latitude': -12.2564,
          'longitude': -38.9560,
          'categoria_residuo': 'ENTULHO',
          'descricao': 'Restos de obra na rua',
          'data_hora_registro': '05/12/2026 12:00',
          'status_coleta': 'PENDENTE',
          'meu_voto': 'COLETADO',
          'total_votos': 47,
          'votos_coletado': 39,
          'porcentagem_confirmacao': '83%',
          'autor_email': 'terceiro@privado.com',
          'fotos': <dynamic>[
            'javascript:alert(1)',
            'file:///etc/passwd',
            'https://tcc-residuos-feira.s3.us-east-2.amazonaws.com/denuncias/ok.jpg',
          ],
        });

        expect(model.fotos, hasLength(1));
        expect(model.toJson().containsKey('total_votos'), isFalse);
        expect(model.toJson().containsKey('autor_email'), isFalse);

        FlutterSecureStorage.setMockInitialValues(<String, String>{
          'access_token': 'jwt_antivies',
          'id_usuario': '19',
          'nome': 'Carla Lima',
          'email': 'carla@feira.br',
        });
        final AuthService authService = AuthService();
        await authService.carregarSessao(validarNoServidor: false);

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: DetalhesOcorrenciaSheet(
                ocorrencia: model,
                authService: authService,
                ocorrenciaService: _ControlledOcorrenciaService(),
              ),
            ),
          ),
        );

        expect(find.textContaining('47'), findsNothing);
        expect(find.textContaining('39'), findsNothing);
        expect(find.textContaining('83%'), findsNothing);
        expect(find.textContaining('terceiro@privado.com'), findsNothing);
        expect(
          find.text(
            'Você informou: Lixo não está mais presente. Sua contribuição foi enviada à moderação.',
          ),
          findsOneWidget,
        );
      },
    );

    test('ContatosScreen e SegurancaValidators permitem apenas esquemas tel e mailto validos', () {
      expect(
        SegurancaValidators.uriContatoPermitida(Uri.parse('tel:156')),
        isTrue,
      );
      expect(
        SegurancaValidators.uriContatoPermitida(
          Uri.parse('mailto:contato@ecomapeia.com.br?subject=Teste'),
        ),
        isTrue,
      );
      expect(
        SegurancaValidators.uriContatoPermitida(
          Uri.parse('javascript:alert(1)'),
        ),
        isFalse,
      );
      expect(
        SegurancaValidators.uriContatoPermitida(
          Uri.parse('https://malicioso.exemplo.com'),
        ),
        isFalse,
      );
      expect(
        SegurancaValidators.uriContatoPermitida(
          Uri.parse('file:///data/data/secret'),
        ),
        isFalse,
      );
      expect(const ContatosScreen(), isA<ContatosScreen>());
    });
  });
}
