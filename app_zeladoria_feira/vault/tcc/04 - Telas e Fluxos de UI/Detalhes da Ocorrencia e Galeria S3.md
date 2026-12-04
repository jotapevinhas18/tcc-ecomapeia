---
tags:
  - ecomapeia
  - ui
  - detalhes
  - validacao-comunitaria
  - anti-vies
  - s3
setor: telas-e-fluxos
arquivo_fonte: app_zeladoria_feira/lib/widgets/detalhes_ocorrencia_sheet.dart
atualizado_em: 2026-12-04
---

# Detalhes da Ocorrência, Alerta Sanitário e Validação Sem Viés

Voltar ao índice: [[00 - EcoMapeia (MOC)]]

Arquivo de origem: `app_zeladoria_feira/lib/widgets/detalhes_ocorrencia_sheet.dart`

Exibido como `ModalBottomSheet` ao tocar em um marcador em [[Mapa Principal (MapaPrincipalScreen)]] ou em um item de *"Minhas Denúncias"* na `ContaScreen`.

---

## 1. Cabeçalho, Metadados e Galeria S3

- **Cabeçalho**: ícone circular colorido (`48x48`), título e subtítulo NBR 10.004 + widget compartilhado `StatusColetaBadge`:
  - `PENDENTE` → Âmbar (`#FEF3C7` / `#B45309`)
  - `EM ROTA DE COLETA` / `EM_ANDAMENTO` → Azul (`#DBEAFE` / `#1D4ED8`)
  - `RECOLHIDO` / `COLETADO` / `RESOLVIDO` → Verde (`#DCFCE7` / `#15803D`)
- **Metadados**: data/hora, coordenadas com **5 casas decimais** e número do registro.
- **Galeria S3**: `ListView.separated` horizontal via `Image.network` com `loadingBuilder`, `errorBuilder` e abertura em `Dialog.fullscreen` + `InteractiveViewer` (zoom até `5.0x`).

---

## 2. Faixa de Alerta Sanitário e Ocupacional (NBR 10.004)

Exibida automaticamente logo abaixo da descrição sempre que `categoria.altoRisco == true` (`BIOLOGICO` ou `ELETRONICO`):

> *"Alerta de Risco (NBR 10.004): Não manuseie este resíduo sem Equipamento de Proteção Individual (EPI). Há risco de contaminação biológica, exposição química ou acidentes com perfurocortantes."*

---

## 3. Validação Comunitária Anti-Viés (Exclusiva para Logados)

> [!important] Regra Anti-Viés e Anti-Spam
> - **Modo Visitante (`!authService.isLoggedIn`)**: a seção de validação **não é renderizada**.
> - **Sem contadores públicos**: nunca exibe quantidade de votos ou porcentagens de outros cidadãos.
> - **1 voto por conta por ocorrência**: após votar (ou ao receber `HTTP 409`), os botões permanecem bloqueados/ocultos.

### Fluxo para Usuário Autenticado
- Se `meuVoto == null`:
  - Botão Verde (`#15803D`, `Icons.check_circle_outline`): `"Lixo não está mais presente"` → `POST /ocorrencias/{id}/validacao` com `{"lixo_presente": false}`.
  - Botão Vermelho (`#DC2626`, `Icons.report_problem_outlined`): `"Lixo ainda está presente"` → `POST /ocorrencias/{id}/validacao` com `{"lixo_presente": true}`.
  - Atualiza `_ocorrenciaAtual` via `copyWith(meuVoto: ...)` e sincroniza a lista do mapa/conta via `onOcorrenciaAtualizada`.
- Se `meuVoto == 'COLETADO'`:
  - Card verde claro (`Icons.verified`): `"Você informou: Lixo não está mais presente. Sua contribuição foi enviada à moderação."`
- Se `meuVoto == 'PRESENTE'`:
  - Card vermelho claro (`Icons.verified`): `"Você informou: Lixo ainda está presente. Sua contribuição foi enviada à moderação."`

---

## Notas Relacionadas
- [[Regras de Escopo e Limites do MVP]]
- [[Classificacao Semiotica (ABNT NBR 10004)]]
- [[Contrato da API REST (EC2)]]
