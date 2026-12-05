---
tags:
  - ecomapeia
  - modelos
  - config
  - json
setor: arquitetura-flutter
arquivos_fonte:
  - app_zeladoria_feira/lib/config/api_config.dart
  - app_zeladoria_feira/lib/models/usuario_model.dart
  - app_zeladoria_feira/lib/models/ocorrencia_model.dart
atualizado_em: 2026-12-04
---

# Modelos e Configuração

Voltar ao índice: [[00 - EcoMapeia (MOC)]]

---

## 1. `ApiConfig` (`lib/config/api_config.dart`)

Centraliza a URL base, o timeout e todas as URIs consumidas pelos serviços:

- `ApiConfig.baseUrl`: `'http://18.217.178.170:8000'`
- `ApiConfig.timeout`: `Duration(seconds: 20)`
- `authCadastroUri`: `POST /auth/cadastro`
- `authLoginUri`: `POST /auth/login`
- `authMeUri`: `GET /auth/me`
- `ocorrenciasUri`: `GET /ocorrencias` e `POST /ocorrencias`
- `minhasOcorrenciasUri`: `GET /ocorrencias/minhas`
- `validacaoOcorrenciaUri(int idOcorrencia)`: `POST /ocorrencias/{id}/validacao`

---

## 2. `UsuarioModel` (`lib/models/usuario_model.dart`)

Representa o cidadão autenticado seguindo minimização de dados (LGPD):

| Propriedade Dart | Chave JSON | Tipo | Observação |
| :--- | :--- | :--- | :--- |
| `idUsuario` | `id_usuario` | `int` | Parse seguro via `_parseInt` |
| `nome` | `nome` | `String` | Nome completo com `trim()` |
| `email` | `email` | `String` | E-mail com `trim()` |
| `iniciais` *(getter)* | — | `String` | Gera 1 ou 2 letras maiúsculas para `CircleAvatar` no Drawer e Perfil |

---

## 3. `OcorrenciaModel` (`lib/models/ocorrencia_model.dart`)

Representa um foco de descarte retornado por `GET /ocorrencias` ou `GET /ocorrencias/minhas`.

| Propriedade Dart | Chave JSON | Tipo | Regra de Fallback / Comportamento |
| :--- | :--- | :--- | :--- |
| `idOcorrencia` | `id_ocorrencia` | `int` | `0` se nulo/inválido |
| `latitude` | `latitude` | `double` | `0.0` se nulo/inválido (aceita string com `,` ou `.`) |
| `longitude` | `longitude` | `double` | `0.0` se nulo/inválido |
| `categoriaResiduo` | `categoria_residuo` | `String` | `''` após `trim()` |
| `descricao` | `descricao` | `String` | `'Sem descrição informada.'` se vazia/nula |
| `dataHoraRegistro` | `data_hora_registro` | `String` | `''` se nula |
| `statusColeta` | `status_coleta` | `String` | `'PENDENTE'` se vazia/nula |
| `fotos` | `fotos` | `List<String>` | Lista imutável filtrando nulos/vazios |
| `meuVoto` | `meu_voto` | `String?` | Aceita apenas `'PRESENTE'`, `'COLETADO'` ou `null` |

- Inclui `copyWith({... , bool limparMeuVoto = false})` para sincronização reativa em memória logo após o usuário registrar sua validação comunitária.

---

## 4. DTOs de Resposta (`lib/models/ocorrencia_model.dart`)

- **`CriacaoOcorrenciaResponse`**: mapeia `{mensagem, id_ocorrencia, url_foto}` do `POST /ocorrencias`.
- **`ValidacaoOcorrenciaResponse`**: mapeia `{mensagem, meu_voto}` do `POST /ocorrencias/{id}/validacao` (com fallback baseado em `lixoPresente` caso `meu_voto` venha omitido).

---

## Notas Relacionadas
- [[Arquitetura Modular (lib)]]
- [[Camada de Servico HTTP]]
- [[Contrato da API REST (EC2)]]
