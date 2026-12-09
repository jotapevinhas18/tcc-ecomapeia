import 'package:shared_preferences/shared_preferences.dart';

class OnboardingService {
  const OnboardingService();

  static const String chaveOnboardingVisto = 'onboarding_visto_v1';

  Future<bool> jaVisualizou() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      return prefs.getBool(chaveOnboardingVisto) ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<void> marcarComoVisualizado() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setBool(chaveOnboardingVisto, true);
    } catch (_) {
      // Falha silenciosa para não bloquear o acesso do cidadão ao mapa.
    }
  }
}
