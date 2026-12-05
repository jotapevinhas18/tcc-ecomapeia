---
tags:
  - ecomapeia
  - api
  - rest
  - jwt
  - aws
setor: integracao-aws
base_url: http://18.217.178.170:8000
atualizado_em: 2026-12-04
---

# Contrato da API REST (AWS EC2 & Amazon S3)

Voltar ao índice: [[00 - EcoMapeia (MOC)]]

- **Base URL**: `http://18.217.178.170:8000` (`lib/config/api_config.dart`, timeout `20s`)
- **Encoding**: todas as respostas decodificadas com `utf8.decode(response.bodyBytes)`
- **Autenticação**: header `Authorization: Bearer <token>` nas rotas autenticadas
- **Expiração (`HTTP 401`)**: limpa sessão local (`SharedPreferences`), exibe `SnackBar` amigável e redireciona para `AuthScreen`

---

## Endpoints Consumidos pelo App

| Método e Rota | Auth | Formato | Descrição |
| :--- | :--- | :--- | :--- |
| `POST /auth/cadastro` | Público | `application/json` | Envia `{nome, email, senha}`; retorna `{access_token, token_type, usuario}` |
| `POST /auth/login` | Público | `application/json` | Envia `{email, senha}`; retorna `{access_token, token_type, usuario}` |
| `GET /auth/me` | Bearer | `application/json` | Retorna `{id_usuario, nome, email}` do usuário logado |
| `GET /ocorrencias` | Bearer opcional | `application/json` | Lista todas as ocorrências (inclui `meu_voto`: `null`, `"PRESENTE"` ou `"COLETADO"` quando autenticado) |
| `GET /ocorrencias/minhas` | Bearer obrigatório | `application/json` | Lista apenas as denúncias registradas pelo usuário autenticado |
| `POST /ocorrencias` | Bearer obrigatório | `multipart/form-data` | Campos `latitude`, `longitude`, `categoria_residuo`, `descricao`, arquivo `foto` |
| `POST /ocorrencias/{id}/validacao` | Bearer obrigatório | `application/json` | Envia `{"lixo_presente": true/false}`; retorna `{mensagem, meu_voto}` ou `409` se já votou |

---

## Notas Relacionadas
- [[Camada de Servico HTTP]]
- [[Autenticacao, Drawer e Telas Complementares]]
- [[Detalhes da Ocorrencia e Galeria S3]]
