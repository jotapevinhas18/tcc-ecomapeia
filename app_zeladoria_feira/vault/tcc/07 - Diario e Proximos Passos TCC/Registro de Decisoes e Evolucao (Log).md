---
tags:
  - ecomapeia
  - adr
  - decisoes
  - evolucao
  - tcc
setor: diario-e-tcc
atualizado_em: 2026-11-28
---

# Registro de Decisões e Evolução (Log)

Voltar ao índice: [[00 - EcoMapeia (MOC)]]

---

## Decisões Técnicas Registradas (28/11/2026)

1. **Adoção de `package:material_ui/material_ui.dart` em vez de `package:flutter/material.dart`**
   - *Contexto*: O SDK instalado é o Flutter `3.50.1`, onde `package:flutter/material.dart` possui anotação `@Deprecated` desde após a `v3.47.0-0.0.pre`.
   - *Decisão*: Padronizar todos os imports em `package:material_ui/material_ui.dart` e usar `Color.withValues(alpha: ...)` no lugar de `withOpacity(...)`.
   - *Resultado*: `flutter analyze` limpo sem nenhum aviso de depreciação.

2. **Remoção das pastas de desktop (`windows/` e `linux/`)**
   - *Contexto*: `flutter pub get` retornava `Building with plugins requires symlink support` no Windows sem Modo de Desenvolvedor ativado.
   - *Decisão*: Manter os alvos móveis e web do template sem `windows/` e `linux/`, já que o escopo é o aplicativo Android.
   - *Resultado*: `flutter pub get` passou a concluir com código `0`.

3. **Envio explícito de `MediaType` no campo `foto`**
   - *Contexto*: `http.MultipartFile.fromPath` assume `application/octet-stream` por padrão se `contentType` não for informado.
   - *Decisão*: Inferir `image/jpeg`, `image/png`, `image/webp` ou `image/heic` via `http.MediaType` (reexportado por `package:http/http.dart`) em `OcorrenciaService._inferirMediaType`.

4. **Prevenção de `RenderFlex overflow` e colisão de FABs**
   - *Contexto*: Durante o widget test com fonte `Ahem`, a mensagem vazia da galeria em `DetalhesOcorrenciaSheet` acusou overflow horizontal de 79px; além disso, o botão secundário de GPS podia se aproximar do FAB estendido em telas estreitas.
   - *Decisão*: Envolver textos dentro de `Row` com `Flexible` (`detalhes_ocorrencia_sheet.dart`, `nova_denuncia_sheet.dart`, `mapa_principal_screen.dart`) e posicionar o botão `Icons.my_location` em `right: 0, bottom: 72` acima da faixa do `"Denunciar Foco"`.

5. **Isolamento de I/O vs `FakeAsync` nos testes**
   - *Contexto*: Testar `NovaDenunciaSheet` com `MultipartFile.fromPath` dentro de `testWidgets` gerava corrida entre stream `dart:io` e o timer de 20s no `FakeAsync`, além de lock de arquivo temporário (`errno = 32`) no Windows.
   - *Decisão*: Manter o teste real de `MultipartFile.fromPath` + `MockClient.streaming` em `test/ocorrencia_service_test.dart` (fora de `FakeAsync`) e usar `_FakeOcorrenciaService` em `test/widget_test.dart` para validar a interface e o fluxo do modal.

6. **Geração do APK universal de Release (`app-release.apk`)**
   - *Contexto*: Compilação `flutter build apk --release` executada em `28/11/2026`.
   - *Resultado*: O Gradle instalou automaticamente `Android SDK 35/36`, `NDK 28.2.13676358` e `CMake 3.22.1`, aplicou tree-shaking de 99,7% nas fontes de ícones e gerou `build/app/outputs/flutter-apk/app-release.apk` (`49,33 MB`).

---

## Próximos Passos do TCC

- [ ] Confirmar servidor da AWS EC2 online (`http://18.191.141.97:8000/ocorrencias`).
- [ ] Rodar `flutter run` no aparelho físico Android conectado via USB.
- [ ] Executar o roteiro de validação em campo em [[Runbook - Executar, Depurar e Validar no Celular]].
- [ ] Coletar capturas de tela (Figuras do Capítulo 5 do TCC: mapa principal, formulário da regra dos 3 cliques e detalhes com foto do S3).
- [ ] Revisar se `chave-tcc.pem` deve ser removida ou adicionada ao `.gitignore` antes de subir o repositório para remoto público.
