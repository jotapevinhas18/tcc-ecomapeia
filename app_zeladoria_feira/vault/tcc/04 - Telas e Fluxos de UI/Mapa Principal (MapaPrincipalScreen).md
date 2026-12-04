---
tags:
  - ecomapeia
  - ui
  - mapa
  - drawer
  - openstreetmap
setor: telas-e-fluxos
arquivo_fonte: app_zeladoria_feira/lib/screens/mapa_principal_screen.dart
atualizado_em: 2026-12-04
---

# Mapa Principal (`MapaPrincipalScreen`)

Voltar ao índice: [[00 - EcoMapeia (MOC)]]

Arquivo de origem: `app_zeladoria_feira/lib/screens/mapa_principal_screen.dart`

Tela inicial do aplicativo, aberta imediatamente para qualquer visitante **sem barreira de login**.

---

## Inicialização e Sincronização de Sessão

1. Em `_inicializarAplicacao()`, restaura primeiro a sessão salva em `SharedPreferences` via `_authService.carregarSessao()` e em seguida chama `_carregarOcorrencias()`.
2. Se o cidadão estiver autenticado, `GET /ocorrencias` recebe `Authorization: Bearer <token>`, trazendo o estado individual `meu_voto` de cada ocorrência.
3. Os marcadores são recarregados/sincronizados automaticamente após **login**, **logout** pelo Drawer/Conta ou **validação comunitária** em [[Detalhes da Ocorrencia e Galeria S3]].

---

## Estrutura da Interface

### 1. `AppBar` (`#1B5E20`) e `AppDrawer`
- **Esquerda**: botão hambúrguer abrindo o `AppDrawer` (ver [[Autenticacao, Drawer e Telas Complementares]]).
- **Centro/Título**: `"EcoMapeia • Feira de Santana"`.
- **Direita**:
  - `Icons.info_outline` — diálogo rápido de legenda das 5 categorias NBR 10.004.
  - `Icons.refresh` — recarrega ocorrências da AWS EC2.

### 2. `FlutterMap` (OpenStreetMap)
- Centro inicial: `LatLng(-12.2564, -38.9560)` | Zoom: `13.5`.
- `TileLayer`: `https://tile.openstreetmap.org/{z}/{x}/{y}.png` com `userAgentPackageName: 'br.edu.unifan.tcc.ecomapeia'`.
- Camada de posição GPS do usuário (`_posicaoUsuario`) + camada de marcadores circulares `44x44` estilizados por categoria com `Semantics`.

### 3. Barreira Inteligente em `"Denunciar Foco"`
- **Usuário já autenticado**: segue direto para [[Fluxo de Nova Denuncia (Regra dos 3 Cliques)]].
- **Modo Visitante**: abre `AuthScreen` com aviso contextual `"Entre ou crie sua conta gratuita para registrar uma denúncia."`. Se o login/cadastro concluir (`true`), recarrega os marcadores com o token e **prossegue automaticamente** para a captura de GPS e câmera.

---

## Notas Relacionadas
- [[Autenticacao, Drawer e Telas Complementares]]
- [[Fluxo de Nova Denuncia (Regra dos 3 Cliques)]]
- [[Detalhes da Ocorrencia e Galeria S3]]
