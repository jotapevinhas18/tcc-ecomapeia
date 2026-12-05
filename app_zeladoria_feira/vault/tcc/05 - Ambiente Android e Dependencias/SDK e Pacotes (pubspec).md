---
tags:
  - ecomapeia
  - flutter
  - dart
  - pubspec
  - dependencias
setor: ambiente-e-dependencias
arquivo_fonte: app_zeladoria_feira/pubspec.yaml
atualizado_em: 2026-12-05
---

# SDK e Pacotes (`pubspec.yaml`)

Voltar ao índice: [[00 - EcoMapeia (MOC)]]

---

## Ambiente Instalado na Máquina

| Ferramenta | Versão Verificada | Localização |
| :--- | :--- | :--- |
| **Flutter SDK** | `3.50.1` (`channel stable`) | `C:\Users\Ender\develop\flutter\bin\flutter.bat` |
| **Dart SDK** | `3.14.0` (bundled no Flutter) | Também há Dart `3.13.7` via WinGet no `PATH` |
| **DevTools** | `2.61.0` | Bundled no Flutter SDK |

> [!tip] `flutter` fora do `PATH` do sistema
> Nesta estação Windows, `dart` estava no `PATH`, mas `flutter` não estava listado nas variáveis de ambiente. Por isso os comandos no terminal podem usar o caminho completo `C:\Users\Ender\develop\flutter\bin\flutter.bat` (ou adicionar `C:\Users\Ender\develop\flutter\bin` ao `PATH` do usuário).

---

## Dependências (`pubspec.yaml`)

| Pacote | Restrição | Papel no EcoMapeia |
| :--- | :--- | :--- |
| `flutter` | `sdk: flutter` | Framework base |
| `material_ui` | `^1.1.0` | Biblioteca Material 3 oficial no Flutter `3.50.1` |
| `cupertino_icons` | `^1.0.8` | Ícones padrão do template |
| `flutter_map` | `^8.3.2` | Renderização de mapa OpenStreetMap e camadas de marcadores |
| `latlong2` | `^0.10.1` | Tipo geográfico `LatLng` |
| `geolocator` | `^14.1.2` | Verificação de serviço GPS, permissões e `getCurrentPosition` |
| `image_picker` | `^1.2.4` | Captura de imagem via câmera nativa (`ImageSource.camera`) |
| `http` | `^1.6.0` | `Client`, `MultipartRequest`, `MultipartFile`, `MediaType` e `MockClient` |
| `flutter_secure_storage` | `^11.2.0` | Armazenamento criptografado da sessão JWT no Android Keystore (AES-GCM) |
| `shared_preferences` | `^2.5.6` | Mantido para expurgo automático de chaves legadas em texto puro |
| `url_launcher` | `^6.3.3` | Abertura segura de discador telefônico (`tel:`) e cliente de e-mail (`mailto:`) |

### `dev_dependencies`
- `flutter_test` (`sdk: flutter`)
- `flutter_lints` (`^6.0.0`)

---

## Particularidades do Flutter `3.50.1`

1. **`package:material_ui/material_ui.dart`**: após `v3.47.0-0.0.pre`, `package:flutter/material.dart` está marcado como `@Deprecated`. Todo o código do projeto importa `package:material_ui/material_ui.dart` para manter zero avisos no `flutter analyze`.
2. **`Color.withValues(alpha: ...)`**: utilizado em vez de `withOpacity(...)` (depreciado) para transparências em overlays e seleção de cards.

---

## Notas Relacionadas
- [[Arquitetura Modular (lib)]]
- [[Configuracao Android e Permissoes]]
- [[Registro de Decisoes e Evolucao (Log)]]
