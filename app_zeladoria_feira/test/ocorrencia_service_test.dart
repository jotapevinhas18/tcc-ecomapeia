import 'dart:convert';
import 'dart:io';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:app_zeladoria_feira/constants/categorias_residuos.dart';
import 'package:app_zeladoria_feira/models/ocorrencia_model.dart';
import 'package:app_zeladoria_feira/models/usuario_model.dart';
import 'package:app_zeladoria_feira/services/auth_service.dart';
import 'package:app_zeladoria_feira/services/ocorrencia_service.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    FlutterSecureStorage.setMockInitialValues(<String, String>{});
  });

  group('UsuarioModel e AuthService', () {
    test('UsuarioModel gera iniciais e serializa campos essenciais', () {
      final UsuarioModel usuario = UsuarioModel.fromJson(<String, dynamic>{
        'id_usuario': 5,
        'nome': 'Ana Paula Souza',
        'email': 'ana@feira.br',
      });

      expect(usuario.idUsuario, 5);
      expect(usuario.iniciais, 'AS');
      expect(usuario.toJson()['email'], 'ana@feira.br');
    });

    test('AuthService realiza login, persiste sessao e faz logout', () async {
      final MockClient mockClient = MockClient((http.Request request) async {
        if (request.url.path == '/auth/login') {
          return http.Response.bytes(
            utf8.encode(
              jsonEncode(<String, dynamic>{
                'access_token': 'jwt_teste_123',
                'token_type': 'bearer',
                'usuario': <String, dynamic>{
                  'id_usuario': 8,
                  'nome': 'Carlos Santana',
                  'email': 'carlos@email.com',
                },
              }),
            ),
            200,
          );
        }
        return http.Response.bytes(utf8.encode('{}'), 200);
      });

      final AuthService authService = AuthService(client: mockClient);
      await authService.login(email: 'carlos@email.com', senha: '123456');

      expect(authService.isLoggedIn, isTrue);
      expect(authService.token, 'jwt_teste_123');
      expect(authService.usuario?.nome, 'Carlos Santana');

      final AuthService restaurado = AuthService(client: mockClient);
      await restaurado.carregarSessao(validarNoServidor: false);
      expect(restaurado.isLoggedIn, isTrue);
      expect(restaurado.token, 'jwt_teste_123');

      await restaurado.logout();
      expect(restaurado.isLoggedIn, isFalse);
      expect(restaurado.token, isNull);
    });
  });

  group('OcorrenciaModel', () {
    test('interpreta meu_voto e suporta copyWith', () {
      final OcorrenciaModel model = OcorrenciaModel.fromJson(<String, dynamic>{
        'id_ocorrencia': 12,
        'latitude': -12.2564,
        'longitude': -38.9560,
        'categoria_residuo': 'BIOLOGICO',
        'descricao': 'Descarte próximo à praça',
        'data_hora_registro': '28/11/2026 18:48',
        'status_coleta': 'PENDENTE',
        'fotos': <dynamic>[
          'https://tcc-residuos-feira.s3.us-east-2.amazonaws.com/denuncias/exemplo.jpg',
        ],
        'meu_voto': null,
      });

      expect(model.meuVoto, isNull);
      final OcorrenciaModel votada = model.copyWith(meuVoto: 'COLETADO');
      expect(votada.meuVoto, 'COLETADO');
      expect(votada.copyWith(limparMeuVoto: true).meuVoto, isNull);
    });
  });

  group('CategoriasResiduos', () {
    test('marca BIOLOGICO e ELETRONICO como altoRisco', () {
      expect(CategoriasResiduos.todas, hasLength(5));
      expect(CategoriasResiduos.biologico.altoRisco, isTrue);
      expect(CategoriasResiduos.eletronico.altoRisco, isTrue);
      expect(CategoriasResiduos.entulho.altoRisco, isFalse);
      expect(CategoriasResiduos.sucata.altoRisco, isFalse);
      expect(CategoriasResiduos.organico.altoRisco, isFalse);
    });
  });

  group('OcorrenciaService', () {
    test('listarMinhasOcorrencias envia Bearer token e decodifica UTF-8', () async {
      final MockClient mockClient = MockClient((http.Request request) async {
        expect(request.url.path, '/ocorrencias/minhas');
        expect(request.headers['Authorization'], 'Bearer token_abc');
        return http.Response.bytes(
          utf8.encode(
            jsonEncode(<Map<String, dynamic>>[
              <String, dynamic>{
                'id_ocorrencia': 3,
                'latitude': -12.2564,
                'longitude': -38.9560,
                'categoria_residuo': 'ORGANICO',
                'descricao': 'Acúmulo orgânico na calçada',
                'data_hora_registro': '28/11/2026 18:48',
                'status_coleta': 'RECOLHIDO',
                'fotos': <String>[],
                'meu_voto': 'COLETADO',
              },
            ]),
          ),
          200,
        );
      });

      final OcorrenciaService service = OcorrenciaService(client: mockClient);
      final List<OcorrenciaModel> lista = await service.listarMinhasOcorrencias(
        'token_abc',
      );

      expect(lista, hasLength(1));
      expect(lista.first.meuVoto, 'COLETADO');
      expect(lista.first.descricao, 'Acúmulo orgânico na calçada');
    });

    test('criarOcorrencia envia Authorization e campos multipart', () async {
      final Directory tempDir = await Directory.systemTemp.createTemp(
        'ecomapeia_test_',
      );
      final File tempFoto = File('${tempDir.path}/foto.jpg');
      await tempFoto.writeAsBytes(<int>[0xFF, 0xD8, 0xFF, 0xD9]);

      try {
        late String multipartBody;
        String? authHeader;
        final MockClient mockClient = MockClient.streaming((
          http.BaseRequest request,
          http.ByteStream bodyStream,
        ) async {
          authHeader = request.headers['Authorization'];
          final List<int> bodyBytes = await bodyStream.toBytes();
          multipartBody = utf8.decode(bodyBytes, allowMalformed: true);

          final List<int> responseBytes = utf8.encode(
            jsonEncode(<String, dynamic>{
              'mensagem': 'Ocorrência registrada com sucesso',
              'id_ocorrencia': 42,
              'url_foto': 'https://example.com/foto.jpg',
            }),
          );
          return http.StreamedResponse(
            Stream<List<int>>.value(responseBytes),
            200,
          );
        });

        final OcorrenciaService service = OcorrenciaService(client: mockClient);
        final CriacaoOcorrenciaResponse resposta = await service
            .criarOcorrencia(
              latitude: -12.2564,
              longitude: -38.9560,
              categoriaResiduo: 'ELETRONICO',
              descricao: '   ',
              fotoPath: tempFoto.path,
              token: 'jwt_token_envio',
            );

        expect(authHeader, 'Bearer jwt_token_envio');
        expect(resposta.idOcorrencia, 42);
        expect(multipartBody, contains(OcorrenciaService.descricaoPadrao));
      } finally {
        await tempDir.delete(recursive: true);
      }
    });

    test('enviarValidacao trata sucesso 200 e conflito 409', () async {
      int chamada = 0;
      final MockClient mockClient = MockClient((http.Request request) async {
        chamada++;
        expect(request.url.path, '/ocorrencias/15/validacao');
        expect(request.headers['Authorization'], 'Bearer token_val');
        if (chamada == 1) {
          final Map<String, dynamic> body =
              jsonDecode(request.body) as Map<String, dynamic>;
          expect(body['lixo_presente'], isFalse);
          return http.Response.bytes(
            utf8.encode(
              jsonEncode(<String, dynamic>{
                'mensagem': 'Validação registrada com sucesso!',
                'meu_voto': 'COLETADO',
              }),
            ),
            200,
          );
        }
        return http.Response.bytes(
          utf8.encode(
            jsonEncode(<String, dynamic>{
              'detail': 'Você já votou nesta ocorrência.',
            }),
          ),
          409,
        );
      });

      final OcorrenciaService service = OcorrenciaService(client: mockClient);
      final ValidacaoOcorrenciaResponse ok = await service.enviarValidacao(
        idOcorrencia: 15,
        lixoPresente: false,
        token: 'token_val',
      );
      expect(ok.meuVoto, 'COLETADO');

      expect(
        () => service.enviarValidacao(
          idOcorrencia: 15,
          lixoPresente: true,
          token: 'token_val',
        ),
        throwsA(
          isA<OcorrenciaApiException>().having(
            (OcorrenciaApiException e) => e.isConflito,
            'isConflito',
            isTrue,
          ),
        ),
      );
    });
  });
}
