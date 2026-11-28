---
tags:
  - ecomapeia
  - runbook
  - android
  - usb
  - troubleshooting
setor: qualidade-e-operacao
atualizado_em: 2026-11-28
---

# Runbook — Executar, Depurar e Validar no Celular

Voltar ao índice: [[00 - EcoMapeia (MOC)]]

---

## 1. Checklist Pré-Execução

1. **Verificar API na AWS EC2**:
   - Abra `http://18.191.141.97:8000/ocorrencias` no navegador do PC (ou use `curl.exe http://18.191.141.97:8000/ocorrencias`) para garantir que o processo do backend (ex: `nohup`) está respondendo HTTP `200`.
2. **Preparar o smartphone Android**:
   - Ativar **Opções do desenvolvedor** → **Depuração USB**.
   - Conectar o cabo USB e aceitar a solicitação *"Permitir depuração USB"* na tela do celular.
   - Manter o **GPS / Localização** ligado e o celular conectado à internet (Wi-Fi ou 4G).

---

## 2. Comandos de Terminal (PowerShell)

Entre na pasta do projeto Flutter e verifique o dispositivo conectado:

```powershell
cd C:\Users\Ender\Documents\vscode\Tcc\tcc-ecomapeia\app_zeladoria_feira
C:\Users\Ender\develop\flutter\bin\flutter.bat devices
C:\Users\Ender\develop\flutter\bin\flutter.bat run
```

> [!tip] Se adicionar o Flutter ao `PATH` do Windows
> Após incluir `C:\Users\Ender\develop\flutter\bin` no `PATH`, os comandos simplificam para `flutter devices` e `flutter run`.

### Comandos de Manutenção Úteis
```powershell
# Atualizar pacotes
C:\Users\Ender\develop\flutter\bin\flutter.bat pub get

# Análise estática
C:\Users\Ender\develop\flutter\bin\flutter.bat analyze

# Rodar toda a suíte de testes
C:\Users\Ender\develop\flutter\bin\flutter.bat test

# Gerar APK de entrega/instalação direta
C:\Users\Ender\develop\flutter\bin\flutter.bat build apk --release
```

### APK de Release Já Gerado
- **Caminho**: `app_zeladoria_feira/build/app/outputs/flutter-apk/app-release.apk`
- **Tamanho**: `49,33 MB` (`51.725.572` bytes)
- **SHA-256**: `1924ED645A21FBD5334BA3FE706B0FC95FE2101B109C30729D7E16AB4873243D`
- **Como instalar em qualquer Android**:
  1. **Sem cabo USB**: envie o arquivo `app-release.apk` para o celular (Google Drive, WhatsApp, Telegram ou cabo de transferência de arquivos), toque nele no gerenciador de arquivos e autorize *"Instalar apps desconhecidos"*. Se o Google Play Protect avisar sobre desenvolvedor não reconhecido (por estar assinado com chave de debug local), toque em *"Mais detalhes"* → *"Instalar assim mesmo"*.
  2. **Via ADB (USB)**:
     ```powershell
     C:\Users\Ender\AppData\Local\Android\Sdk\platform-tools\adb.exe install -r app_zeladoria_feira\build\app\outputs\flutter-apk\app-release.apk
     ```

---

## 3. Roteiro de Validação em Campo (e Capturas do Capítulo 5 do TCC)

1. **Tela Principal**: confirmar mapa centrado em Feira de Santana, marcadores carregados da AWS e abertura do diálogo de legenda semiótica (`Icons.info_outline`).
2. **Botão Minha Localização (`Icons.my_location`)**: conceder permissão de localização e conferir o ponto azul + centralização em zoom `16.0`.
3. **Fluxo 3 Cliques (`"Denunciar Foco"`)**:
   - Tirar foto real pela câmera nativa.
   - Conferir caixa cinza travada `"GPS Automático: <lat>, <lng>"` com cadeado.
   - Selecionar uma das 5 categorias manualmente.
   - Testar envio com e sem observação preenchida.
   - Confirmar `SnackBar` verde `"Denúncia registrada com sucesso!"`, recarregamento da AWS e novo marcador no mapa.
4. **Detalhes e Evidência no S3**:
   - Tocar no marcador recém-criado.
   - Conferir categoria, subtítulo NBR, badge de status, coordenadas (5 casas) e miniatura carregada do S3.
   - Tocar na foto para abrir em tela cheia e testar gesto de pinça (`InteractiveViewer`).

---

## 4. Troubleshooting Rápido

| Sintoma | Causa Provável | Solução |
| :--- | :--- | :--- |
| Erro de rede / timeout logo ao abrir | Backend EC2 parado, porta `8000` fechada no Security Group ou celular sem internet | Testar `http://18.191.141.97:8000/ocorrencias` no navegador; checar processo `nohup` na EC2 |
| `CLEARTEXT communication not permitted` | Falta de `usesCleartextTraffic` | Já configurado em [[Configuracao Android e Permissoes]]; faça `flutter clean` + rebuild se instalou versão antiga |
| `Building with plugins requires symlink support` | Pasta `windows/` recriada sem Modo de Desenvolvedor | Garantir que não existam pastas `windows/` ou `linux/`, ou habilitar Modo de Desenvolvedor no Windows |
| Foto falha ao carregar no detalhe | URL do S3 expirada/inválida ou aparelho offline | Conferir `fotos` retornado no `GET /ocorrencias` e conectividade HTTPS do celular |
| GPS demora ou retorna erro | Local fechado sem sinal GPS ou permissão negada | Testar próximo a janela/ambiente aberto ou tocar em `Configurar`/`Abrir ajustes` na `SnackBar` |

---

## Notas Relacionadas
- [[Contrato da API REST (EC2)]]
- [[Configuracao Android e Permissoes]]
- [[Testes Automatizados e Analise Estatica]]
