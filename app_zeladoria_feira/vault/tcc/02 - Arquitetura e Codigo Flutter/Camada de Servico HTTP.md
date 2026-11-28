---
tags:
  - ecomapeia
  - http
  - service
  - multipart
  - utf8
setor: arquitetura-flutter
arquivo_fonte: app_zeladoria_feira/lib/services/ocorrencia_service.dart
atualizado_em: 2026-11-28
---

# Camada de Serviço HTTP (`OcorrenciaService`)

Voltar ao índice: [[00 - EcoMapeia (MOC)]]

Arquivo de origem: `app_zeladoria_feira/lib/services/ocorrencia_service.dart`

Responsável por toda a comunicação REST com o backend na AWS EC2 usando `package:http/http.dart`.

---

## Decisão de Encoding (UTF-8)

> [!important] Preservação de acentos em português
> Todas as respostas HTTP são decodificadas explicitamente com `utf8.decode(response.bodyBytes)` antes do `jsonDecode(...)`, evitando corrupção de acentuação caso o cabeçalho HTTP não especifique `charset=utf-8`.

---

## Métodos Públicos

### 1. `listarOcorrencias()` → `Future<List<OcorrenciaModel>>`
- Executa `GET` em `ApiConfig.ocorrenciasUri` com header `Accept: application/json` e timeout de `20s`.
- Exige status `200` e corpo JSON do tipo `List<dynamic>`.
- Mapeia cada item via `OcorrenciaModel.fromJson`.

### 2. `criarOcorrencia(...)` → `Future<CriacaoOcorrenciaResponse>`
Parâmetros obrigatórios:
- `latitude` (`double`) → enviado como `latitude.toString()` (garante separador decimal `.`)
- `longitude` (`double`) → enviado como `longitude.toString()`
- `categoriaResiduo` (`String`) → código exato da categoria em [[Classificacao Semiotica (ABNT NBR 10004)]]
- `descricao` (`String`) → se `descricao.trim().isEmpty`, envia `OcorrenciaService.descricaoPadrao`:
  `"Foco de descarte irregular reportado via aplicativo"`
- `fotoPath` (`String`) → anexado como arquivo `foto` via `http.MultipartFile.fromPath`

#### Inferência de Content-Type da Imagem (`_inferirMediaType`)
- `.png` → `image/png`
- `.webp` → `image/webp`
- `.heic` / `.heif` → `image/heic`
- Demais extensões / padrão câmera → `image/jpeg`

> [!tip] Aceitação de Status HTTP no POST
> `criarOcorrencia` trata `200` e `201` como sucesso. Se o corpo vier vazio no sucesso, devolve `CriacaoOcorrenciaResponse` padrão sem falhar.

---

## Tratamento de Exceções (`OcorrenciaApiException`)

A classe `OcorrenciaApiException` sobrescreve `toString()` para retornar diretamente `mensagem` (sem o prefixo `"Exception: "`), facilitando a exibição direta em `SnackBar` ou banners de erro.

| Exceção capturada | Mensagem amigável (pt-BR) |
| :--- | :--- |
| `TimeoutException` | `"Tempo limite esgotado..."` / `"O envio demorou mais que o esperado..."` |
| `SocketException` | `"Não foi possível conectar ao servidor..."` / `"Sem conexão com a internet ou servidor indisponível..."` |
| `http.ClientException` | `"Falha na comunicação com o servidor..."` |
| `FileSystemException` | `"Não foi possível ler o arquivo da foto capturada."` |
| `FormatException` | `"Não foi possível interpretar os dados..."` / `"Resposta inesperada do servidor..."` |
| HTTP `!= 200/201` | Extrai `mensagem` ou `detail` do JSON de erro; fallback com código HTTP |

---

## Notas Relacionadas
- [[Contrato da API REST (EC2)]]
- [[Modelos e Configuracao]]
- [[Testes Automatizados e Analise Estatica]]
