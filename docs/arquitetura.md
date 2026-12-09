# Arquitetura do EcoMapeia 1.0

Este documento descreve a organização técnica do módulo Flutter localizado em `app_zeladoria_feira/`.

## Visão Geral das Camadas (`lib/`)

| Diretório | Responsabilidade | Principais Arquivos |
| :--- | :--- | :--- |
| `lib/` | Ponto de entrada e gate inicial de onboarding | `main.dart` |
| `lib/config/` | URLs da API REST e timeout HTTP | `api_config.dart` |
| `lib/constants/` | Catálogo imutável das 5 categorias de resíduos (ABNT NBR 10.004) e textos educativos | `categorias_residuos.dart` |
| `lib/models/` | Modelos imutáveis com parsing defensivo e sanitização | `ocorrencia_model.dart`, `usuario_model.dart` |
| `lib/services/` | Comunicação HTTP, sessão criptografada e preferências locais | `auth_service.dart`, `ocorrencia_service.dart`, `onboarding_service.dart`, `configuracoes_service.dart` |
| `lib/utils/` | Validadores centralizados (entrada, GPS, upload, URLs e erros) | `seguranca_validators.dart` |
| `lib/screens/` | Telas principais, shell de 4 abas e telas auxiliares | `eco_mapeia_shell_screen.dart`, `sobre_onboarding_screen.dart`, `auth_screen.dart`, `conta_screen.dart`, `ajuda_screen.dart`, `contatos_screen.dart`, `mapa_principal_screen.dart` |
| `lib/screens/tabs/` | As 4 abas do shell principal | `inicio_tab.dart`, `mapa_tab.dart`, `historico_tab.dart`, `configuracoes_tab.dart` |
| `lib/widgets/` | Componentes reutilizáveis e bottom sheets | `eco_header_curvo.dart`, `nova_denuncia_sheet.dart`, `detalhes_ocorrencia_sheet.dart`, `app_drawer.dart` |

## Fluxo de Inicialização e Navegação

```mermaid
flowchart TD
    A["main.dart (EcoMapeiaApp)"] --> B{"onboarding_visto_v1\n(SharedPreferences)"}
    B -- "false / ausente" --> C["SobreOnboardingScreen\n(3 slides — primeiro acesso)"]
    C -- "Pular / Começar\n(salva flag = true)" --> D["EcoMapeiaShellScreen\n(4 Abas Inferiores)"]
    B -- "true" --> D

    D --> T1["Aba 1: Início\n(Mapa resumo + CTA + 4 atalhos)"]
    D --> T2["Aba 2: Mapa\n(Busca + legenda interativa + GPS)"]
    D --> T3["Aba 3: Histórico\n(Todas | Minhas | Validadas)"]
    D --> T4["Aba 4: Configurações\n(Perfil + Switches + LGPD + Sobre)"]

    T1 --> S1["NovaDenunciaSheet / AuthScreen"]
    T2 --> S1
    T1 --> S2["AjudaScreen / ContatosScreen / ContaScreen / SobreOnboardingScreen"]
    T4 --> S2
    T3 --> S3["DetalhesOcorrenciaSheet"]
```

## Gestão de Estado Compartilhado

- **`EcoMapeiaShellScreen`** centraliza uma única instância de `AuthService` (`ChangeNotifier`), `OcorrenciaService`, `ConfiguracoesService`, lista de ocorrências, ocorrências do usuário (`minhasOcorrencias`) e posição GPS (`LatLng?`).
- As 4 abas são mantidas em `IndexedStack` dentro de uma hierarquia única no `LayoutBuilder`, preservando filtros, busca e aba ativa tanto ao alternar entre abas quanto ao redimensionar a janela no Chrome Web.
- O carregamento de dados utiliza um contador monotônico (`_versaoCarga`) para descartar respostas atrasadas em caso de login/logout concorrente, evitando vazamento de `meuVoto` entre sessões.
- O controle `_processandoAcao` protege ações assíncronas críticas contra duplo clique (*double-tap*), incluindo **Registrar Ocorrência**, centralização GPS e **Sair da Conta**.

## Responsividade (Android + Chrome Web)

- Em dispositivos móveis (`largura <= 560px` no shell; `<= 500px` no onboarding): ocupa 100% da tela respeitando `SafeArea`.
- Em telas largas/desktop (Chrome Web): centraliza a interface em uma moldura mobile proporcional (`maxWidth: 430–440px`, `maxHeight: 840–860px`) sobre fundo verde suave (`#E5F3E8`), evitando distorção de cards e ilustrações.
- Todos os `showModalBottomSheet` usam `isScrollControlled: true`, `useSafeArea: true` e `SingleChildScrollView` para suportar telas compactas (`320×568`) e escalas de fonte ampliadas (`1.5x`–`2.0x`).

## Compatibilidade Legada

- `MapaPrincipalScreen` e `AppDrawer` permanecem funcionais e preservados no código-fonte para retrocompatibilidade com a suíte de testes de segurança e widgets existentes. O ponto de entrada em produção (`main.dart`) utiliza `EcoMapeiaShellScreen`.
