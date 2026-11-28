---
tags:
  - ecomapeia
  - ui
  - fluxo-denuncia
  - regra-3-cliques
  - gps
  - camera
setor: telas-e-fluxos
arquivos_fonte:
  - app_zeladoria_feira/lib/screens/mapa_principal_screen.dart
  - app_zeladoria_feira/lib/widgets/nova_denuncia_sheet.dart
atualizado_em: 2026-11-28
---

# Fluxo de Nova Denúncia — Regra dos 3 Cliques

Voltar ao índice: [[00 - EcoMapeia (MOC)]]

Arquivos de origem:
- Orquestração: `app_zeladoria_feira/lib/screens/mapa_principal_screen.dart` (`_iniciarFluxoDenuncia`)
- Modal de confirmação: `app_zeladoria_feira/lib/widgets/nova_denuncia_sheet.dart` (`NovaDenunciaSheet`)

---

## Diagrama do Fluxo Completo

```mermaid
flowchart TD
    A["1. Toque em 'Denunciar Foco'"] --> B{"GPS ativo e\npermissao OK?"}
    B -- "Nao" --> C["Exibe SnackBar explicativa\n(com atalho para Ajustes)"]
    B -- "Sim" --> D["Captura Position\nLocationAccuracy.high (15s)"]
    D --> E["Abre camera nativa\n(imageQuality: 70, maxWidth: 1600)"]
    E --> F{"Usuario tirou\na foto?"}
    F -- "Cancelou (null)" --> G["Retorna ao mapa sem erro"]
    F -- "Tirou foto" --> H["Abre NovaDenunciaSheet"]
    H --> I["2. Seleciona categoria\nABNT NBR 10.004 (+ obs opcional)"]
    I --> J["3. Toca em 'ENVIAR DENUNCIA'"]
    J --> K{"POST /ocorrencias\nHTTP 200/201?"}
    K -- "Erro" --> L["Mostra alerta vermelho no modal\n(mantem foto e campos para retry)"]
    K -- "Sucesso" --> M["Fecha modal + SnackBar verde\nRecarrega GET /ocorrencias\nMove mapa para ponto (zoom 16)"]
```

---

## Detalhamento Técnico das Etapas

### Etapa 1 — Validação de GPS e Câmera (`MapaPrincipalScreen`)
1. `Geolocator.isLocationServiceEnabled()` verifica se o serviço de localização do aparelho está ligado.
2. `Geolocator.checkPermission()` / `requestPermission()` trata `denied` e `deniedForever` sem travar o app.
3. `Geolocator.getCurrentPosition` usa `LocationAccuracy.high` e `timeLimit: Duration(seconds: 15)`.
4. `ImagePicker().pickImage(source: ImageSource.camera, imageQuality: 70, maxWidth: 1600)` comprime a imagem para upload rápido em rede móvel 4G.
5. Se `fotoCapturada == null`, retorna ao mapa silenciosamente.

### Etapa 2 — Formulário `NovaDenunciaSheet`
- **Prévia da foto**: `Image.file` com cantos arredondados (`height: 190`) e pílula `"Tirar outra foto"` no canto inferior direito da imagem.
- **Caixa GPS bloqueada**: container cinza (`#F1F5F9`) não editável com ícone `Icons.gps_fixed` verde (`#15803D`), texto `"GPS Automático: <lat>, <lng>"` (5 casas decimais) e cadeado `Icons.lock`.
- **Seletor manual das 5 categorias**: nenhuma categoria vem pré-selecionada (evita erro ou viés). Se o usuário tentar enviar sem escolher, um banner de erro inline solicita a seleção manual.
- **Campo opcional**: `"Observação (ex: próximo ao poste, terreno baldio)"`. Se deixado em branco, o serviço envia `"Foco de descarte irregular reportado via aplicativo"`.
- **Proteção contra duplo envio e fechamento acidental**:
  - Durante `_enviando == true`: botão fica desabilitado exibindo spinner + `"ENVIANDO DENÚNCIA..."`.
  - `PopScope(canPop: !_enviando)` impede fechar o modal pelo botão Voltar do Android no meio do upload.
  - Padding reativo ao teclado via `MediaQuery.viewInsetsOf(context).bottom`.

### Etapa 3 — Pós-envio
Ao retornar `true` do modal:
1. Exibe `SnackBar` verde `"Denúncia registrada com sucesso!"`.
2. Recarrega marcadores via `GET /ocorrencias`.
3. Centraliza o mapa na coordenada recém-cadastrada com zoom `16.0`.

---

## Notas Relacionadas
- [[Mapa Principal (MapaPrincipalScreen)]]
- [[Camada de Servico HTTP]]
- [[Classificacao Semiotica (ABNT NBR 10004)]]
