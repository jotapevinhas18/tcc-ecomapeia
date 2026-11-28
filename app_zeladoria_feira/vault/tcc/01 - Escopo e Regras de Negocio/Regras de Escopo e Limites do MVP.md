---
tags:
  - ecomapeia
  - escopo
  - regras-negocio
  - tcc
setor: escopo-e-regras
status: definido
atualizado_em: 2026-11-28
---

# Regras de Escopo e Limites do MVP

Voltar ao índice: [[00 - EcoMapeia (MOC)]]

> [!important] Foco Exclusivo no Cidadão
> O MVP foi desenhado com foco 100% no aplicativo móvel funcional para o cidadão de Feira de Santana registrar focos de descarte irregular e consultar ocorrências já mapeadas.

---

## O que FAZ parte do aplicativo

1. **Visualização georreferenciada em mapa aberto** (OpenStreetMap via `flutter_map`, sem chave de faturamento).
2. **Listagem real de ocorrências** consumida diretamente da API REST em execução na AWS EC2 (`GET /ocorrencias`).
3. **Denúncia rápida em 3 passos** (GPS automático + câmera nativa + seleção manual de categoria + envio `multipart/form-data`).
4. **Classificação semiótica padronizada** conforme ABNT NBR 10.004 / Lei nº 12.305/2010 — ver [[Classificacao Semiotica (ABNT NBR 10004)]].
5. **Visualização detalhada de ocorrências e fotos** hospedadas no Amazon S3, com zoom interativo.
6. **Idioma 100% Português do Brasil (pt-BR)** em toda a UI, mensagens de erro e feedback.

---

## O que é PROIBIDO implementar (Limites Invioláveis)

> [!warning] Não violar estas fronteiras em evoluções do MVP
> - **Sem backend local ou Python** neste repositório: consumir apenas a API real online (`http://18.191.141.97:8000`).
> - **Sem dados mockados em produção**: os mocks existem exclusivamente dentro da pasta `test/` para [[Testes Automatizados e Analise Estatica]].
> - **Sem autenticação, login ou cadastro de usuário**: o envio cidadão é direto para reduzir atrito.
> - **Sem Inteligência Artificial ou visão computacional**: não há classificação automática da imagem — o cidadão escolhe manualmente uma das 5 categorias no [[Fluxo de Nova Denuncia (Regra dos 3 Cliques)]].
> - **Sem painel administrativo (ADM)** e **sem roteirização de caminhões** no aplicativo móvel.

---

## Notas Relacionadas
- [[Classificacao Semiotica (ABNT NBR 10004)]]
- [[Contrato da API REST (EC2)]]
- [[Registro de Decisoes e Evolucao (Log)]]
