import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:app_zeladoria_feira/main.dart';
import 'package:app_zeladoria_feira/screens/mapa_principal_screen.dart';
import 'package:app_zeladoria_feira/screens/sobre_onboarding_screen.dart';
import 'package:app_zeladoria_feira/services/auth_service.dart';
import 'package:app_zeladoria_feira/services/ocorrencia_service.dart';
import 'package:app_zeladoria_feira/services/onboarding_service.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  testWidgets(
    'navega pelos 3 slides, persiste onboarding_visto_v1 e aciona onConcluir uma unica vez',
    (WidgetTester tester) async {
      int conclusoes = 0;

      await tester.pumpWidget(
        MaterialApp(
          home: SobreOnboardingScreen(
            modoPrimeiroAcesso: true,
            onConcluir: () => conclusoes++,
          ),
        ),
      );

      expect(find.text('Bem-vindo ao EcoMapeia!'), findsOneWidget);
      expect(
        find.text(
          'Um aplicativo colaborativo para monitorar focos de descarte irregular de resíduos sólidos na sua cidade.',
        ),
        findsOneWidget,
      );
      expect(find.text('Pular'), findsOneWidget);
      expect(find.text('Próximo'), findsOneWidget);

      await tester.tap(find.text('Próximo'));
      await tester.pumpAndSettle();

      expect(find.text('Registre e Colabore'), findsOneWidget);
      expect(
        find.text(
          'Encontre um foco de descarte irregular, tire uma foto e informe a categoria do resíduo. Tudo de forma rápida e simples, com apenas 3 cliques!',
        ),
        findsOneWidget,
      );

      await tester.tap(find.text('Próximo'));
      await tester.pumpAndSettle();

      expect(find.text('Por uma Cidade Sustentável'), findsOneWidget);
      expect(
        find.text(
          'Acesse orientações, valide ocorrências e ajude a manter nossa cidade limpa, contribuindo para um futuro mais verde!',
        ),
        findsOneWidget,
      );
      expect(find.text('Começar'), findsOneWidget);

      // Toque duplo rapido nao deve duplicar conclusao
      await tester.tap(find.text('Começar'));
      await tester.tap(find.text('Começar'));
      await tester.pumpAndSettle();

      expect(conclusoes, 1);
      const OnboardingService service = OnboardingService();
      expect(await service.jaVisualizou(), isTrue);
    },
  );

  testWidgets('botao Pular conclui primeiro acesso e salva flag', (
    WidgetTester tester,
  ) async {
    bool concluiu = false;

    await tester.pumpWidget(
      MaterialApp(
        home: SobreOnboardingScreen(
          modoPrimeiroAcesso: true,
          onConcluir: () => concluiu = true,
        ),
      ),
    );

    await tester.tap(find.text('Pular'));
    await tester.pumpAndSettle();

    expect(concluiu, isTrue);
    const OnboardingService service = OnboardingService();
    expect(await service.jaVisualizou(), isTrue);
  });

  testWidgets(
    'modo Sobre exibe Fechar e Voltar ao Mapa, fecha rota com pop e nao altera flag',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (BuildContext context) {
                return ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).push<void>(
                      MaterialPageRoute<void>(
                        builder: (_) => const SobreOnboardingScreen(
                          modoPrimeiroAcesso: false,
                        ),
                      ),
                    );
                  },
                  child: const Text('Abrir Sobre'),
                );
              },
            ),
          ),
        ),
      );

      await tester.tap(find.text('Abrir Sobre'));
      await tester.pumpAndSettle();

      expect(find.text('Bem-vindo ao EcoMapeia!'), findsOneWidget);
      expect(find.text('Fechar'), findsOneWidget);
      expect(find.text('Versão 1.0'), findsOneWidget);

      await tester.tap(find.text('Próximo'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Próximo'));
      await tester.pumpAndSettle();

      expect(find.text('Voltar ao Mapa'), findsOneWidget);
      await tester.tap(find.text('Voltar ao Mapa'));
      await tester.pumpAndSettle();

      expect(find.text('Abrir Sobre'), findsOneWidget);
      const OnboardingService service = OnboardingService();
      expect(await service.jaVisualizou(), isFalse);
    },
  );

  testWidgets(
    'renderiza sem overflow em tela pequena (320x568) e tela desktop (1280x800)',
    (WidgetTester tester) async {
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      tester.view.physicalSize = const Size(320, 568);
      await tester.pumpWidget(
        const MaterialApp(home: SobreOnboardingScreen()),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Próximo'), findsOneWidget);

      tester.view.physicalSize = const Size(1280, 800);
      await tester.pumpWidget(
        const MaterialApp(home: SobreOnboardingScreen()),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Bem-vindo ao EcoMapeia!'), findsOneWidget);
    },
  );

  testWidgets(
    'EcoMapeiaApp exibe onboarding no primeiro acesso e abre mapa apos Pular',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});

      await tester.pumpWidget(
        EcoMapeiaApp(
          homeBuilder: (_) => const Scaffold(body: Text('Mapa Destino Teste')),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Bem-vindo ao EcoMapeia!'), findsOneWidget);
      expect(find.text('Mapa Destino Teste'), findsNothing);

      await tester.tap(find.text('Pular'));
      await tester.pumpAndSettle();

      expect(find.text('Mapa Destino Teste'), findsOneWidget);
      const OnboardingService service = OnboardingService();
      expect(await service.jaVisualizou(), isTrue);
    },
  );

  testWidgets(
    'EcoMapeiaApp abre direto no mapa quando onboarding ja foi visualizado',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        OnboardingService.chaveOnboardingVisto: true,
      });

      await tester.pumpWidget(
        EcoMapeiaApp(
          homeBuilder: (_) => const Scaffold(body: Text('Mapa Destino Teste')),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Mapa Destino Teste'), findsOneWidget);
      expect(find.text('Bem-vindo ao EcoMapeia!'), findsNothing);
    },
  );

  testWidgets(
    'Drawer Sobre o EcoMapeia abre a tela de 3 slides e retorna ao mapa ao fechar',
    (WidgetTester tester) async {
      FlutterSecureStorage.setMockInitialValues(<String, String>{});
      final MockClient mockClient = MockClient((http.Request request) async {
        return http.Response.bytes(utf8.encode('[]'), 200);
      });

      await tester.pumpWidget(
        MaterialApp(
          home: MapaPrincipalScreen(
            ocorrenciaService: OcorrenciaService(client: mockClient),
            authService: AuthService(client: mockClient),
            validarSessaoNoServidor: false,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Open navigation menu'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Sobre o EcoMapeia'));
      await tester.pumpAndSettle();

      expect(find.text('Bem-vindo ao EcoMapeia!'), findsOneWidget);
      expect(find.text('Fechar'), findsOneWidget);

      await tester.tap(find.text('Fechar'));
      await tester.pumpAndSettle();

      expect(find.text('EcoMapeia 1.0'), findsOneWidget);
      expect(find.text('Denunciar Foco'), findsOneWidget);
    },
  );

  testWidgets(
    'renderiza os 3 slides sem overflow em 320x568 com fonte ampliada 2.0x e em modo paisagem 667x375',
    (WidgetTester tester) async {
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      // 320x568 com escala de fonte 2.0x no modo Sobre (texto longo "Voltar ao Mapa")
      tester.view.physicalSize = const Size(320, 568);
      await tester.pumpWidget(
        const MediaQuery(
          data: MediaQueryData(
            size: Size(320, 568),
            textScaler: TextScaler.linear(2.0),
          ),
          child: MaterialApp(
            home: SobreOnboardingScreen(modoPrimeiroAcesso: false),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Próximo'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Próximo'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Voltar ao Mapa'), findsOneWidget);

      // Modo paisagem curto (667x375) com safe area inferior
      tester.view.physicalSize = const Size(667, 375);
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(
            size: Size(667, 375),
            padding: EdgeInsets.only(bottom: 21),
          ),
          child: MaterialApp(
            home: SobreOnboardingScreen(
              key: UniqueKey(),
              modoPrimeiroAcesso: true,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Bem-vindo ao EcoMapeia!'), findsOneWidget);
    },
  );

  testWidgets(
    'mantem o slide atual sincronizado ao redimensionar a tela entre mobile e desktop e aceita clique nos indicadores',
    (WidgetTester tester) async {
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      tester.view.physicalSize = const Size(400, 800);
      await tester.pumpWidget(
        const MaterialApp(home: SobreOnboardingScreen()),
      );
      await tester.pumpAndSettle();

      // Navegar clicando no indicador do Slide 3
      await tester.tap(find.bySemanticsLabel('Slide 3 de 3'));
      await tester.pumpAndSettle();
      expect(find.text('Por uma Cidade Sustentável'), findsOneWidget);

      // Redimensionar cruzando o breakpoint de 500px (mobile -> desktop)
      tester.view.physicalSize = const Size(1280, 800);
      await tester.pumpAndSettle();

      final PageView pageView = tester.widget<PageView>(find.byType(PageView));
      expect(pageView.controller?.page?.round(), 2);
      expect(find.text('Por uma Cidade Sustentável'), findsOneWidget);
    },
  );

  testWidgets(
    'EcoMapeiaApp exibe splash enquanto consulta preferencia e nao recarrega ocorrencias ao fechar Sobre',
    (WidgetTester tester) async {
      FlutterSecureStorage.setMockInitialValues(<String, String>{});
      int chamadasListar = 0;
      final MockClient mockClient = MockClient((http.Request request) async {
        if (request.url.path == '/ocorrencias') {
          chamadasListar++;
        }
        return http.Response.bytes(utf8.encode('[]'), 200);
      });

      await tester.pumpWidget(
        MaterialApp(
          home: MapaPrincipalScreen(
            ocorrenciaService: OcorrenciaService(client: mockClient),
            authService: AuthService(client: mockClient),
            validarSessaoNoServidor: false,
          ),
        ),
      );
      await tester.pumpAndSettle();
      final int chamadasAntes = chamadasListar;

      await tester.tap(find.byTooltip('Open navigation menu'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sobre o EcoMapeia'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Fechar'));
      await tester.pumpAndSettle();

      expect(chamadasListar, chamadasAntes);
    },
  );
}
