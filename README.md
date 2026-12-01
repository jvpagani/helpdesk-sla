# helpdesk-sla

Helpdesk com prazo de SLA por prioridade. O customer abre tickets e conversa com o atendimento; o agent trabalha a fila em kanban, assume tickets, muda o status e responde.

Rails 8.1, PostgreSQL, Hotwire (Turbo e Stimulus), Tailwind v4, Devise e Minitest com Capybara.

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

Todas com a senha `password`.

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
bin/rails test          # models, helpers, views e controllers
bin/rails test:system   # fluxos no navegador (Chrome headless)
bin/rubocop
```

## Decisões principais

- **Dois perfis no mesmo `User`**: `role` é `customer` ou `agent`. Toda conta criada pelo cadastro é customer; agents vêm do seed. Cada perfil tem a sua área (`/customer/...` e `/agent/...`), e quem entra na área errada volta para a raiz.
- **SLA pela prioridade**: o prazo é `created_at` + Urgente 4h, Alta 8h, Média 24h ou Baixa 72h, gravado em `sla_due_at` na criação.
- **Estado do SLA**: ativo fica "em risco" nos últimos 25% da janela e "estourado" depois do prazo. Resolvido compara `resolved_at` com o prazo ("no prazo" ou "fora do prazo"). O estourado aparece com texto ("estourou há…"), não só com cor.
- **Transições de status**: Aberto só vai para Em atendimento, e isso acontece quando um agent assume. Depois: Em atendimento ↔ Aguardando cliente, os dois vão para Resolvido, e Resolvido pode reabrir em Em atendimento. Qualquer outra transição é recusada pelo model.
- **Visibilidade**: `Ticket.visible_to(user)`. O customer só enxerga os próprios tickets, e o de outro customer dá 404. O agent vê todos.
- **Comentários**: um só `CommentsController` para os dois perfis. O customer pode comentar em ticket resolvido, e o ticket continua resolvido.
- **Qualquer agent muda o status** de um ticket que outro agent assumiu. Não existe reatribuir.
- **Hotwire com fallback**: comentar, assumir e mudar status respondem em Turbo Stream (atualiza a página e mostra um toast). Sem JavaScript, os mesmos forms fazem redirect.
- **Filtros da fila na URL**: o form de filtros fica num Turbo Frame com `data-turbo-action="advance"`, então o botão voltar do navegador restaura os filtros.
- **Testes em série**: com threads, as fixtures entram em deadlock no Postgres. A suíte é pequena, então roda com um worker só.
