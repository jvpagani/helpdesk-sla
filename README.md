# helpdesk-sla

Sistema de suporte ao cliente com prazo de SLA por prioridade. O **customer** cria conta, abre tickets, acompanha os próprios tickets e conversa com o atendimento. O **agent** trabalha a fila de todos os tickets em kanban, assume tickets, muda o status e responde.

Rails 8.1, PostgreSQL, Hotwire (Turbo e Stimulus), ViewComponent, Tailwind v4, Devise e Minitest com Capybara. Sem React, Vue, Angular ou Svelte: as telas são Rails Views.

## Funcionalidades

**Customer**
- Cadastro, login e recuperação de senha
- Lista dos próprios tickets, com abas Ativos e Resolvidos
- Abertura de ticket com prioridade e prévia do prazo de SLA
- Detalhe do ticket com conversa; o comentário aparece sem recarregar a página
- Reabrir um ticket resolvido

**Agent**
- Painel com contadores (Abertos, Em atendimento, Aguardando cliente e SLA estourado), cada um levando para a fila filtrada
- Fila em kanban, uma coluna por status, ordenada pelo prazo de SLA
- Filtros por status, prioridade e SLA vencido, que ficam na URL
- "Meus atendimentos": a mesma fila só com os tickets do agent logado
- Arrastar o card para outra coluna muda o status
- Detalhe do ticket com assumir, mudar status e comentar

**Para os dois**
- Tickets com SLA estourado ficam destacados com texto ("estourou há…") e não só com cor, e com borda vermelha no kanban
- A página do ticket se atualiza sozinha quando alguém responde
- O badge de SLA se atualiza sozinho a cada 30 segundos
- Funciona no celular (testado a 375 px)

## Requisitos

- Ruby 3.4.13 (está no `.ruby-version`)
- PostgreSQL 14 ou mais novo, rodando localmente
- Google Chrome, só para os testes de sistema

O `config/database.yml` lê `DATABASE_HOST`, `DATABASE_USERNAME` e `DATABASE_PASSWORD` do ambiente. No Windows o usuário padrão é `postgres`; no Linux e no macOS, sem variável, vale o usuário do sistema.

## Setup

```sh
git clone https://github.com/jvpagani/helpdesk-sla.git
cd helpdesk-sla
bin/setup --skip-server
bin/rails db:seed
```

`bin/setup` instala as gems, cria e migra o banco. `db:seed` cria as contas demo e 40 tickets de exemplo; rodar de novo não duplica nada. Para apagar tudo e recriar: `bin/rails db:reset`.

## Como rodar

```sh
bin/dev
```

Sobe o servidor em http://localhost:3000 e o watcher do Tailwind.

## Contas demo

Todas com a senha `password`. Em development, a tela de login tem um botão para entrar com cada uma.

| Perfil | E-mail |
| --- | --- |
| Agent | camila@helpdesk.test |
| Agent | rafael@helpdesk.test |
| Customer | marina@helpdesk.test |
| Customer | bruno@helpdesk.test |
| Customer | juliana@helpdesk.test |
| Customer | diego@helpdesk.test |
| Customer | patricia@helpdesk.test |

O seed tem tickets em todos os status e prioridades, 3 deles já com SLA estourado, todos com conversa.

## Testes

```sh
bin/rails test          # models, services, componentes, controllers e integração
bin/rails test:system   # fluxos no navegador (Chrome headless)
bin/rubocop
```

O CI (GitHub Actions) roda três jobs a cada pull request e na `main`: `test`, `system-test` e `db`, que cria o banco do zero, migra e roda o seed numa máquina limpa.

## Só em development

- `/styleguide`: todos os componentes em todos os estados (5 estados de SLA, 4 status e 4 prioridades)
- `/rails/view_components`: preview de cada componente, um estado por vez
- Botões de contas demo no login

Fora de development, o styleguide responde 404 e os botões de contas demo não aparecem.

## Organização do código

| Onde | O quê |
| --- | --- |
| `app/models/ticket.rb` | SLA, estados do SLA, transições de status, visibilidade e os nomes de status e prioridade |
| `app/models/comment.rb` | Resposta do customer devolve para Em atendimento o ticket que aguardava por ele |
| `app/services/ticket_queue.rb` | Monta a fila: filtros, colunas por status, ordem e paginação |
| `app/services/dashboard_counters.rb` | Contadores do painel do agent |
| `app/controllers/concerns/visible_ticket.rb` | Busca o ticket sempre entre os que o usuário pode ver |
| `app/controllers/concerns/ticket_queue_filters.rb` | Lê os filtros da fila, incluindo `agent=me` |
| `app/components/` | Botões, badges de status, prioridade e SLA, cabeçalho do ticket, toast, avatar, estado vazio e card de autenticação |
| `app/javascript/controllers/` | Controllers Stimulus (lista abaixo) |
| `config/locales/pt-BR.yml` | Todos os textos da interface |

## Decisões principais

- **Dois perfis no mesmo `User`**: `role` é `customer` ou `agent`. Toda conta criada pelo cadastro é customer; agents vêm do seed. Cada perfil tem a sua área (`/customer/...` e `/agent/...`), e quem entra na área errada volta para a raiz.
- **SLA pela prioridade**: o prazo é `created_at` + Urgente 4h, Alta 8h, Média 24h ou Baixa 72h, gravado em `sla_due_at` na criação.
- **Estado do SLA**: ativo fica "em risco" nos últimos 25% da janela e "estourado" depois do prazo. Resolvido compara `resolved_at` com o prazo ("no prazo" ou "fora do prazo").
- **Transições de status**: Aberto só vai para Em atendimento, e isso acontece quando um agent assume (pelo botão ou soltando o card na coluna Em atendimento). Depois: Em atendimento ↔ Aguardando cliente, os dois vão para Resolvido, e Resolvido pode voltar para Em atendimento. Qualquer outra transição é recusada pelo model.
- **Resposta do customer**: se o ticket está em Aguardando cliente e o customer comenta, ele volta sozinho para Em atendimento.
- **Reabrir**: o customer reabre o próprio ticket resolvido, que volta para Em atendimento com o mesmo agent. O agent faz o mesmo pelo select de status.
- **Visibilidade**: `Ticket.visible_to(user)`. O customer só enxerga os próprios tickets, e o de outro customer dá 404. O agent vê todos.
- **Comentários**: um só `CommentsController` para os dois perfis. O customer pode comentar em ticket resolvido, e o ticket continua resolvido.
- **Qualquer agent muda o status** de um ticket que outro agent assumiu. Não existe reatribuir.
- **Hotwire com fallback**: comentar, assumir e mudar status respondem em Turbo Stream (atualiza a página e mostra um toast). Sem JavaScript, os mesmos forms fazem redirect.
- **Tempo real**: `broadcasts_refreshes` no `Ticket`, com refresh por morph. O form de comentário é permanente, então o texto que está sendo digitado não se perde quando outra pessoa responde.
- **Filtros da fila na URL**: um form GET comum do Turbo Drive, com a página da fila fora do cache do Turbo. Assim o botão voltar do navegador sempre mostra os filtros certos. Os filtros se aplicam sozinhos ao mudar.
- **Kanban**: drag and drop nativo do navegador, sem biblioteca. Só as colunas permitidas pelas transições aceitam o card. Ao soltar, o servidor recarrega a fila, o que mantém corretos a ordem por SLA, as contagens e os filtros.
- **Paginação da fila**: 20 tickets por coluna (10 na coluna Resolvido). O resto carrega sozinho com Turbo Frames lazy ao rolar até o fim da coluna.
- **Nenhuma regra de negócio no JavaScript**: o texto e a cor do SLA vêm sempre do servidor. O `sla-countdown` só pede os badges atualizados, e a prévia do prazo no form de abertura já vem calculada.
- **Componentes**: as partes repetidas da interface são ViewComponents com testes e previews, incluindo um `ButtonComponent` usado em todos os botões.
- **Textos em i18n**: tudo fica em `pt-BR.yml`, e nos testes uma chave faltando quebra a suíte (`raise_on_missing_translations`).
- **Testes em série**: com threads, as fixtures entram em deadlock no Postgres. A suíte é pequena, então roda com um worker só.
- **Chrome dos testes de sistema**: sobe com a detecção de senha vazada e o gerenciador de senhas desligados. Sem isso, o Chrome abre um aviso próprio depois dos forms com senha, e o aviso engolia cliques dos testes.

### Controllers Stimulus

| Controller | O que faz |
| --- | --- |
| `kanban` | Arrastar o card entre colunas |
| `auto-submit` | Filtros da fila se aplicam sozinhos |
| `sla-countdown` | Atualiza os badges de SLA a cada 30 s |
| `sla-preview` | Prévia do prazo no form de abertura |
| `composer` | Campo de comentário que cresce, e Ctrl + Enter envia |
| `toast` | Avisos somem em 4 s e pausam com o mouse em cima |
| `dropdown` | Menu do usuário, que fecha com Esc e com clique fora |
