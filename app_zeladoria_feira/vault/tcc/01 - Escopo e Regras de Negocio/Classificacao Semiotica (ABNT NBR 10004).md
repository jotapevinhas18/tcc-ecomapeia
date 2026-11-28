---
tags:
  - ecomapeia
  - abnt-nbr-10004
  - lei-12305
  - semiotica
  - residuos
setor: escopo-e-regras
arquivo_fonte: app_zeladoria_feira/lib/constants/categorias_residuos.dart
atualizado_em: 2026-11-28
---

# Classificação Semiótica (ABNT NBR 10.004 / Lei 12.305/2010)

Voltar ao índice: [[00 - EcoMapeia (MOC)]]

Arquivo de origem: `app_zeladoria_feira/lib/constants/categorias_residuos.dart`

As ocorrências são categorizadas manualmente pelo cidadão no momento da denúncia, seguindo o mapeamento semiótico definido pelas normas **ABNT NBR 10.004** e **Política Nacional de Resíduos Sólidos (Lei nº 12.305/2010)**.

---

## Tabela Oficial das 5 Categorias

| Código API (`categoria_residuo`) | Título exibido na UI | Subtítulo técnico | Cor (HEX) | Ícone Material |
| :--- | :--- | :--- | :--- | :--- |
| `BIOLOGICO` | Risco Biológico / Hospitalar | Classe I - Perigosos | `#DC2626` (Vermelho) | `Icons.biotech` |
| `ENTULHO` | Entulho / Volumosos | Classe II B - Inertes | `#EA580C` (Laranja) | `Icons.weekend` |
| `SUCATA` | Sucata Metálica / Veículo | Foco de vetores / Metais | `#475569` (Cinza-azulado) | `Icons.directions_car` |
| `ELETRONICO` | Lixo Eletrônico / Químico | Logística Reversa | `#7E22CE` (Roxo) | `Icons.memory` |
| `ORGANICO` | Orgânico / Domiciliar | Classe II A - Não Inertes | `#15803D` (Verde) | `Icons.delete_sweep` |

---

## Implementação no Código

- Classe imutável `CategoriaResiduo` armazena `codigo`, `titulo`, `subtitulo`, `cor` e `icone`.
- Classe catálogo `CategoriasResiduos` expõe:
  - `CategoriasResiduos.todas`: lista ordenada das 5 categorias para o seletor manual de [[Fluxo de Nova Denuncia (Regra dos 3 Cliques)]] e diálogo de legenda em [[Mapa Principal (MapaPrincipalScreen)]].
  - `CategoriasResiduos.obterPorCodigo(String codigo)`: normaliza `codigo.trim().toUpperCase()` e faz lookup em `_mapaPorCodigo`.

> [!tip] Fallback Defensivo
> Caso a API retorne algum código inesperado no campo `categoria_residuo`, `obterPorCodigo` nunca lança exceção nem quebra a renderização do mapa: retorna uma `CategoriaResiduo` neutra (`#64748B`, ícone `Icons.warning_amber_rounded`, subtítulo `"Classificação não identificada"`).

---

## Onde essas categorias são consumidas
- [[Mapa Principal (MapaPrincipalScreen)]] → cor/ícone dos marcadores 44x44 e diálogo de legenda semiótica.
- [[Fluxo de Nova Denuncia (Regra dos 3 Cliques)]] → cards visuais de seleção manual obrigatória.
- [[Detalhes da Ocorrencia e Galeria S3]] → cabeçalho colorido com classificação técnica no `DetalhesOcorrenciaSheet`.
