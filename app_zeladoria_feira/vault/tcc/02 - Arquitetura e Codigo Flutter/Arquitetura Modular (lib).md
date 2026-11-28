---
tags:
  - ecomapeia
  - arquitetura
  - flutter
  - lib
setor: arquitetura-flutter
atualizado_em: 2026-11-28
---

# Arquitetura Modular (`lib/`)

Voltar ao índice: [[00 - EcoMapeia (MOC)]]

O projeto segue uma separação modular limpa dentro de `app_zeladoria_feira/lib/`, isolando configurações de rede, constantes de domínio, modelos de serialização, serviço HTTP, tela principal e modais reutilizáveis.

---

## Mapa de Diretórios e Arquivos

```text
app_zeladoria_feira/
├── android/app/src/main/AndroidManifest.xml   # Permissões Android + HTTP cleartext
├── lib/
│   ├── main.dart                              # EcoMapeiaApp, Material 3 (#1B5E20)
│   ├── config/
│   │   └── api_config.dart                    # baseUrl e timeout padrão (20s)
│   ├── constants/
│   │   └── categorias_residuos.dart           # Mapeamento ABNT NBR 10.004
│   ├── models/
│   │   └── ocorrencia_model.dart              # OcorrenciaModel + CriacaoOcorrenciaResponse
│   ├── services/
│   │   └── ocorrencia_service.dart            # GET /ocorrencias e POST multipart
│   ├── screens/
│   │   └── mapa_principal_screen.dart         # Mapa OSM + GPS + FABs + Legenda
│   └── widgets/
│       ├── detalhes_ocorrencia_sheet.dart     # BottomSheet detalhes + galeria S3 + zoom
│       └── nova_denuncia_sheet.dart           # BottomSheet confirmação da denúncia
└── test/
    ├── ocorrencia_service_test.dart           # Testes de modelo, categorias e HTTP
    └── widget_test.dart                       # Testes de interface e fluxos de modal
```

---

## Responsabilidades e Dependências Entre Camadas

```mermaid
flowchart TD
    MAIN["main.dart\n(EcoMapeiaApp)"] --> MAP["MapaPrincipalScreen"]
    MAP --> DET["DetalhesOcorrenciaSheet"]
    MAP --> NOV["NovaDenunciaSheet"]
    MAP --> SVC["OcorrenciaService"]
    NOV --> SVC
    SVC --> CFG["ApiConfig"]
    SVC --> MOD["OcorrenciaModel / CriacaoOcorrenciaResponse"]
    MAP --> MOD
    DET --> MOD
    MAP --> CAT["CategoriasResiduos"]
    NOV --> CAT
    DET --> CAT
```

---

## Padrões Técnicos Adotados

- **Biblioteca UI Material 3 (`material_ui`)**: o projeto usa Flutter `3.50.1`, onde `package:flutter/material.dart` foi marcado como `@Deprecated` em favor de `package:material_ui/material_ui.dart`. Todos os widgets importam `package:material_ui/material_ui.dart`.
- **Tema global (`lib/main.dart`)**:
  - `useMaterial3: true`
  - `ColorScheme.fromSeed(seedColor: Color(0xFF1B5E20), primary: Color(0xFF1B5E20))`
  - `debugShowCheckedModeBanner: false`
- **Testabilidade sem complexidade extra**: `MapaPrincipalScreen` aceita um `OcorrenciaService?` opcional no construtor, gerenciando o ciclo de vida (`dispose()`) apenas quando instancia o serviço internamente (`_ownsService`). Da mesma forma, `NovaDenunciaSheet` aceita `capturarFotoOverride` opcional e `OcorrenciaService` aceita `http.Client?` injetável.

---

## Notas Relacionadas
- [[Modelos e Configuracao]]
- [[Camada de Servico HTTP]]
- [[SDK e Pacotes (pubspec)]]
