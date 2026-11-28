import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:app_zeladoria_feira/constants/categorias_residuos.dart';
import 'package:app_zeladoria_feira/models/ocorrencia_model.dart';
import 'package:app_zeladoria_feira/services/ocorrencia_service.dart';

void main() {
  group('OcorrenciaModel.fromJson', () {
    test('interpreta JSON completo preservando acentos e lista de fotos', () {
      final OcorrenciaModel model = OcorrenciaModel.fromJson(<String, dynamic>{
        'id_ocorrencia': 12,
        'latitude': -12.2564,
        'longitude': -38.9560,
        'categoria_residuo': 'ENTULHO',
        'descricao': 'Acúmulo próximo à praça central',
        'data_hora_registro': '28/11/2026 18:48',
        'status_coleta': 'PENDENTE',
        'fotos': <dynamic>[
          'https://tcc-residuos-feira.s3.us-east-2.amazonaws.com/denuncias/exemplo.jpg',
        ],
      });

      expect(model.idOcorrencia, 12);
      expect(model.latitude, -12.2564);
      expect(model.longitude, -38.9560);
      expect(model.categoriaResiduo, 'ENTULHO');
      expect(model.descricao, 'Acúmulo próximo à praça central');
      expect(model.dataHoraRegistro, '28/11/2026 18:48');
      expect(model.statusColeta, 'PENDENTE');
      expect(model.fotos, hasLength(1));
    });

    test('trata valores nulos ou malformados com segurança', () {
      final OcorrenciaModel model = OcorrenciaModel.fromJson(<String, dynamic>{
        'id_ocorrencia': null,
        'latitude': '-12.2600',
        'longitude': null,
        'categoria_residuo': null,
        'descricao': null,
        'data_hora_registro': null,
        'status_coleta': '',
        'fotos': <dynamic>[null, '', '  '],
      });

      expect(model.idOcorrencia, 0);
      expect(model.latitude, -12.26);
      expect(model.longitude, 0.0);
      expect(model.categoriaResiduo, '');
      expect(model.descricao, 'Sem descrição informada.');
      expect(model.statusColeta, 'PENDENTE');
      expect(model.fotos, isEmpty);
    });
  });

  group('CategoriasResiduos', () {
    test('contém exatamente as 5 categorias exigidas pela ABNT NBR 10.004', () {
      expect(CategoriasResiduos.todas, hasLength(5));
      expect(
        CategoriasResiduos.todas.map((CategoriaResiduo c) => c.codigo).toList(),
        <String>[
          'BIOLOGICO',
          'ENTULHO',
          'SUCATA',
          'ELETRONICO',
          'ORGANICO',
        ],
      );
    });
  });

  group('OcorrenciaService', () {
    test('listarOcorrencias decodifica UTF-8 corretamente', () async {
      final MockClient mockClient = MockClient((http.Request request) async {
        expect(request.method, 'GET');
        expect(request.url.path, '/ocorrencias');

        final List<int> bytesUtf8 = utf8.encode(
          jsonEncode(<Map<String, dynamic>>[
            <String, dynamic>{
              'id_ocorrencia': 1,
              'latitude': -12.2564,
              'longitude': -38.9560,
              'categoria_residuo': 'ORGANICO',
              'descricao': 'Descarte orgânico com odor na esquina',
              'data_hora_registro': '28/11/2026 18:48',
              'status_coleta': 'PENDENTE',
              'fotos': <String>[],
            },
          ]),
        );

        return http.Response.bytes(bytesUtf8, 200);
      });

      final OcorrenciaService service = OcorrenciaService(client: mockClient);
      final List<OcorrenciaModel> resultado = await service.listarOcorrencias();

      expect(resultado, hasLength(1));
      expect(resultado.first.descricao, 'Descarte orgânico com odor na esquina');
    });

    test('criarOcorrencia envia campos obrigatórios e descrição padrão quando vazia', () async {
      final Directory tempDir = await Directory.systemTemp.createTemp(
        'ecomapeia_test_',
      );
      final File tempFoto = File('${tempDir.path}/foto.jpg');
      await tempFoto.writeAsBytes(<int>[0xFF, 0xD8, 0xFF, 0xD9]);

      try {
        late String multipartBody;
        final MockClient mockClient = MockClient.streaming((
          http.BaseRequest request,
          http.ByteStream bodyStream,
        ) async {
          expect(request.method, 'POST');
          expect(request.url.path, '/ocorrencias');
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
            );

        expect(resposta.idOcorrencia, 42);
        expect(resposta.urlFoto, 'https://example.com/foto.jpg');
        expect(multipartBody, contains('name="latitude"'));
        expect(multipartBody, contains('-12.2564'));
        expect(multipartBody, contains('name="longitude"'));
        expect(multipartBody, contains('-38.956'));
        expect(multipartBody, contains('name="categoria_residuo"'));
        expect(multipartBody, contains('ELETRONICO'));
        expect(multipartBody, contains('name="descricao"'));
        expect(multipartBody, contains(OcorrenciaService.descricaoPadrao));
        expect(multipartBody, contains('name="foto"'));
      } finally {
        await tempDir.delete(recursive: true);
      }
    });
  });
}
