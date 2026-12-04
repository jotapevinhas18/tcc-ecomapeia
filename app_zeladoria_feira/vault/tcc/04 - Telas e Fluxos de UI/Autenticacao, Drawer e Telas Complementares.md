---
tags:
  - ecomapeia
  - auth
  - drawer
  - conta
  - ajuda
  - contatos
setor: telas-e-fluxos
atualizado_em: 2026-12-04
---

# Autenticação, Drawer e Telas Complementares

Voltar ao índice: [[00 - EcoMapeia (MOC)]]

---

## 1. Menu Lateral (`lib/widgets/app_drawer.dart`)
- **Modo Visitante**: exibe ícone genérico, título `"Modo Visitante"`, subtítulo `"Você pode explorar o mapa livremente"` e botão `"Entrar ou Criar Conta"`.
- **Modo Logado**: avatar circular com iniciais (`UsuarioModel.iniciais`), `nome`, `email` e rodapé com `"Sair da conta"` (com diálogo de confirmação; limpa `SharedPreferences` e recarrega o mapa sem token).
- **Itens**: *Mapa de Focos*, *Minha Conta*, *Ajuda e Categorias*, *Contatos Úteis* e *Sobre o EcoMapeia* (diálogo sobre VGI e Saúde Única).

## 2. Login e Cadastro (`lib/screens/auth_screen.dart`)
- Abas **"Entrar"** e **"Criar Conta"** em Material 3 (`#1B5E20`).
- Suporta banner contextual no topo (ex.: quando acionado pelo botão `"Denunciar Foco"`).
- Cadastro enxuto (LGPD): apenas `Nome completo` (mín. 3), `E-mail`, `Senha` e `Confirmar senha`.
- **Política de Senha Forte no Cadastro (`AuthScreen.validarSenhaCadastro`)**:
  - Exige no mínimo **8 caracteres**, ao menos **1 letra maiúscula**, **1 letra minúscula** e **1 caractere especial** (ex.: `@, #, !, _`), com checklist visual interativo em tempo real abaixo do campo.
  - **Retrocompatibilidade no Login (*Entrar*)**: a aba **Entrar** verifica apenas que o campo de senha não esteja vazio, garantindo que contas antigas criadas antes dessa política continuem acessando normalmente.

## 3. Minha Conta e Histórico (`lib/screens/conta_screen.dart`)
- Card superior com avatar de iniciais, dados do cidadão e botão `"Sair"`.
- Seção **"Minhas Denúncias"** (`GET /ocorrencias/minhas`) com `RefreshIndicator`, estados de carregamento/erro/vazio, miniatura S3 e `StatusColetaBadge` (`PENDENTE` âmbar, `EM ROTA DE COLETA` azul, `RECOLHIDO` verde).

## 4. Guia Educativo (`lib/screens/ajuda_screen.dart`)
- Introdução sobre **Saúde Única** e 5 `ExpansionTile`s detalhando exemplos, diferenciação, riscos ambientais/saúde pública, riscos ocupacionais e orientações da ABNT NBR 10.004 / Lei nº 12.305/2010, além do card *"Boas práticas ao denunciar"*.

## 5. Contatos Úteis (`lib/screens/contatos_screen.dart`)
- Cards dos canais públicos de Feira de Santana (**Fala Feira 156**, **SESP**, **Vigilância Sanitária/Zoonoses**, **Pontos de Entrega Voluntária**) e suporte do projeto (`contato@ecomapeia.feira.br`), integrados a `url_launcher` com fallback seguro para área de transferência (`Clipboard`).

---

## Notas Relacionadas
- [[Mapa Principal (MapaPrincipalScreen)]]
- [[Detalhes da Ocorrencia e Galeria S3]]
- [[Regras de Escopo e Limites do MVP]]
