---
tags:
  - ecomapeia
  - arquitetura
  - flutter
  - lib
setor: arquitetura-flutter
atualizado_em: 2026-12-05
---

# Arquitetura Modular (`lib/`)

Voltar ao índice: [[00 - EcoMapeia (MOC)]]

---

## Mapa de Diretórios e Arquivos

```text
app_zeladoria_feira/
├── android/app/src/main/AndroidManifest.xml   # Permissões + cleartext HTTP + queries tel/mailto
├── lib/
│   ├── main.dart                              # EcoMapeiaApp, Material 3 (#1B5E20)
│   ├── config/
│   │   └── api_config.dart                    # Endpoints /auth/*, /ocorrencias/* e /validacao
│   ├── constants/
│   │   └── categorias_residuos.dart           # Mapeamento ABNT NBR 10.004 + dados educativos + altoRisco
│   ├── models/
│   │   ├── usuario_model.dart                 # UsuarioModel (idUsuario, nome, email, iniciais)
│   │   └── ocorrencia_model.dart              # OcorrenciaModel (meuVoto, copyWith) + respostas
│   ├── services/
│   │   ├── auth_service.dart                  # ChangeNotifier + FlutterSecureStorage + JWT
│   │   └── ocorrencia_service.dart            # GET/POST autenticados + validacao + 401/409
│   ├── utils/
│   │   └── seguranca_validators.dart          # Validadores AppSec, anti-Fake GPS, upload <= 5 MB e sanitização
│   ├── screens/
│   │   ├── mapa_principal_screen.dart         # Mapa OSM + Drawer + barreira inteligente
│   │   ├── auth_screen.dart                   # Entrar / Criar Conta (LGPD enxuto)
│   │   ├── conta_screen.dart                  # Perfil + Minhas Denúncias (RefreshIndicator)
│   │   ├── ajuda_screen.dart                  # Guia educativo Saúde Única + NBR 10.004
│   │   └── contatos_screen.dart               # Canais oficiais (156, SESP, SMS, PEVs) + suporte
│   └── widgets/
│       ├── app_drawer.dart                    # Menu lateral (Modo Visitante vs Logado)
│       ├── detalhes_ocorrencia_sheet.dart     # Detalhes + Alerta NBR + Validação sem viés
│       └── nova_denuncia_sheet.dart           # Confirmação de denúncia com token JWT
└── test/
    ├── ocorrencia_service_test.dart           # Testes unitários de modelos e serviços
    ├── widget_test.dart                       # Testes de interface, Drawer, Auth e Validação
    └── security_test.dart                     # Suíte dedicada AppSec / OWASP MASVS
```

---

## Notas Relacionadas
- [[Modelos e Configuracao]]
- [[Camada de Servico HTTP]]
- [[Autenticacao, Drawer e Telas Complementares]]
