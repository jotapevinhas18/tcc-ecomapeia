---
tags:
  - ecomapeia
  - escopo
  - lgpd
  - anti-vies
  - tcc
setor: escopo-e-regras
status: atualizado
atualizado_em: 2026-12-04
---

# Regras de Escopo e Limites do Aplicativo

Voltar ao índice: [[00 - EcoMapeia (MOC)]]

---

## Diretrizes Obrigatórias de Produto e Ética

1. **Sem barreira de login na abertura**: o aplicativo abre diretamente em [[Mapa Principal (MapaPrincipalScreen)]] no *Modo Visitante*. A autenticação (`AuthScreen`) é solicitada apenas sob demanda (ao tocar em `"Denunciar Foco"` ou acessar `"Minha Conta"`).
2. **Regra Anti-Viés (Validação Comunitária Cega)**:
   - **Proibido** exibir contadores públicos de votos, porcentagens ou número de confirmações de terceiros em qualquer tela.
   - Em [[Detalhes da Ocorrencia e Galeria S3]], exibe-se exclusivamente o status individual do voto do próprio usuário autenticado (`"COLETADO"` ou `"PRESENTE"`), limitado a 1 voto por conta por ocorrência.
3. **Privacidade e Minimização de Dados (LGPD) + Segurança de Credenciais**:
   - O cadastro coleta **apenas** `Nome completo`, `E-mail` e `Senha` (com confirmação).
   - Novas senhas exigem mínimo de **8 caracteres**, com letra maiúscula, letra minúscula e caractere especial; contas antigas permanecem com login liberado sem bloqueio retroativo.
   - **Proibido** solicitar CPF, telefone ou endereço residencial.
4. **Fronteiras Rígidas de Escopo**:
   - Sem criação/alteração de backend Python neste repositório e sem dados mockados fixos no app.
   - Sem painel administrativo (ADM), sem roteirização de caminhões e sem IA/visão computacional.
   - Interface 100% em Português do Brasil (pt-BR) e código Dart limpo **sem comentários inline**.

---

## Notas Relacionadas
- [[Autenticacao, Drawer e Telas Complementares]]
- [[Detalhes da Ocorrencia e Galeria S3]]
- [[Contrato da API REST (EC2)]]
