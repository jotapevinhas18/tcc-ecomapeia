---
tags:
  - ecomapeia
  - tcc
  - moc
  - indice
setor: visao-geral
status: ativo
atualizado_em: 2026-12-04
---

# EcoMapeia — Segundo Cérebro do Projeto (MOC)

> [!info] Resumo Executivo
> **EcoMapeia • Feira de Santana** é um aplicativo móvel de Cidadania Digital (VGI) em **Flutter (Dart)** para mapeamento colaborativo, educação ambiental e validação comunitária sem viés de focos de descarte irregular de resíduos sólidos em Feira de Santana (BA), integrado à API REST na **AWS EC2** e imagens no **Amazon S3**.

---

## Mapa de Setores (Navegação)

### 1. Escopo e Domínio
- [[Regras de Escopo e Limites do MVP]] — Abertura livre sem barreira de login, regra anti-viés e privacidade LGPD.
- [[Classificacao Semiotica (ABNT NBR 10004)]] — As 5 categorias, alto risco sanitário, saúde ocupacional e cores/ícones.

### 2. Arquitetura e Código Flutter
- [[Arquitetura Modular (lib)]] — Estrutura completa dos módulos, telas, widgets e serviços em `lib/`.
- [[Modelos e Configuracao]] — `ApiConfig`, `UsuarioModel`, `OcorrenciaModel` (`meuVoto` + `copyWith`) e DTOs.
- [[Camada de Servico HTTP]] — `AuthService` (`SharedPreferences`) e `OcorrenciaService` (JWT, `401`, `409`).

### 3. Backend e Contrato de API
- [[Contrato da API REST (EC2)]] — Todos os 7 endpoints REST (`/auth/*`, `/ocorrencias/*` e `/validacao`).

### 4. Telas e Experiência do Usuário (UI/UX)
- [[Mapa Principal (MapaPrincipalScreen)]] — Mapa interativo aberto a visitantes, barreira inteligente e `AppDrawer`.
- [[Fluxo de Nova Denuncia (Regra dos 3 Cliques)]] — Autenticação sob demanda + GPS + câmera + envio JWT.
- [[Detalhes da Ocorrencia e Galeria S3]] — Faixa de alerta NBR 10.004 e validação comunitária individual sem viés.
- [[Autenticacao, Drawer e Telas Complementares]] — `AppDrawer`, `AuthScreen`, `ContaScreen`, `AjudaScreen` e `ContatosScreen`.

### 5. Ambiente Android e Dependências
- [[Configuracao Android e Permissoes]] — Permissões, `usesCleartextTraffic` e `<queries>` (`tel`/`mailto`).
- [[SDK e Pacotes (pubspec)]] — Flutter `3.50.1`, `shared_preferences`, `url_launcher`, `flutter_map` e demais pacotes.

### 6. Qualidade, Testes e Operação
- [[Testes Automatizados e Analise Estatica]] — Cobertura unitária e de widgets, zero comentários inline e `flutter analyze`.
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
    AUTH_UI --> AUTH_SVC["AuthService\n(ChangeNotifier + SharedPreferences)"]
    MAP --> AUTH_SVC
    SHEETS --> OCOR_SVC["OcorrenciaService\n(JWT Bearer + UTF-8)"]
    MAP --> OCOR_SVC
    AUTH_SVC <-->|"POST /auth/*, GET /auth/me"| EC2["API REST (AWS EC2)"]
    OCOR_SVC <-->|"GET/POST /ocorrencias + /validacao"| EC2
    EC2 --> S3["Amazon S3"]
```

---

## Status Atual do Projeto (`04/12/2026`)

| Item | Estado | Observação |
| :--- | :--- | :--- |
| Autenticação Sob Demanda & LGPD | Concluído | `AuthService` (`SharedPreferences`) + `AuthScreen` enxuta |
| Menu Lateral & Telas Cidadãs | Concluído | `AppDrawer`, `ContaScreen`, `AjudaScreen`, `ContatosScreen` |
| Validação Comunitária Anti-Viés | Concluído | Confirmação individual (`meuVoto`), sem contadores públicos |
| Identidade Visual / Logo Temática | Concluído | Ícones `mipmap-*`, adaptativo Android 8+ e `assets/icon/ecomapeia_logo.png` |
| Análise Estática (`flutter analyze`) | Aprovado | `No issues found!` (zero comentários inline em todos os `.dart`) |
| Build APK Android Release | Concluído | `build/app/outputs/flutter-apk/app-release.apk` (`51,78 MB`) |

> [!warning] Lembrete antes de demonstrar ou testar em campo
> Confirme que a API na AWS EC2 (`http://18.191.141.97:8000/ocorrencias`) está ativa antes de abrir o app no celular. Veja [[Runbook - Executar, Depurar e Validar no Celular]].
