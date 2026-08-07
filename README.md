# 🏥 Ana — Assistente Virtual de Clínica via WhatsApp

Automação completa de atendimento e agendamento de consultas médicas via WhatsApp, construída com **n8n**, **Evolution API** e **PostgreSQL**, totalmente containerizada com **Docker**.

A Ana é uma assistente virtual que atende pacientes pelo WhatsApp, realiza cadastro de novos pacientes, permite agendamento de consultas verificando disponibilidade real de horários, consulta de agendamentos existentes, e encaminhamento para atendimento humano quando necessário.

## 📋 Funcionalidades

- **Cadastro automático de pacientes** — identifica novos contatos e coleta o nome via conversa natural
- **Agendamento de consultas com disponibilidade real** — fluxo guiado (especialidade → profissional → horário) consultando a agenda em tempo real no banco de dados
- **Prevenção de conflito de horários** — trava a nível de banco de dados (`UNIQUE constraint`) impede que dois pacientes agendem o mesmo horário
- **Consulta de agendamentos** — o paciente pode ver suas consultas futuras a qualquer momento
- **Encaminhamento para atendimento humano** — silencia a automação e registra a necessidade de atendimento manual
- **Experiência conversacional humanizada** — nome de assistente, saudação dinâmica (bom dia/tarde/noite), indicador de "digitando...", e formatação natural de mensagens

## 📱 Demonstração

### Fluxo de cadastro e agendamento

<p align="center">
  <img src="docs/imagens/conversa-cadastro-agendamento-pag-1.jpeg" width="280" />
  <img src="docs/imagens/conversa-cadastro-agendamento-pag-2.jpeg" width="280" />
  <img src="docs/imagens/conversa-cadastro-agendamento-pag-3.jpeg" width="280" />
</p>

### Consulta de agendamentos existentes

<p align="center">
  <img src="docs/imagens/conversa-ver-consultas.jpeg" width="320" />
</p>

### Encaminhamento para atendimento humano

<p align="center">
  <img src="docs/imagens/conversa-atendente.jpeg" width="320" />
</p>

### Fluxo completo no n8n

<p align="center">
  <img src="docs/imagens/fluxo-n8n-canvas.jpeg" width="800" />
</p>

## 🏗️ Arquitetura

\`\`\`
WhatsApp (paciente)
      ↕
Evolution API (Baileys) — ponte de comunicação com o WhatsApp
      ↕ webhook
n8n — orquestração da lógica de conversa e regras de negócio
      ↕
PostgreSQL — dados de pacientes, profissionais, agenda e consultas
\`\`\`

Todos os serviços rodam em containers Docker isolados, comunicando-se através de uma rede interna (`docker-compose`).

## 🛠️ Stack técnica

| Camada | Tecnologia |
|---|---|
| Orquestração de fluxo | [n8n](https://n8n.io/) |
| Integração com WhatsApp | [Evolution API](https://github.com/EvolutionAPI/evolution-api) v2.3.2 (Baileys) |
| Banco de dados | PostgreSQL 16 |
| Containerização | Docker + Docker Compose |

## 🗄️ Modelo de dados

O banco conta com 7 tabelas principais:

- `pacientes` — cadastro dos pacientes
- `profissionais` / `especialidades` — corpo clínico
- `horarios_disponiveis` — agenda de cada profissional
- `consultas` — consultas agendadas, com status (agendado/confirmado/cancelado/realizado)
- `cadastro_pendente` — controle de estado durante o processo de cadastro
- `conversa_estado` — máquina de estados da conversa, controlando em qual etapa do agendamento cada paciente está (com array de mapeamento de opções exibidas → IDs reais, e flag de atendimento humano)

## 🚀 Como rodar o projeto

### Pré-requisitos
- Docker Desktop instalado e em execução
- Um número de WhatsApp para conectar via QR Code

### Passos

1. Clone o repositório:
\`\`\`bash
git clone https://github.com/Alef1517/clinica-whatsapp-automation.git
cd clinica-whatsapp-automation
\`\`\`

2. Copie o arquivo de variáveis de ambiente e preencha com seus valores:
\`\`\`bash
cp .env.example .env
\`\`\`

3. Suba os containers:
\`\`\`bash
docker compose -f docker/docker-compose.yml --env-file .env up -d
\`\`\`

4. Crie as tabelas do banco de dados:
\`\`\`bash
docker cp database/01_create_tables.sql clinica_postgres:/01_create_tables.sql
docker exec -it clinica_postgres psql -U seu_usuario -d clinica_db -f /01_create_tables.sql
\`\`\`
(repita para os demais scripts numerados na pasta `database/`)

5. Acesse o n8n em `http://localhost:5678`, importe o fluxo em `n8n-flows/`, e publique o workflow.

6. Acesse o painel da Evolution API em `http://localhost:8080/manager`, crie uma instância, escaneie o QR Code com o WhatsApp desejado, e configure o webhook apontando para `http://n8n:5678/webhook/whatsapp-webhook`.

> ⚠️ **Nota:** após qualquer restart dos containers, pode ser necessário rodar `docker restart clinica_evolution` para que o webhook volte a funcionar corretamente — comportamento observado nesta versão da Evolution API.

## 🧩 Desafios técnicos e soluções

Durante o desenvolvimento, alguns problemas reais de engenharia foram enfrentados e resolvidos:

- **Referências entre nodes do n8n:** o uso de `.item` para referenciar dados de nodes anteriores se mostrou instável quando o fluxo passa por nodes com resultado vazio (ex: consultas SQL sem retorno). Resolvido padronizando o uso de `.first()` combinado com `Always Output Data`.
- **Numeração de listas dinâmicas:** ao listar horários disponíveis, os IDs reais do banco geravam uma numeração não sequencial e confusa para o usuário (ex: 16, 21, 26...). Resolvido implementando um mapeamento de posição-exibida → ID-real, armazenado como array na tabela de estado da conversa.
- **Prevenção de agendamento duplo:** implementada via `UNIQUE constraint` no banco, garantindo integridade mesmo com concorrência.
- **Migração de imagem Docker:** a imagem oficial da Evolution API mudou de organização no Docker Hub (`atendai/` → `evoapicloud/`) durante o desenvolvimento, exigindo investigação e ajuste do `docker-compose.yml`.
-