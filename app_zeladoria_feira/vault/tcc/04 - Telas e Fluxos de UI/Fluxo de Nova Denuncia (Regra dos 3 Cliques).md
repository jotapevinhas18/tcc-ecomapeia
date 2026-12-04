---
tags:
  - ecomapeia
  - ui
  - fluxo-denuncia
  - regra-3-cliques
  - jwt
setor: telas-e-fluxos
arquivos_fonte:
  - app_zeladoria_feira/lib/screens/mapa_principal_screen.dart
  - app_zeladoria_feira/lib/widgets/nova_denuncia_sheet.dart
atualizado_em: 2026-12-04
---

# Fluxo de Nova Denúncia — Regra dos 3 Cliques + Auth Sob Demanda

Voltar ao índice: [[00 - EcoMapeia (MOC)]]

Arquivos de origem:
- `app_zeladoria_feira/lib/screens/mapa_principal_screen.dart` (`_iniciarFluxoDenuncia`)
- `app_zeladoria_feira/lib/widgets/nova_denuncia_sheet.dart` (`NovaDenunciaSheet`, enum `ResultadoNovaDenuncia`)

---

## Diagrama Atualizado do Fluxo

```mermaid
flowchart TD
    A["Toque em 'Denunciar Foco'"] --> AUTH{"authService.isLoggedIn?"}
    AUTH -- "Nao (Visitante)" --> LOGIN["Abre AuthScreen com banner contextual"]
    LOGIN --> LOGIN_OK{"Autenticou?"}
    LOGIN_OK -- "Cancelou" --> FIM0["Permanece no mapa"]
    LOGIN_OK -- "Sim" --> GPS
    AUTH -- "Sim" --> GPS{"GPS ativo e\npermissao OK?"}
    GPS -- "Nao" --> ERR_GPS["SnackBar explicativa"]
    GPS -- "Sim" --> CAM["Captura GPS alta precisao +\nCamera nativa (quality 70, maxWidth 1600)"]
    CAM --> FOTO_OK{"Foto capturada?"}
    FOTO_OK -- "Cancelou" --> FIM0
    FOTO_OK -- "Sim" --> SHEET["Abre NovaDenunciaSheet\n(GPS travado + 5 categorias + obs)"]
    SHEET --> POST["POST /ocorrencias (Bearer JWT)"]
    POST -- "HTTP 401" --> EXP["ResultadoNovaDenuncia.sessaoExpirada\nLogout + SnackBar + redireciona AuthScreen"]
    POST -- "HTTP 200/201" --> OK["ResultadoNovaDenuncia.enviada\nSnackBar verde + recarrega mapa + zoom 16"]
```

---

## Pontos-Chave da Implementação

- **Interceptação sem atrito**: visitantes não enfrentam tela de login ao abrir o app; se decidirem denunciar, autenticam-se uma única vez e já caem direto na captura de GPS + câmera sem precisar tocar em `"Denunciar Foco"` de novo.
- **Integridade geográfica**: coordenadas exibidas em caixa cinza bloqueada (`Icons.gps_fixed` + `Icons.lock`).
- **Retorno tipado (`ResultadoNovaDenuncia`)**: diferencia envio bem-sucedido (`enviada`), cancelamento (`null`) e expiração de token (`sessaoExpirada` em caso de `HTTP 401`).

---

## Notas Relacionadas
- [[Mapa Principal (MapaPrincipalScreen)]]
- [[Autenticacao, Drawer e Telas Complementares]]
- [[Camada de Servico HTTP]]
