---
tags:
  - ecomapeia
  - tcc
  - moc
  - indice
setor: visao-geral
status: ativo
atualizado_em: 2026-11-28
---

# EcoMapeia — Segundo Cérebro do Projeto (MOC)

> [!info] Resumo Executivo
> **EcoMapeia - Zeladoria Urbana (Feira de Santana)** é um aplicativo móvel cidadão desenvolvido em **Flutter (Dart)** para mapeamento colaborativo e denúncia georreferenciada de pontos de descarte irregular de resíduos sólidos no município de Feira de Santana (BA), conectado diretamente a uma API REST em execução na **AWS EC2** com armazenamento fotográfico no **Amazon S3**.

---

## Mapa de Setores (Navegação)

### 1. Escopo e Domínio
- [[Regras de Escopo e Limites do MVP]] — O que faz parte do MVP cidadão e restrições rígidas do projeto.
- [[Classificacao Semiotica (ABNT NBR 10004)]] — As 5 categorias de resíduos, cores HEX, ícones e base normativa.

### 2. Arquitetura e Código Flutter
- [[Arquitetura Modular (lib)]] — Mapa de pastas, responsabilidades e padrão adotado no `lib/`.
- [[Modelos e Configuracao]] — `ApiConfig`, `OcorrenciaModel` e `CriacaoOcorrenciaResponse`.
- [[Camada de Servico HTTP]] — `OcorrenciaService`, tratamento UTF-8, `multipart/form-data` e exceções.

### 3. Backend e Contrato de API
- [[Contrato da API REST (EC2)]] — Endpoints `GET /ocorrencias` e `POST /ocorrencias`, payloads, S3 e segurança.

### 4. Telas e Experiência do Usuário (UI/UX)
- [[Mapa Principal (MapaPrincipalScreen)]] — OpenStreetMap, marcadores, legenda semiótica e GPS ao vivo.
- [[Fluxo de Nova Denuncia (Regra dos 3 Cliques)]] — GPS de alta precisão, câmera nativa e `NovaDenunciaSheet`.
- [[Detalhes da Ocorrencia e Galeria S3]] — `DetalhesOcorrenciaSheet`, status de coleta e zoom em fotos.

### 5. Ambiente Android e Dependências
- [[Configuracao Android e Permissoes]] — `AndroidManifest.xml`, `build.gradle.kts`, remoção de targets desktop e nota iOS.
- [[SDK e Pacotes (pubspec)]] — Flutter `3.50.1`, Dart `3.14.0`, pacotes e particularidade `material_ui`.

### 6. Qualidade, Testes e Operação
- [[Testes Automatizados e Analise Estatica]] — Cobertura de `flutter analyze` e `flutter test` (9 testes).
- [[Runbook - Executar, Depurar e Validar no Celular]] — Comandos USB, checklist pré-teste na EC2 e troubleshooting.

### 7. Diário Técnico e TCC
- [[Registro de Decisoes e Evolucao (Log)]] — ADRs, bugs resolvidos e próximos passos para o TCC.

---

## Visão Arquitetural em Alto Nível

```mermaid
flowchart LR
    U["Cidadao (Android)"] --> UI["MapaPrincipalScreen\nNovaDenunciaSheet\nDetalhesOcorrenciaSheet"]
    UI --> CONST["CategoriasResiduos\n(ABNT NBR 10.004)"]
    UI --> GPS["Geolocator\n(GPS Alta Precisao)"]
    UI --> CAM["ImagePicker\n(Camera Nativa)"]
    UI --> SVC["OcorrenciaService\n(http + utf8)"]
    SVC --> CFG["ApiConfig\nhttp://18.191.141.97:8000"]
    SVC <-->|"GET / POST multipart"| EC2["API REST (AWS EC2)"]
    EC2 --> S3["Amazon S3\n(tcc-residuos-feira)"]
    UI -->|"Tiles OSM"| OSM["tile.openstreetmap.org"]
    UI -->|"Image.network"| S3
```

---

## Status Atual do Projeto

| Item | Estado | Observação |
| :--- | :--- | :--- |
| Projeto Flutter | Concluído | Criado em `app_zeladoria_feira/` |
| Configuração Android | Concluído | Permissões + `usesCleartextTraffic="true"` |
| Análise Estática | Aprovado | `flutter analyze` → `No issues found!` |
| Suíte de Testes | Aprovado | `flutter test` → 9/9 passando (mocks locais) |
| Build APK Android | Concluído | `build/app/outputs/flutter-apk/app-release.apk` (`49,33 MB`) |
| Teste em Aparelho Físico | Pendente (usuário) | Ver [[Runbook - Executar, Depurar e Validar no Celular]] |

> [!warning] Lembrete antes de demonstrar ou testar no celular
> Verifique se o servidor na AWS EC2 (`http://18.191.141.97:8000/ocorrencias`) está respondendo antes de rodar no smartphone conectado via USB. Consulte [[Contrato da API REST (EC2)]].
