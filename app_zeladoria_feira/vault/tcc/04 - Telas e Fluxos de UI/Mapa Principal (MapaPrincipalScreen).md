---
tags:
  - ecomapeia
  - ui
  - mapa
  - openstreetmap
  - flutter_map
setor: telas-e-fluxos
arquivo_fonte: app_zeladoria_feira/lib/screens/mapa_principal_screen.dart
atualizado_em: 2026-11-28
---

# Mapa Principal (`MapaPrincipalScreen`)

Voltar ao índice: [[00 - EcoMapeia (MOC)]]

Arquivo de origem: `app_zeladoria_feira/lib/screens/mapa_principal_screen.dart`

Tela inicial única do aplicativo cidadão, exibindo o mapa interativo de Feira de Santana com os marcadores reais vindos da AWS EC2.

---

## Componentes da Tela

### 1. `AppBar`
- Fundo verde institucional `#1B5E20`, texto branco.
- Título: `"EcoMapeia • Feira de Santana"`.
- Ações à direita:
  1. **Legenda Semiótica** (`Icons.info_outline`, tooltip `"Legenda das categorias"`): abre `AlertDialog` explicando as 5 categorias da [[Classificacao Semiotica (ABNT NBR 10004)]].
  2. **Atualizar** (`Icons.refresh`, tooltip `"Atualizar ocorrências"`): desabilitado durante carregamento ativo; chama `_carregarOcorrencias()` para recarregar da AWS.

### 2. `FlutterMap` (100% da área útil)
- **Centro inicial**: `LatLng(-12.2564, -38.9560)` (Feira de Santana - BA)
- **Zoom inicial**: `13.5`
- **`TileLayer`**:
  - URL: `https://tile.openstreetmap.org/{z}/{x}/{y}.png`
  - `userAgentPackageName`: `'br.edu.unifan.tcc.ecomapeia'` (atende política de User-Agent do OpenStreetMap)
- **Camada de posição atual do usuário (`_posicaoUsuario`)**:
  - Exibida quando já foi obtida via GPS; mostra marcador azul discreto (anel translúcido de 28x28 + ponto azul 14x14 com borda branca).
- **Camada de ocorrências (`MarkerLayer`)**:
  - Cada ocorrência gera um marcador `44x44` circular:
    - Cor de fundo da categoria (`categoria.cor`)
    - Borda branca `2.5px`
    - Sombra suave (`Color(0x40000000)`, blur `6`)
    - Ícone branco centralizado (`size: 22`)
    - Envolvido com `Semantics(button: true, label: 'Ocorrência ..., status ...')`
  - Ao tocar, abre [[Detalhes da Ocorrencia e Galeria S3]].

### 3. Controles Flutuantes e Feedback
- **Botão Principal** (`FloatingActionButton.extended`, centralizado na base):
  - Ícone `Icons.add_a_photo`, texto `"Denunciar Foco"`, fundo `#1B5E20`.
  - Inicia [[Fluxo de Nova Denuncia (Regra dos 3 Cliques)]].
- **Botão Secundário** (`FloatingActionButton.small`, `Icons.my_location`, `right: 0, bottom: 72` dentro do `SafeArea`):
  - Move o mapa para `_posicaoUsuario` em zoom `16.0` após validar GPS e permissões.
  - Posicionado em `bottom: 72` para nunca colidir com o botão `"Denunciar Foco"` mesmo em telas estreitas ou fontes aumentadas por acessibilidade.
- **Indicador discreto de progresso**: pílula flutuante no topo central (`"Atualizando ocorrências..."` ou `"Obtendo localização..."`) durante operações assíncronas.
- **Erros de rede/GPS**: `SnackBar` flutuante vermelha (`#B91C1C`), oferecendo botões de ação rápida (`Configurar` / `Abrir ajustes`) quando o GPS ou permissão estão desativados.

---

## Notas Relacionadas
- [[Fluxo de Nova Denuncia (Regra dos 3 Cliques)]]
- [[Detalhes da Ocorrencia e Galeria S3]]
- [[Classificacao Semiotica (ABNT NBR 10004)]]
