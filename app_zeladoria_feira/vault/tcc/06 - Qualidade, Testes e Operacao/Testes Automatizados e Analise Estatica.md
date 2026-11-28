---
tags:
  - ecomapeia
  - testes
  - flutter-analyze
  - qualidade
setor: qualidade-e-operacao
arquivos_fonte:
  - app_zeladoria_feira/test/ocorrencia_service_test.dart
  - app_zeladoria_feira/test/widget_test.dart
atualizado_em: 2026-11-28
---

# Testes Automatizados e Análise Estática

Voltar ao índice: [[00 - EcoMapeia (MOC)]]

Última validação executada após a edição final:
- `flutter pub get` → **`Got dependencies!`** (código de saída `0`)
- `flutter analyze` → **`No issues found!`** (`0` erros, `0` warnings, `0` infos)
- `flutter test` → **`9/9` testes aprovados** (`+9: All tests passed!`)

---

## Suíte de Testes (`test/`)

### 1. `test/ocorrencia_service_test.dart` (5 testes unitários)
1. **`OcorrenciaModel.fromJson` completo**: valida parsing de `id_ocorrencia`, coordenadas, acentuação UTF-8, data/hora, status e lista `fotos`.
2. **`OcorrenciaModel.fromJson` nulo/malformado**: valida fallbacks seguros (`0`, `0.0`, `'Sem descrição informada.'`, `'PENDENTE'`, lista vazia `fotos`).
3. **`CategoriasResiduos`**: confirma as 5 categorias exatas exigidas (`BIOLOGICO`, `ENTULHO`, `SUCATA`, `ELETRONICO`, `ORGANICO`).
4. **`OcorrenciaService.listarOcorrencias`**: usa `MockClient` para verificar `GET /ocorrencias` e decodificação `utf8.decode(response.bodyBytes)` com acentos em português.
5. **`OcorrenciaService.criarOcorrencia`**: usa `MockClient.streaming` com arquivo temporário real, verificando envio `POST /ocorrencias` multipart com `latitude`, `longitude`, `categoria_residuo`, `descricao` padrão quando em branco e campo `foto`.

### 2. `test/widget_test.dart` (4 testes de interface)
1. **`MapaPrincipalScreen` estrutura e legenda**: valida título `"EcoMapeia • Feira de Santana"`, botões `"Denunciar Foco"`, `Icons.my_location`, `Icons.refresh` e abertura do diálogo com as 5 categorias NBR 10.004.
2. **`MapaPrincipalScreen` marcador → detalhes**: simula retorno de ocorrência via `MockClient`, verifica ícone da categoria no mapa, toca no marcador e confirma abertura do `DetalhesOcorrenciaSheet`.
3. **`NovaDenunciaSheet` bloqueio GPS, validação e envio**: usa `_FakeOcorrenciaService` em memória para verificar `"GPS Automático: -12.25640, -38.95600"`, ícone de cadeado, validação de seleção manual obrigatória de categoria, seleção de `"Entulho / Volumosos"`, envio e retorno `true` ao fechar o modal.
4. **`DetalhesOcorrenciaSheet` renderização**: valida exibição de título, subtítulo NBR, badge `PENDENTE`, coordenadas com 5 casas decimais e descrição.

> [!info] Escopo dos Testes Automatizados
> Os testes validam modelos, parsing UTF-8, montagem do payload multipart e comportamento da UI usando `MockClient` e fake em memória; não dependem de conexão ativa com a EC2 nem de câmera/GPS físicos, os quais devem ser validados conforme o [[Runbook - Executar, Depurar e Validar no Celular]].

---

## Notas Relacionadas
- [[Registro de Decisoes e Evolucao (Log)]]
- [[Camada de Servico HTTP]]
- [[Runbook - Executar, Depurar e Validar no Celular]]
