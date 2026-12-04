---
tags:
  - ecomapeia
  - abnt-nbr-10004
  - lei-12305
  - semiotica
  - saude-unica
  - residuos
setor: escopo-e-regras
arquivo_fonte: app_zeladoria_feira/lib/constants/categorias_residuos.dart
atualizado_em: 2026-12-04
---

# Classificação Semiótica (ABNT NBR 10.004 / Lei 12.305/2010)

Voltar ao índice: [[00 - EcoMapeia (MOC)]]

Arquivo de origem: `app_zeladoria_feira/lib/constants/categorias_residuos.dart`

As ocorrências são categorizadas manualmente pelo cidadão no momento da denúncia, seguindo o mapeamento semiótico definido pelas normas **ABNT NBR 10.004**, **Política Nacional de Resíduos Sólidos (Lei nº 12.305/2010)** e princípios de **Saúde Única**.

---

## Tabela Oficial das 5 Categorias

| Código API (`categoria_residuo`) | Título exibido na UI | Subtítulo técnico | Alto Risco (`altoRisco`) | Cor (HEX) | Ícone Material |
| :--- | :--- | :--- | :---: | :--- | :--- |
| `BIOLOGICO` | Risco Biológico / Hospitalar | Classe I - Perigosos | **Sim** | `#DC2626` (Vermelho) | `Icons.biotech` |
| `ENTULHO` | Entulho / Volumosos | Classe II B - Inertes | Não | `#EA580C` (Laranja) | `Icons.weekend` |
| `SUCATA` | Sucata Metálica / Veículo Abandonado | Foco de vetores / Metais | Não | `#475569` (Cinza-azulado) | `Icons.directions_car` |
| `ELETRONICO` | Lixo Eletrônico / Químico | Logística Reversa | **Sim** | `#7E22CE` (Roxo) | `Icons.memory` |
| `ORGANICO` | Orgânico / Domiciliar | Classe II A - Não Inertes | Não | `#15803D` (Verde) | `Icons.delete_sweep` |

---

## Campos Educativos e Sanitários de `CategoriaResiduo`

Cada instância em `CategoriasResiduos.todas` armazena dados estruturados consumidos pelo guia educativo (`AjudaScreen`) e alertas sanitários (`DetalhesOcorrenciaSheet`):

- `exemplos`: itens típicos pertencentes à categoria.
- `diferenca`: critério prático para distinguir de outras classes.
- `riscosAmbientaisESaude`: impactos no solo, drenagem, lençóis freáticos e vetores (*Aedes aegypti*, roedores, animais peçonhentos, contaminação biológica/metais pesados).
- `riscosOcupacionais`: riscos diretos a garis, agentes de limpeza e catadores (perfurocortantes, cortes tetânicos, inalação tóxica, peso excessivo).
- `orientacaoDescarte`: conduta recomendada (EPI, PEVs de logística reversa Art. 33 da PNRS, canais públicos).
- `altoRisco`: `true` para `BIOLOGICO` e `ELETRONICO`, disparando automaticamente a faixa vermelha de alerta sanitário em [[Detalhes da Ocorrencia e Galeria S3]].

> [!tip] Fallback Defensivo
> `CategoriasResiduos.obterPorCodigo(String codigo)` normaliza `codigo.trim().toUpperCase()` e retorna uma `CategoriaResiduo` neutra (`#64748B`) caso receba qualquer valor inesperado da API.

---

## Onde essas categorias são consumidas
- [[Mapa Principal (MapaPrincipalScreen)]] → cor/ícone dos marcadores `44x44` e diálogo rápido de legenda.
- [[Fluxo de Nova Denuncia (Regra dos 3 Cliques)]] → seletor manual das 5 categorias.
- [[Detalhes da Ocorrencia e Galeria S3]] → cabeçalho semiótico + faixa de Alerta de Risco (NBR 10.004).
- [[Autenticacao, Drawer e Telas Complementares]] → cards expansíveis completos na `AjudaScreen` e histórico na `ContaScreen`.
