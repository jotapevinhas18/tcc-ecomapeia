import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:app_zeladoria_feira/constants/categorias_residuos.dart';
import 'package:app_zeladoria_feira/services/configuracoes_service.dart';

void main() {
  test('carrega preferencias padrao true quando nao salvas', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    const ConfiguracoesService service = ConfiguracoesService();

    final PreferenciasUsuario prefs = await service.carregar();

    expect(prefs.notificacoesAtivas, isTrue);
    expect(prefs.usoLocalizacaoAtivo, isTrue);
  });

  test('persiste alteracoes de notificacoes e uso de localizacao', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    const ConfiguracoesService service = ConfiguracoesService();

    await service.salvarNotificacoes(false);
    await service.salvarUsoLocalizacao(false);

    final PreferenciasUsuario prefs = await service.carregar();
    expect(prefs.notificacoesAtivas, isFalse);
    expect(prefs.usoLocalizacaoAtivo, isFalse);
  });

  test('CategoriasResiduos expoe nomes curtos exatos dos modelos visuais', () {
    expect(CategoriasResiduos.biologico.nomeCurto, 'Perigoso');
    expect(CategoriasResiduos.entulho.nomeCurto, 'Entulho');
    expect(CategoriasResiduos.sucata.nomeCurto, 'Sucata');
    expect(CategoriasResiduos.eletronico.nomeCurto, 'Eletrônico');
    expect(CategoriasResiduos.organico.nomeCurto, 'Orgânico');
  });
}

