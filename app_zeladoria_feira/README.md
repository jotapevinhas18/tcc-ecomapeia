# EcoMapeia 1.0 — Aplicativo Móvel (Flutter)

Módulo mobile em **Flutter (Dart)** do projeto **EcoMapeia**, voltado ao mapeamento colaborativo, educação ambiental e validação comunitária de focos de descarte irregular de resíduos sólidos em ambientes urbanos.

Para a visão arquitetural completa, estrutura do repositório e diretrizes de segurança, consulte o [README principal na raiz do projeto](../README.md).

## Estrutura de Código (`lib/`)

- `main.dart` — Ponto de entrada e gate inicial de onboarding (`SobreOnboardingScreen` → `EcoMapeiaShellScreen`).
- `config/api_config.dart` — Configuração centralizada de endpoints e *timeout* HTTP.
- `constants/categorias_residuos.dart` — Categorias da ABNT NBR 10.004, nomes curtos, cores, ícones e conteúdo educativo.
- `models/` — Modelos imutáveis (`OcorrenciaModel`, `UsuarioModel`) com parsing defensivo.
- `services/` — `AuthService` (`FlutterSecureStorage`), `OcorrenciaService` (JWT Bearer, `MultipartRequest`, tratamento `401`/`409`), `OnboardingService` e `ConfiguracoesService` (`SharedPreferences`).
- `utils/seguranca_validators.dart` — Validação de entrada, bloqueio de *Fake GPS*, limites de upload (`<= 5 MB`) e sanitização.
- `screens/` — `EcoMapeiaShellScreen` (4 abas em `screens/tabs/`: Início, Mapa, Histórico e Configurações), `SobreOnboardingScreen`, `AuthScreen`, `ContaScreen`, `AjudaScreen`, `ContatosScreen` e `MapaPrincipalScreen` (legada).
- `widgets/` — `EcoHeaderCurvo` / `EcoMarcadorGota`, `NovaDenunciaSheet`, `DetalhesOcorrenciaSheet` e `AppDrawer`.

## Comandos Rápidos

```bash
flutter pub get
flutter analyze
flutter test
flutter build apk --release --build-name=1.0 --build-number=1
```
