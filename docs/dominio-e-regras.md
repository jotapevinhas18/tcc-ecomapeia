# Domínio, Identidade e Regras de Negócio — EcoMapeia 1.0

Este documento registra o contexto real do produto **EcoMapeia 1.0** (Trabalho de Conclusão de Curso — UNIFAN, `br.edu.unifan.tcc.app_zeladoria_feira`), sua identidade visual e as regras de negócio obrigatórias.

## Propósito do Produto

O **EcoMapeia 1.0** é um aplicativo móvel colaborativo de **Cidadania Digital**, **Informação Geográfica Voluntária (VGI)** e **zeladoria participativa** voltado ao monitoramento de focos de descarte irregular de resíduos sólidos em ambientes urbanos (com foco inicial urbano em Feira de Santana – BA e escopo aplicável a qualquer cidade).

Ele combina georreferenciamento automático, evidência fotográfica, educação ambiental sob a perspectiva de **Saúde Única (*One Health* — Pessoas, Animais e Meio Ambiente)** e validação comunitária sem viés.

## Identidade Visual e Design Tokens

- **Marca:** `EcoMapeia` (pino branco/verde de geolocalização integrado a folha ecológica; logo oficial em `app_zeladoria_feira/assets/icon/ecomapeia_logo.png`).
- **Slogan:** *"Mapeando hoje, por uma cidade mais limpa!"* / *"Mapeando por uma cidade mais limpa!"*
- **Paleta principal (`EcoThemeTokens`):**
  - Verde-floresta primário: `#1B5E20` (cabeçalhos, abas ativas, botões e switches)
  - Verde-escuro cabeçalho/CTA: `#10491E` / `#14532D`
  - Destaque da marca (`Mapeia`): `#84E157`
  - Superfícies suaves: `#F3F7F3` (fundo), `#E6F4E7` (atalhos rápidos), `#EAF7EC` (onboarding), `#FFFFFF` (cards)
  - Tipografia de alto contraste: `#163A24` (títulos) e `#4B6354` (textos secundários)

## Taxonomia Semiótica (ABNT NBR 10.004 e PNRS — Lei nº 12.305/2010)

A seleção de categoria é **estritamente manual** pelo cidadão (sem classificação automática por IA), entre as 5 categorias oficiais definidas em `lib/constants/categorias_residuos.dart`:

| Código API | Nome Curto (UI) | Título Completo | Cor Mapa / Legenda | Alto Risco Sanitário |
| :--- | :--- | :--- | :--- | :--- |
| `BIOLOGICO` | Perigoso | Risco Biológico / Hospitalar (Classe I) | `#DC2626` (Vermelho) | Sim (alerta EPI) |
| `ENTULHO` | Entulho | Entulho / Volumosos (Classe II B) | `#F59E0B` (Âmbar) | Não |
| `SUCATA` | Sucata | Sucata Metálica / Veículo Abandonado | `#2563EB` (Azul) | Não |
| `ELETRONICO` | Eletrônico | Lixo Eletrônico / Químico (Logística Reversa) | `#7E22CE` (Roxo) | Sim (alerta EPI) |
| `ORGANICO` | Orgânico | Orgânico / Domiciliar (Classe II A) | `#16A34A` (Verde) | Não |

## Regras de Negócio Inegociáveis

1. **Acesso Livre (Modo Visitante):** o cidadão pode abrir o aplicativo, navegar pelo onboarding, explorar o mapa, consultar detalhes, histórico público, guia ambiental e canais `156` **sem criar conta**.
2. **Autenticação Sob Demanda:** login/cadastro é exigido apenas para ações colaborativas que escrevem dados (**Registrar Ocorrência**, **Validação Comunitária** e **Minhas Denúncias**).
3. **Regra dos 3 Cliques (Nova Denúncia):**
   - Coordenadas GPS capturadas automaticamente e **bloqueadas contra edição manual**.
   - Evidência fotográfica obrigatória pela câmera nativa.
   - Seleção manual de uma das 5 categorias oficiais (observação opcional limitada a 255 caracteres).
4. **Validação Comunitária Anti-Viés:**
   - Disponível exclusivamente para usuários autenticados em `DetalhesOcorrenciaSheet`.
   - **NUNCA** exibir contadores públicos de votos, porcentagens ou identidade de outros votantes em nenhuma tela (evita efeito manada).
   - Exibir apenas a confirmação individual do próprio usuário (`meuVoto`: `PRESENTE` ou `COLETADO`); o servidor bloqueia segundo voto com `HTTP 409`.
   - Na aba **Histórico → Validadas**, exibir apenas ocorrências validadas pelo usuário logado (`meuVoto != null`) ou com status concluído/resolvido/recolhido.
5. **Onboarding e "Sobre o EcoMapeia":**
   - Na primeira abertura após instalação (`onboarding_visto_v1` ausente/falso em `SharedPreferences`), exibir os 3 slides de `SobreOnboardingScreen`.
   - Ao acessar **Sobre o App** / **Sobre o EcoMapeia** (Início, Configurações ou Drawer), reabrir os mesmos 3 slides em modo informacional (`modoPrimeiroAcesso: false`), sem alterar a flag inicial nem recarregar o mapa.
6. **Minimização de Dados (LGPD — Lei nº 13.709/2018):**
   - Coletar apenas **nome completo**, **e-mail** e **senha** no cadastro. Nunca solicitar CPF, telefone ou endereço residencial.
   - Senha forte no cadastro (8–128 caracteres, maiúscula, minúscula e caractere especial), mantendo retrocompatibilidade no login (6+ caracteres) para contas antigas.
7. **Canais Públicos de Zeladoria:**
   - Disponibilizar atalhos seguros (`tel:156` e `mailto:contato@ecomapeia.com.br` com fallback de cópia) em `ContatosScreen`.
