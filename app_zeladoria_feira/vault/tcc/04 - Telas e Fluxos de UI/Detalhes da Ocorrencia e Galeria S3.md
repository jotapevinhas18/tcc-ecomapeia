---
tags:
  - ecomapeia
  - ui
  - detalhes
  - galeria
  - s3
  - interactiveviewer
setor: telas-e-fluxos
arquivo_fonte: app_zeladoria_feira/lib/widgets/detalhes_ocorrencia_sheet.dart
atualizado_em: 2026-11-28
---

# Detalhes da Ocorrência e Galeria S3 (`DetalhesOcorrenciaSheet`)

Voltar ao índice: [[00 - EcoMapeia (MOC)]]

Arquivo de origem: `app_zeladoria_feira/lib/widgets/detalhes_ocorrencia_sheet.dart`

Exibido como `ModalBottomSheet` com bordas superiores arredondadas (`radius: 20`) ao tocar em qualquer marcador de ocorrência no [[Mapa Principal (MapaPrincipalScreen)]].

---

## Estrutura Visual do Sheet

1. **Alça superior (drag handle)** + rolagem vertical segura (`SingleChildScrollView` + `SafeArea`).
2. **Cabeçalho da Categoria**:
   - Ícone circular colorido (`48x48`) da [[Classificacao Semiotica (ABNT NBR 10004)]].
   - Título + Subtítulo da ABNT NBR 10.004.
   - `_StatusBadge` colorido conforme `status_coleta`:
     - `COLETADO` / `CONCLUIDO` / `CONCLUÍDO` / `RESOLVIDO` → Verde
     - `EM_ANDAMENTO` / `EM ANDAMENTO` / `EM_COLETA` → Azul
     - `PENDENTE` (ou fallback) → Âmbar
3. **Metadados (`Wrap` com `_InfoMetaItem`)**:
   - Data/hora de registro (`Icons.schedule`)
   - Coordenadas geográficas formatadas com **5 casas decimais** (`Icons.location_on_outlined`)
   - Identificador `Registro #<id>` quando `idOcorrencia > 0`
4. **Caixa da Descrição**:
   - Fundo `#F8FAFC` com borda `#E2E8F0` exibindo `ocorrencia.descricao`.
5. **Galeria Horizontal (`ListView.separated`)**:
   - Se `fotos` estiver vazia: exibe bloco informativo `"Nenhuma foto disponível para este registro."` (com `Flexible` para evitar overflow).
   - Se houver fotos: `SizedBox(height: 152)` com miniaturas (`190x152`, borda arredondada `12`) carregadas diretamente do S3 via `Image.network`:
     - `loadingBuilder`: spinner com progresso percentual quando `expectedTotalBytes != null`.
     - `errorBuilder`: ícone `Icons.broken_image_outlined` + `"Falha ao carregar foto"`.
     - Ícone discreto de lupa (`Icons.zoom_in`) indicando interatividade.
6. **Zoom em Tela Cheia**:
   - Ao tocar em qualquer miniatura, abre `Dialog.fullscreen` com fundo preto (`Colors.black`), botão de fechar no canto superior direito (`SafeArea`) e `InteractiveViewer(minScale: 0.8, maxScale: 5.0)` envolvendo `Image.network` da foto em alta resolução.

---

## Notas Relacionadas
- [[Mapa Principal (MapaPrincipalScreen)]]
- [[Contrato da API REST (EC2)]]
- [[Modelos e Configuracao]]
