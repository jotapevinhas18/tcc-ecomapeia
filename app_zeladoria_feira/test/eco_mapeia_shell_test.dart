import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:app_zeladoria_feira/screens/eco_mapeia_shell_screen.dart';
import 'package:app_zeladoria_feira/screens/tabs/configuracoes_tab.dart';
import 'package:app_zeladoria_feira/services/auth_service.dart';
import 'package:app_zeladoria_feira/services/configuracoes_service.dart';
import 'package:app_zeladoria_feira/services/ocorrencia_service.dart';

MockClient _criarMockApi() {
  final List<Map<String, dynamic>> ocorrencias = <Map<String, dynamic>>[
    <String, dynamic>{
      'id_ocorrencia': 1,
      'latitude': -12.2564,
      'longitude': -38.9560,
      'categoria_residuo': 'BIOLOGICO',
      'descricao': 'Av. Getúlio Vargas, Feira de Santana - BA',
      'data_hora_registro': '12/12/2025 • 15:30',
      'status_coleta': 'PENDENTE',
      'fotos': <String>[],
      'meu_voto': null,
    },
    <String, dynamic>{
      'id_ocorrencia': 2,
      'latitude': -12.2600,
      'longitude': -38.9600,
      'categoria_residuo': 'ENTULHO',
      'descricao': 'Rua Marechal Deodoro, Feira de Santana - BA',
      'data_hora_registro': '10/12/2025 • 11:20',
      'status_coleta': 'RECOLHIDO',
      'fotos': <String>[],
      'meu_voto': 'COLETADO',
    },
  ];

  return MockClient((http.Request request) async {
    return http.Response.bytes(utf8.encode(jsonEncode(ocorrencias)), 200);
  });
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    FlutterSecureStorage.setMockInitialValues(<String, String>{});
  });

  testWidgets(
    'navega pelas 4 abas (Inicio, Mapa, Historico e Configuracoes) e preserva funcionalidades reais',
    (WidgetTester tester) async {
      final MockClient mock = _criarMockApi();
      final OcorrenciaService ocorrenciaService = OcorrenciaService(
        client: mock,
      );
      final AuthService authService = AuthService(client: mock);

      await tester.pumpWidget(
        MaterialApp(
          home: EcoMapeiaShellScreen(
            ocorrenciaService: ocorrenciaService,
            authService: authService,
            validarSessaoNoServidor: false,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Aba 1: Início
      expect(find.text('Juntos por uma cidade mais verde!'), findsOneWidget);
      expect(find.text('Registrar Ocorrência'), findsOneWidget);
      expect(find.text('Saúde Única'), findsOneWidget);
      expect(find.text('Início'), findsOneWidget);
      expect(find.text('Mapa'), findsOneWidget);
      expect(find.text('Histórico'), findsOneWidget);
      expect(find.text('Configurações'), findsOneWidget);

      // Aba 2: Mapa
      await tester.tap(find.text('Mapa'));
      await tester.pumpAndSettle();
      expect(find.text('Mapa de Ocorrências'), findsOneWidget);
      expect(find.text('Buscar no mapa...'), findsOneWidget);
      expect(find.text('Perigoso'), findsOneWidget);
      expect(find.text('Entulho'), findsOneWidget);

      // Aba 3: Histórico
      await tester.tap(find.text('Histórico'));
      await tester.pumpAndSettle();
      expect(find.text('Todas'), findsOneWidget);
      expect(find.text('Minhas'), findsOneWidget);
      expect(find.text('Validadas'), findsOneWidget);
      expect(
        find.text('Av. Getúlio Vargas, Feira de Santana - BA'),
        findsOneWidget,
      );

      // Modo visitante na aba Minhas mostra convite de login
      await tester.tap(find.text('Minhas'));
      await tester.pumpAndSettle();
      expect(find.text('Acompanhe suas denúncias'), findsOneWidget);

      // Aba Validadas exibe apenas validada/resolvida
      await tester.tap(find.text('Validadas'));
      await tester.pumpAndSettle();
      expect(
        find.text('Rua Marechal Deodoro, Feira de Santana - BA'),
        findsOneWidget,
      );
      expect(
        find.text('Av. Getúlio Vargas, Feira de Santana - BA'),
        findsNothing,
      );

      // Aba 4: Configurações
      await tester.tap(find.text('Configurações'));
      await tester.pumpAndSettle();
      expect(find.text('Personalize sua experiência'), findsOneWidget);
      expect(find.text('Modo Visitante'), findsOneWidget);
      expect(find.text('Privacidade e Segurança'), findsOneWidget);
      expect(find.text('Sobre o EcoMapeia'), findsOneWidget);

      // Persiste alteração de switch de Notificações
      await tester.tap(find.byType(Switch).first);
      await tester.pumpAndSettle();
      const ConfiguracoesService configService = ConfiguracoesService();
      final PreferenciasUsuario prefs = await configService.carregar();
      expect(prefs.notificacoesAtivas, isFalse);

      // Abre tela Sobre o EcoMapeia e volta às Configurações
      await tester.ensureVisible(find.text('Sobre o EcoMapeia'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sobre o EcoMapeia'));
      await tester.pumpAndSettle();
      expect(find.text('Bem-vindo ao EcoMapeia!'), findsOneWidget);
      await tester.tap(find.text('Fechar'));
      await tester.pumpAndSettle();
      expect(find.text('Sobre o EcoMapeia'), findsOneWidget);
      expect(find.text('Bem-vindo ao EcoMapeia!'), findsNothing);
    },
  );

  testWidgets(
    'renderiza sem overflow em 320x568 e em Chrome desktop 1280x800 preservando aba ativa ao redimensionar',
    (WidgetTester tester) async {
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final MockClient mock = _criarMockApi();
      final OcorrenciaService ocorrenciaService = OcorrenciaService(
        client: mock,
      );
      final AuthService authService = AuthService(client: mock);

      tester.view.physicalSize = const Size(320, 568);
      await tester.pumpWidget(
        MaterialApp(
          home: EcoMapeiaShellScreen(
            ocorrenciaService: ocorrenciaService,
            authService: authService,
            validarSessaoNoServidor: false,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Configurações'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Personalize sua experiência'), findsOneWidget);

      // Redimensionar para desktop mantendo aba Configurações ativa
      tester.view.physicalSize = const Size(1280, 800);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Personalize sua experiência'), findsOneWidget);
    },
  );

  testWidgets(
    'modais de notificacoes (5 itens), privacidade LGPD e Historico nao geram overflow em 320x568 com fonte 1.5x',
    (WidgetTester tester) async {
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      tester.view.physicalSize = const Size(320, 568);

      final List<Map<String, dynamic>> cincoItens = List<Map<String, dynamic>>.generate(
        5,
        (int i) => <String, dynamic>{
          'id_ocorrencia': i + 1,
          'latitude': -12.2564 + i * 0.001,
          'longitude': -38.9560,
          'categoria_residuo': i.isEven ? 'ELETRONICO' : 'ENTULHO',
          'descricao': 'Foco de descarte irregular número ${i + 1} em avenida central',
          'data_hora_registro': '12/12/2025 • 15:3$i',
          'status_coleta': i == 0 ? 'EM_ANALISE' : 'PENDENTE',
          'fotos': <String>[],
        },
      );
      final MockClient mock = MockClient((http.Request request) async {
        return http.Response.bytes(utf8.encode(jsonEncode(cincoItens)), 200);
      });

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(
            size: Size(320, 568),
            textScaler: TextScaler.linear(1.5),
          ),
          child: MaterialApp(
            home: EcoMapeiaShellScreen(
              ocorrenciaService: OcorrenciaService(client: mock),
              authService: AuthService(client: mock),
              validarSessaoNoServidor: false,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      // Abre painel de notificações com 5 itens
      await tester.tap(find.bySemanticsLabel('Notificações e alertas').first);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Alertas e Ocorrências Recentes'), findsOneWidget);
      Navigator.of(tester.element(find.text('Alertas e Ocorrências Recentes'))).pop();
      await tester.pumpAndSettle();

      // Abre aba Histórico sob 320x568 + 1.5x
      await tester.tap(find.text('Histórico'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      // Abre aba Configurações e modal Privacidade LGPD sob 320x568 + 1.5x
      await tester.tap(find.text('Configurações'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Privacidade e Segurança'),
        180,
        scrollable: find.descendant(
          of: find.byType(ConfiguracoesTab),
          matching: find.byType(Scrollable),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Privacidade e Segurança'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Privacidade e Segurança (LGPD)'), findsOneWidget);
    },
  );

  testWidgets(
    'toque duplo em Registrar Ocorrencia visitante abre apenas uma AuthScreen e busca no Mapa funciona',
    (WidgetTester tester) async {
      final MockClient mock = _criarMockApi();
      await tester.pumpWidget(
        MaterialApp(
          home: EcoMapeiaShellScreen(
            ocorrenciaService: OcorrenciaService(client: mock),
            authService: AuthService(client: mock),
            validarSessaoNoServidor: false,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Toque duplo rápido em Registrar Ocorrência no Início
      final Finder ctaInicio = find.text('Registrar Ocorrência').first;
      await tester.tap(ctaInicio);
      await tester.tap(ctaInicio, warnIfMissed: false);
      await tester.pumpAndSettle();

      expect(find.text('Acesso Cidadão'), findsOneWidget);
      // Um único pop deve retornar diretamente ao Shell (prova que não empilhou 2 AuthScreens)
      Navigator.of(tester.element(find.text('Acesso Cidadão'))).pop();
      await tester.pumpAndSettle();
      expect(find.text('Juntos por uma cidade mais verde!'), findsOneWidget);

      // Busca e filtro na aba Mapa
      await tester.tap(find.text('Mapa'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Entulho');
      await tester.pumpAndSettle();
      expect(find.text('Entulho'), findsWidgets);
    },
  );
}
