---
tags:
  - ecomapeia
  - modelos
  - config
  - json
setor: arquitetura-flutter
arquivos_fonte:
  - app_zeladoria_feira/lib/config/api_config.dart
  - app_zeladoria_feira/lib/models/ocorrencia_model.dart
atualizado_em: 2026-11-28
---

# Modelos e Configuração

Voltar ao índice: [[00 - EcoMapeia (MOC)]]

---

## 1. `ApiConfig` (`lib/config/api_config.dart`)

Centraliza os parâmetros de conexão HTTP com o servidor na AWS EC2:

- `ApiConfig.baseUrl`: `'http://18.191.141.97:8000'`
- `ApiConfig.timeout`: `Duration(seconds: 20)`
- `ApiConfig.ocorrenciasUri`: getter que retorna `Uri.parse('$baseUrl/ocorrencias')`

> [!info] Comunicação HTTP (Cleartext)
> Como a API na EC2 responde via `http://` na porta `8000` (sem TLS), o Android exige `android:usesCleartextTraffic="true"` no manifesto. Veja [[Configuracao Android e Permissoes]].

---

## 2. `OcorrenciaModel` (`lib/models/ocorrencia_model.dart`)

Representa um foco de descarte irregular retornado pelo endpoint `GET /ocorrencias` (ver [[Contrato da API REST (EC2)]]).

### Campos
| Propriedade Dart | Chave JSON | Tipo | Regra de Fallback (`fromJson`) |
| :--- | :--- | :--- | :--- |
| `idOcorrencia` | `id_ocorrencia` | `int` | `0` se nulo/inválido (`_parseInt`) |
| `latitude` | `latitude` | `double` | `0.0` se nulo/inválido (`_parseDouble`) |
| `longitude` | `longitude` | `double` | `0.0` se nulo/inválido (`_parseDouble`) |
| `categoriaResiduo` | `categoria_residuo` | `String` | `''` após `trim()` |
| `descricao` | `descricao` | `String` | `'Sem descrição informada.'` se vazia/nula |
| `dataHoraRegistro` | `data_hora_registro` | `String` | `''` se nula |
| `statusColeta` | `status_coleta` | `String` | `'PENDENTE'` se vazia/nula |
| `fotos` | `fotos` | `List<String>` | Lista imutável vazia `const []` se nula; filtra itens vazios |

### Segurança no Parsing
- `_parseDouble`: aceita `double`, `num` ou `String` (inclusive convertendo `,` para `.` por precaução).
- `_parseInt`: aceita `int`, `num` ou `String`.
- `_parseFotos`: garante lista imutável (`List<String>.unmodifiable`) descartando elementos nulos ou strings em branco.
- Também implementa `toJson()` para serialização reversa consistente.

---

## 3. `CriacaoOcorrenciaResponse` (`lib/models/ocorrencia_model.dart`)

Modela o JSON de sucesso retornado pelo `POST /ocorrencias`:

| Propriedade Dart | Chave JSON | Tipo | Fallback |
| :--- | :--- | :--- | :--- |
| `mensagem` | `mensagem` | `String` | `'Denúncia registrada com sucesso!'` |
| `idOcorrencia` | `id_ocorrencia` | `int` | `0` |
| `urlFoto` | `url_foto` | `String` | `''` |

---

## Notas Relacionadas
- [[Arquitetura Modular (lib)]]
- [[Camada de Servico HTTP]]
- [[Contrato da API REST (EC2)]]
