import 'package:material_ui/material_ui.dart';

import 'screens/mapa_principal_screen.dart';

void main() {
  runApp(const EcoMapeiaApp());
}

/// Aplicativo móvel EcoMapeia - Zeladoria Urbana (Feira de Santana).
class EcoMapeiaApp extends StatelessWidget {
  const EcoMapeiaApp({super.key});

  static const Color _corPrimaria = Color(0xFF1B5E20);

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = ColorScheme.fromSeed(
      seedColor: _corPrimaria,
      primary: _corPrimaria,
    );

    return MaterialApp(
      title: 'EcoMapeia • Feira de Santana',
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
      home: const MapaPrincipalScreen(),
    );
  }
}
