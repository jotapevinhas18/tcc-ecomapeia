import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:app_zeladoria_feira/services/onboarding_service.dart';

void main() {
  test('retorna false quando onboarding ainda nao foi visualizado', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    const OnboardingService service = OnboardingService();

    expect(await service.jaVisualizou(), isFalse);
  });

  test('marca onboarding como visualizado e persiste true', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    const OnboardingService service = OnboardingService();

    await service.marcarComoVisualizado();

    expect(await service.jaVisualizou(), isTrue);
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool(OnboardingService.chaveOnboardingVisto), isTrue);
  });
}
