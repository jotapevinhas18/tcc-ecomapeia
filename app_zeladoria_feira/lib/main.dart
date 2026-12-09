import 'package:material_ui/material_ui.dart';

import 'screens/eco_mapeia_shell_screen.dart';
import 'screens/sobre_onboarding_screen.dart';
import 'services/onboarding_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const EcoMapeiaApp());
}

class EcoMapeiaApp extends StatelessWidget {
  const EcoMapeiaApp({
    super.key,
    this.onboardingService = const OnboardingService(),
    this.homeBuilder,
  });

  final OnboardingService onboardingService;
  final WidgetBuilder? homeBuilder;

  static const Color _corPrimaria = Color(0xFF1B5E20);

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = ColorScheme.fromSeed(
      seedColor: _corPrimaria,
      primary: _corPrimaria,
    );

    return MaterialApp(
      title: 'EcoMapeia 1.0',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: colorScheme,
        appBarTheme: const AppBarTheme(
          backgroundColor: _corPrimaria,
          foregroundColor: Colors.white,
          elevation: 2,
        ),
      ),
      home: _InicializadorEcoMapeia(
        onboardingService: onboardingService,
        homeBuilder: homeBuilder,
      ),
    );
  }
}

class _InicializadorEcoMapeia extends StatefulWidget {
  const _InicializadorEcoMapeia({
    required this.onboardingService,
    this.homeBuilder,
  });

  final OnboardingService onboardingService;
  final WidgetBuilder? homeBuilder;

  @override
  State<_InicializadorEcoMapeia> createState() =>
      _InicializadorEcoMapeiaState();
}

class _InicializadorEcoMapeiaState extends State<_InicializadorEcoMapeia> {
  bool? _onboardingVisto;

  @override
  void initState() {
    super.initState();
    _verificarPrimeiroAcesso();
  }

  Future<void> _verificarPrimeiroAcesso() async {
    final bool jaVisto = await widget.onboardingService.jaVisualizou();
    if (!mounted) return;
    setState(() {
      _onboardingVisto = jaVisto;
    });
  }

  @override
  Widget build(BuildContext context) {
    final bool? jaVisto = _onboardingVisto;

    if (jaVisto == null) {
      return Scaffold(
        backgroundColor: const Color(0xFFEAF7EC),
        body: Center(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Image.asset(
              'assets/icon/ecomapeia_logo.png',
              width: 84,
              height: 84,
              errorBuilder: (_, _, _) => const Icon(
                Icons.eco_rounded,
                size: 64,
                color: Color(0xFF1B5E20),
              ),
            ),
          ),
        ),
      );
    }

    if (!jaVisto) {
      return SobreOnboardingScreen(
        modoPrimeiroAcesso: true,
        onboardingService: widget.onboardingService,
        onConcluir: () {
          if (!mounted) return;
          setState(() {
            _onboardingVisto = true;
          });
        },
      );
    }

    return widget.homeBuilder?.call(context) ?? const EcoMapeiaShellScreen();
  }
}
