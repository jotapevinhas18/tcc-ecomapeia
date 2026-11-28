---
tags:
  - ecomapeia
  - api
  - rest
  - aws
  - ec2
  - s3
setor: integracao-aws
base_url: http://18.191.141.97:8000
atualizado_em: 2026-11-28
---

# Contrato da API REST (AWS EC2 & Amazon S3)

Voltar ao índice: [[00 - EcoMapeia (MOC)]]

- **Base URL**: `http://18.191.141.97:8000`
- **Timeout padrão no app**: `20 segundos` (`ApiConfig.timeout`)
- **Bucket S3 observado no contrato**: `tcc-residuos-feira.s3.us-east-2.amazonaws.com`

---

## Endpoints Consumidos

### 1. `GET /ocorrencias`
Retorna HTTP `200` com uma lista JSON de ocorrências registradas:

```json
[
  {
    "id_ocorrencia": 1,
    "latitude": -12.2564,
    "longitude": -38.9560,
    "categoria_residuo": "ENTULHO",
    "descricao": "Descarte irregular reportado via app",
    "data_hora_registro": "28/11/2026 18:48",
    "status_coleta": "PENDENTE",
    "fotos": [
      "https://tcc-residuos-feira.s3.us-east-2.amazonaws.com/denuncias/exemplo.jpg"
    ]
  }
]
```

### 2. `POST /ocorrencias` (`multipart/form-data`)

| Campo | Tipo | Obrigatório | Regra |
| :--- | :--- | :--- | :--- |
| `latitude` | Texto | Sim | Float decimal com ponto (ex: `-12.2564`) |
| `longitude` | Texto | Sim | Float decimal com ponto (ex: `-38.9560`) |
| `categoria_residuo` | Texto | Sim | Um de: `BIOLOGICO`, `ENTULHO`, `SUCATA`, `ELETRONICO`, `ORGANICO` |
| `descricao` | Texto | Sim | Se vazio no app, enviar `"Foco de descarte irregular reportado via aplicativo"` |
| `foto` | Arquivo | Sim | Imagem capturada pela câmera nativa (`imageQuality: 70`, `maxWidth: 1600`) |

**Retorno de sucesso (`HTTP 200`):** JSON contendo `mensagem`, `id_ocorrencia` e `url_foto`.

---

## Fluxo de Comunicação em Sequência

```mermaid
sequenceDiagram
    participant App as App EcoMapeia (Flutter)
    participant API as API EC2 (18.191.141.97:8000)
    participant S3 as Amazon S3

    App->>API: GET /ocorrencias
    API-->>App: HTTP 200 JSON (UTF-8)
    App->>S3: Image.network(url_foto)
    S3-->>App: Bytes da foto

    Note over App: Cidadão tira foto + GPS + seleciona categoria
    App->>API: POST /ocorrencias (multipart/form-data)
    API->>S3: Upload da imagem
    API-->>App: HTTP 200 {mensagem, id_ocorrencia, url_foto}
    App->>API: GET /ocorrencias (recarrega marcadores)
```

---

## Observações Operacionais e Segurança

> [!warning] Disponibilidade do Servidor EC2
> Durante os testes locais em `28/11/2026`, uma verificação com `curl http://18.191.141.97:8000/ocorrencias` não obteve resposta (conexão recusada/timeout após 2610 ms). Antes de executar o aplicativo no celular físico, confirme no navegador ou terminal que o processo na EC2 (ex: `nohup`) está ativo e que o Security Group libera a porta `8000`.

> [!caution] Chave SSH na raiz do repositório
> Existe o arquivo `chave-tcc.pem` na raiz (`c:\Users\Ender\Documents\vscode\Tcc\tcc-ecomapeia\chave-tcc.pem`). **Nunca faça commit ou push desse `.pem` para um repositório Git público** (avalie movê-lo para fora da pasta versionada ou incluí-lo no `.gitignore` da raiz antes de publicar o TCC).

---

## Notas Relacionadas
- [[Camada de Servico HTTP]]
- [[Modelos e Configuracao]]
- [[Runbook - Executar, Depurar e Validar no Celular]]
