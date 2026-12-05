---
tags:
  - ecomapeia
  - tcc
  - moc
  - indice
setor: visao-geral
status: ativo
atualizado_em: 2026-12-05
---

# EcoMapeia — Segundo Cérebro do Projeto (MOC)

> [!info] Resumo Executivo
> **EcoMapeia 1.0** é um aplicativo móvel de Cidadania Digital (VGI) em **Flutter (Dart)** para mapeamento colaborativo, educação ambiental e validação comunitária sem viés de focos de descarte irregular de resíduos sólidos em **ambientes urbanos**, integrado à API REST na **AWS EC2** e imagens no **Amazon S3**.

---

## Mapa de Setores (Navegação)

### 1. Escopo e Domínio
- [[Regras de Escopo e Limites do MVP]] — Abertura livre sem barreira de login, regra anti-viés e privacidade LGPD.
- [[Classificacao Semiotica (ABNT NBR 10004)]] — As 5 categorias, alto risco sanitário, saúde ocupacional e cores/ícones.

### 2. Arquitetura e Código Flutter
- [[Arquitetura Modular (lib)]] — Estrutura completa dos módulos, telas, widgets e serviços em `lib/`.
- [[Modelos e Configuracao]] — `ApiConfig`, `UsuarioModel`, `OcorrenciaModel` (`meuVoto` + `copyWith`) e DTOs.
- [[Camada de Servico HTTP]] — `AuthService` (`FlutterSecureStorage`) e `OcorrenciaService` (JWT, `401`, `409`, validações AppSec).

### 3. Backend e Contrato de API
- [[Contrato da API REST (EC2)]] — Todos os 7 endpoints REST (`/auth/*`, `/ocorrencias/*` e `/validacao`).

### 4. Telas e Experiência do Usuário (UI/UX)
- [[Mapa Principal (MapaPrincipalScreen)]] — Mapa interativo aberto a visitantes, barreira inteligente e `AppDrawer`.
- [[Fluxo de Nova Denuncia (Regra dos 3 Cliques)]] — Autenticação sob demanda + GPS + câmera + envio JWT.
- [[Detalhes da Ocorrencia e Galeria S3]] — Faixa de alerta NBR 10.004 e validação comunitária individual sem viés.
- [[Autenticacao, Drawer e Telas Complementares]] — `AppDrawer`, `AuthScreen`, `ContaScreen`, `AjudaScreen` e `ContatosScreen`.

### 5. Ambiente Android e Dependências
- [[Configuracao Android e Permissoes]] — Permissões mínimas, `allowBackup="false"`, `usesCleartextTraffic` e `<queries>` (`tel`/`mailto`).
- [[SDK e Pacotes (pubspec)]] — Flutter `3.50.1`, `flutter_secure_storage`, `shared_preferences`, `url_launcher`, `flutter_map` e demais pacotes.

### 6. Qualidade, Testes e Operação
- [[Auditoria de Seguranca (OWASP MASVS)]] — Blindagem de sessão JWT, anti-Fake GPS, validação de upload `<= 5 MB` e pendências AWS.
- [[Testes Automatizados e Analise Estatica]] — Cobertura unitária, de widgets e AppSec (`security_test.dart`), zero comentários inline e `flutter analyze`.
- [[Runbook - Executar, Depurar e Validar no Celular]] — Execução via USB, geração de novo APK e troubleshooting.

### 7. Diário Técnico e TCC
- [[Registro de Decisoes e Evolucao (Log)]] — Histórico de evolução arquitetural e próximos passos.

---

## Visão Arquitetural Atualizada

```mermaid
flowchart LR
    U["Visitante / Cidadao Logado"] --> MAP["MapaPrincipalScreen\n+ AppDrawer"]
    MAP --> AUTH_UI["AuthScreen / ContaScreen"]
    MAP --> EDU_UI["AjudaScreen / ContatosScreen"]
    MAP --> SHEETS["NovaDenunciaSheet\nDetalhesOcorrenciaSheet"]
    AUTH_UI --> AUTH_SVC["AuthService\n(ChangeNotifier + FlutterSecureStorage)"]
    MAP --> AUTH_SVC
    SHEETS --> OCOR_SVC["OcorrenciaService\n(JWT Bearer + UTF-8)"]
    MAP --> OCOR_SVC
    AUTH_SVC <-->|"POST /auth/*, GET /auth/me"| EC2["API REST (AWS EC2)"]
    OCOR_SVC <-->|"GET/POST /ocorrencias + /validacao"| EC2
    EC2 --> S3["Amazon S3"]
```

---

## Status Atual do Projeto (`05/12/2026`)

| Item | Estado | Observação |
| :--- | :--- | :--- |
| Autenticação Sob Demanda & LGPD | Concluído | `AuthService` (`FlutterSecureStorage`) + `AuthScreen` enxuta |
| Auditoria AppSec (OWASP MASVS) | Concluído | `SegurancaValidators` + anti-Fake GPS + `allowBackup="false"` + `security_test.dart` |
| Menu Lateral & Telas Cidadãs | Concluído | `AppDrawer`, `ContaScreen`, `AjudaScreen`, `ContatosScreen` |
| Validação Comunitária Anti-Viés | Concluído | Confirmação individual (`meuVoto`), sem contadores públicos |
| Identidade Visual / Logo Temática | Concluído | Ícones `mipmap-*`, adaptativo Android 8+ e `assets/icon/ecomapeia_logo.png` |
| Análise Estática (`flutter analyze`) | Aprovado | `No issues found!` (zero comentários inline em todos os `.dart`) |
| Build APK Android Release | Concluído | `build/app/outputs/flutter-apk/app-release.apk` (`51,90 MB`, IPv4 `18.217.178.170`) |

> [!warning] Lembrete antes de demonstrar ou testar em campo
> Confirme que a API na AWS EC2 (`http://18.217.178.170:8000/ocorrencias`) está ativa antes de abrir o app no celular. Veja [[Runbook - Executar, Depurar e Validar no Celular]].
