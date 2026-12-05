# EcoMapeia 1.0

![Versão](https://img.shields.io/badge/vers%C3%A3o-1.0-1B5E20)
![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.x-0175C2?logo=dart&logoColor=white)
![Material 3](https://img.shields.io/badge/UI-Material%203-2E7D32)
![Segurança](https://img.shields.io/badge/AppSec-OWASP%20MASVS-15803D)

Aplicativo móvel colaborativo voltado à **Cidadania Digital**, **Informação Geográfica Voluntária (VGI)** e **zeladoria participativa** para o monitoramento de focos de descarte irregular de resíduos sólidos em **ambientes urbanos**.

O projeto alia georreferenciamento automático, evidência fotográfica, educação ambiental sob a perspectiva de **Saúde Única (*One Health*)** e validação comunitária sem viés, em conformidade com a **ABNT NBR 10.004**, a **Política Nacional de Resíduos Sólidos (Lei nº 12.305/2010)** e a **LGPD (Lei nº 13.709/2018)**.

---

## Sumário

- [Visão Geral e Propósito](#visão-geral-e-propósito)
- [Principais Funcionalidades](#principais-funcionalidades)
- [Arquitetura do Sistema](#arquitetura-do-sistema)
- [Estrutura do Repositório](#estrutura-do-repositório)
- [Segurança e Privacidade (OWASP MASVS & LGPD)](#segurança-e-privacidade-owasp-masvs--lgpd)
- [Tecnologias Utilizadas](#tecnologias-utilizadas)
- [Como Executar e Compilar](#como-executar-e-compilar)

---

## Visão Geral e Propósito

O descarte irregular de resíduos sólidos em ambientes urbanos compromete a drenagem pluvial, favorece a proliferação de vetores de interesse sanitário e expõe moradores e trabalhadores da coleta a riscos químicos, físicos e biológicos.

O **EcoMapeia 1.0** oferece uma interface acessível e sem barreira inicial de cadastro para que qualquer cidadão explore o mapa de ocorrências urbanas, consulte orientações educativas sobre manejo seguro de resíduos e colabore — mediante autenticação sob demanda — com novos registros georreferenciados e validação comunitária de limpeza.

---

## Principais Funcionalidades

- **Mapa Urbano Interativo de Acesso Livre:** abertura direta no mapa (*OpenStreetMap*) em modo visitante, com marcadores codificados por cor e ícone segundo o potencial de risco sanitário.
- **Registro Rápido de Ocorrência (Regra dos 3 Cliques):** captura automática de coordenadas GPS (bloqueadas contra edição manual), registro fotográfico por câmera nativa e seleção manual entre as 5 categorias oficiais de resíduos.
- **Classificação Semiótica e Alerta Sanitário (ABNT NBR 10.004):** categorização em *Biológico/Perigoso*, *Entulho/Volumosos*, *Sucata/Metais*, *Eletrônico* e *Orgânico/Domiciliar*, com alerta destacado de segurança e uso de EPI para resíduos de alto risco.
- **Validação Comunitária Anti-Viés:** cidadãos autenticados informam se o foco permanece no local ou já foi recolhido, exibindo apenas a confirmação individual do próprio usuário — **nunca** contadores ou porcentagens públicas que induzam efeito manada.
- **Autenticação Sob Demanda e Perfil Cidadão:** cadastro enxuto alinhado à LGPD (apenas nome, e-mail e senha forte com verificação em tempo real) e histórico pessoal em *Minha Conta*.
- **Guia Educativo e Canais Públicos:** orientações detalhadas sobre Saúde Única, saúde ocupacional de garis e catadores, logística reversa e atalhos para canais municipais de atendimento (`156`).

---

## Arquitetura do Sistema

```mermaid
flowchart LR
    C["Visitante / Cidadão Autenticado"] --> UI["App Mobile Flutter\n(EcoMapeia 1.0)"]
    UI --> VAL["SegurancaValidators\n(Anti-Fake GPS, Limites e Sanitização)"]
    UI --> SEC["FlutterSecureStorage\n(Android Keystore AES-GCM)"]
    UI <-->|"REST JSON / Multipart UTF-8"| API["API REST\n(AWS EC2)"]
    API <-->|"Evidências Fotográficas"| S3["Amazon S3"]
```

---

## Estrutura do Repositório

```text
tcc-ecomapeia/
├── app_zeladoria_feira/                 # Código-fonte do aplicativo móvel Flutter
│   ├── android/                         # Configurações nativas Android, manifesto e ícones
│   ├── assets/icon/                     # Identidade visual temática do EcoMapeia
│   ├── lib/
│   │   ├── config/                      # Configuração centralizada de endpoints da API REST
│   │   ├── constants/                   # Taxonomia semiótica ABNT NBR 10.004 e textos educativos
│   │   ├── models/                      # Modelos de domínio e serialização defensiva
│   │   ├── screens/                     # Telas (Mapa, Autenticação, Conta, Ajuda e Contatos)
│   │   ├── services/                    # Serviços HTTP autenticados e gestão segura de sessão
│   │   ├── utils/                       # Validadores de segurança, GPS, upload e sanitização
│   │   └── widgets/                     # Componentes modulares (Drawer e Bottom Sheets)
│   ├── test/                            # Suítes automatizadas (unitários, widgets e segurança)
│   └── vault/                           # Documentação arquitetural interligada (Obsidian)
├── docs/                                # Documentação complementar e material de apresentação
│   ├── apresentacao/                    # Material visual de apresentação acadêmica
│   └── recursos_ecomapeia.txt          # Inventário detalhado de recursos e evoluções
├── releases/                            # Diretório local para pacotes APK gerados (ignorado no Git)
├── .gitignore                           # Proteção contra versionamento de chaves e artefatos de build
└── README.md                            # Documentação principal do repositório
```

---

## Segurança e Privacidade (OWASP MASVS & LGPD)

- **Armazenamento Criptografado (`MASVS-STORAGE`):** tokens JWT e dados de sessão armazenados via `FlutterSecureStorage` no *Android Keystore*, com desativação de backup não autorizado no Android (`allowBackup="false"`).
- **Minimização de Dados (`LGPD`):** coleta restrita ao mínimo necessário para autenticação e prevenção de abuso (nome, e-mail e senha), sem solicitação de CPF, telefone ou endereço residencial.
- **Integridade Geográfica e de Upload:** bloqueio automático de localizações simuladas (*Fake GPS* via `position.isMocked`), rejeição de coordenadas nulas/fora de faixa e validação física de imagens (`<= 5 MB`, formatos `.jpg`, `.jpeg`, `.png` e `.webp`).
- **Resiliência e Controle de Acesso (`MASVS-AUTH` / `MASVS-CODE`):** limpeza imediata de sessão e estado em memória ao receber `HTTP 401`, proteção contra *double-tap* concorrente, sanitização de mensagens de erro do servidor e *whitelist* estrita para esquemas externos (`tel:` e `mailto:`).

---

## Tecnologias Utilizadas

| Camada | Tecnologias |
| :--- | :--- |
| **Framework Mobile** | Flutter `3.x` / Dart `3.x` (Material Design 3) |
| ** Cartografia & GPS** | `flutter_map` (OpenStreetMap), `latlong2`, `geolocator` |
| **Câmera & Mídia** | `image_picker`, armazenamento remoto em Amazon S3 |
| **Rede & Segurança** | `http` (REST / Multipart UTF-8), `flutter_secure_storage` |
| **Qualidade & Testes** | `flutter_test`, `flutter_lints`, suíte dedicada AppSec (`security_test.dart`) |

---

## Como Executar e Compilar

### Pré-requisitos
- Flutter SDK `3.x` instalado e configurado
- Dispositivo físico Android (com depuração USB e GPS ativos) ou emulador Android

### 1. Instalar dependências e validar qualidade estática
```bash
cd app_zeladoria_feira
flutter pub get
flutter analyze
flutter test
```

### 2. Executar em modo desenvolvimento
```bash
flutter run
```

### 3. Gerar o APK de Release (`EcoMapeia 1.0`)
```bash
flutter build apk --release --build-name=1.0 --build-number=1
```
O pacote compilado é gerado em `app_zeladoria_feira/build/app/outputs/flutter-apk/app-release.apk` (e copiado localmente para `releases/EcoMapeia-1.0.apk`).
