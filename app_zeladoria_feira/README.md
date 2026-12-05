# EcoMapeia 1.0 — Aplicativo Móvel (Flutter)

Módulo mobile em **Flutter (Dart)** do projeto **EcoMapeia**, voltado ao mapeamento colaborativo, educação ambiental e validação comunitária de focos de descarte irregular de resíduos sólidos em ambientes urbanos.

Para a visão arquitetural completa, estrutura do repositório e diretrizes de segurança, consulte o [README principal na raiz do projeto](../README.md).

## Estrutura de Código (`lib/`)

- `config/api_config.dart` — Configuração centralizada de endpoints e *timeout* HTTP.
- `constants/categorias_residuos.dart` — Categorias da ABNT NBR 10.004, cores, ícones e conteúdo educativo.
- `models/` — Modelos imutáveis (`OcorrenciaModel`, `UsuarioModel`) com parsing defensivo.
- `services/` — `AuthService` (`FlutterSecureStorage`) e `OcorrenciaService` (JWT Bearer, `MultipartRequest`, tratamento `401`/`409`).
- `utils/seguranca_validators.dart` — Validação de entrada, bloqueio de *Fake GPS*, limites de upload (`<= 5 MB`) e sanitização.
- `screens/` — `MapaPrincipalScreen`, `AuthScreen`, `ContaScreen`, `AjudaScreen` e `ContatosScreen`.
- `widgets/` — `AppDrawer`, `NovaDenunciaSheet` e `DetalhesOcorrenciaSheet`.

## Comandos Rápidos

```bash
flutter pub get
flutter analyze
flutter test
flutter build apk --release --build-name=1.0 --build-number=1
```
