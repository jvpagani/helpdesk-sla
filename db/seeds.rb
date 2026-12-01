agents = [
  { name: "Camila Reis", email: "camila@helpdesk.test" },
  { name: "Rafael Moura", email: "rafael@helpdesk.test" }
].map do |attributes|
  User.find_or_create_by!(email: attributes[:email]) do |user|
    user.name = attributes[:name]
    user.password = "password"
    user.role = :agent
  end
end

customers = [
  { name: "Marina Alves", email: "marina@helpdesk.test" },
  { name: "Bruno Carvalho", email: "bruno@helpdesk.test" },
  { name: "Juliana Prado", email: "juliana@helpdesk.test" },
  { name: "Diego Fernandes", email: "diego@helpdesk.test" },
  { name: "Patrícia Gomes", email: "patricia@helpdesk.test" }
].map do |attributes|
  User.find_or_create_by!(email: attributes[:email]) do |user|
    user.name = attributes[:name]
    user.password = "password"
  end
end

return if Ticket.exists?

subjects = [
  [ "Cobrança duplicada no cartão", "Apareceram duas cobranças iguais na fatura deste mês." ],
  [ "Não consigo redefinir minha senha", "O e-mail de redefinição de senha não chega, nem no spam." ],
  [ "App fecha ao abrir o carrinho", "Toda vez que toco no carrinho o aplicativo fecha sozinho." ],
  [ "Pedido 48213 não foi entregue", "O rastreio diz entregue, mas não recebi nada." ],
  [ "Quero cancelar minha assinatura", "Não encontro a opção de cancelar no painel." ],
  [ "Nota fiscal com CNPJ errado", "A nota do pedido 47790 saiu com o CNPJ de outra empresa." ],
  [ "Cupom de desconto não funciona", "O cupom BEMVINDO10 diz que é inválido." ],
  [ "Troca de produto com defeito", "O fone chegou com o lado esquerdo sem som." ],
  [ "Site fora do ar", "A página inicial está dando erro 500 desde cedo." ],
  [ "Alterar endereço de entrega", "Preciso trocar o endereço do pedido 48302, que ainda não saiu." ],
  [ "Pagamento por Pix não confirmado", "Paguei há duas horas e o pedido segue aguardando pagamento." ],
  [ "Login pelo Google não funciona", "Clico em entrar com Google e volto para a tela de login." ],
  [ "Produto veio na cor errada", "Pedi a capa azul e veio a preta." ],
  [ "Estorno ainda não apareceu", "Cancelei há 10 dias e o estorno não caiu no cartão." ],
  [ "Dúvida sobre o prazo de garantia", "Qual a garantia do liquidificador modelo X200?" ],
  [ "Aplicativo muito lento", "Desde a última atualização as telas demoram para carregar." ],
  [ "Não recebo as notificações", "Ativei as notificações, mas nenhuma chega no celular." ],
  [ "Erro ao gerar boleto", "Ao escolher boleto aparece a mensagem de erro inesperado." ],
  [ "Conta bloqueada", "Minha conta foi bloqueada depois de errar a senha." ],
  [ "Pedido chegou incompleto", "Faltou um dos três itens do pedido 48110." ],
  [ "Mudar o e-mail da conta", "Quero trocar o e-mail de acesso para o meu novo endereço." ],
  [ "Frete cobrado a mais", "O frete na finalização veio maior do que no carrinho." ],
  [ "Avaliação não aparece no produto", "Avaliei o produto há uma semana e a avaliação não aparece." ],
  [ "Parcelamento sem juros sumiu", "O produto dizia 10x sem juros e no checkout só aparece 6x." ],
  [ "Programa de pontos não somou", "A compra de ontem não somou pontos no programa." ],
  [ "Dados da empresa no cadastro", "Como cadastro a inscrição estadual da minha empresa?" ],
  [ "Integração com o ERP parou", "Os pedidos pararam de entrar no nosso ERP desde ontem à noite." ],
  [ "Relatório de vendas em branco", "O relatório mensal de vendas está vindo vazio." ],
  [ "Exportação em CSV com acentos errados", "Os nomes com acento saem com caracteres estranhos no CSV." ],
  [ "Usuário extra na equipe", "Preciso adicionar mais um usuário ao plano da equipe." ],
  [ "Fatura com valor diferente do plano", "A fatura veio com valor maior do que o plano contratado." ],
  [ "Chat de atendimento não abre", "O botão do chat no site não faz nada quando clico." ],
  [ "Pedido cancelado sem motivo", "Meu pedido 48451 foi cancelado e não recebi explicação." ],
  [ "Câmera do app não lê o código", "O leitor de código de barras não foca no produto." ],
  [ "Recibo para reembolso", "Preciso de um recibo com o meu CPF para pedir reembolso." ],
  [ "Senha do Wi-Fi da loja", "Qual é a rede para clientes na loja do centro?" ],
  [ "Produto esgotado há semanas", "O produto que eu quero está esgotado há um mês, vai voltar?" ],
  [ "Duas contas com o mesmo e-mail", "Parece que criei duas contas e quero juntar os pedidos." ],
  [ "Instalação agendada não aconteceu", "O técnico não apareceu na instalação marcada para hoje." ],
  [ "Dúvida sobre a política de privacidade", "Quero saber como meus dados são usados nas campanhas." ]
]

customer_lines = [
  "Já tentei de novo agora e continua igual.",
  "Segue o número do pedido no anexo do e-mail que mandei.",
  "Isso está atrapalhando bastante, consegue dar uma olhada?",
  "Testei no computador e no celular, mesmo problema."
]
agent_lines = [
  "Obrigado pelo contato! Já estou verificando por aqui.",
  "Encontrei o problema e já encaminhei para o time responsável.",
  "Consegue me confirmar o e-mail usado na compra?",
  "Pode me mandar um print da tela com o erro?"
]

statuses = [ :open ] * 8 + [ :in_progress ] * 14 + [ :waiting_customer ] * 6 + [ :resolved ] * 12
priorities = Ticket.priorities.keys
breached = [ 0, 1, 8 ]
now = Time.current

subjects.each_with_index do |(title, description), index|
  status = statuses[index]
  priority = priorities[index % priorities.size]
  window = Ticket::SLA_HOURS.fetch(priority.to_sym).hours
  customer = customers[index % customers.size]
  agent = agents[index % agents.size] unless status == :open

  created_at =
    if status == :resolved
      now - (index - 26).days - window
    elsif breached.include?(index)
      now - window - (index + 1).hours
    else
      now - window * [ 0.15, 0.4, 0.6, 0.8 ][index % 4]
    end

  ticket = Ticket.create!(title:, description:, priority:, customer:, created_at:)
  ticket.update_columns(agent_id: agent&.id)

  conversation = [ [ customer, customer_lines[index % customer_lines.size] ] ]
  conversation << [ agent, agent_lines[index % agent_lines.size] ] if agent
  conversation << [ agent, "Fico no aguardo da sua resposta para seguir." ] if status == :waiting_customer
  if status == :resolved
    conversation << [ agent, "Resolvido! Pode testar de novo, por favor?" ]
    conversation << [ customer, "Funcionou, obrigado!" ]
  end

  last_at = status == :resolved ? ticket.sla_due_at + (index.even? ? -1 : 1) * window / 4 : now - 5.minutes
  step = (last_at - created_at) / conversation.size
  conversation.each_with_index do |(author, body), position|
    ticket.comments.create!(author:, body:, created_at: created_at + step * (position + 1))
  end

  ticket.update_columns(status: status.to_s, resolved_at: (last_at if status == :resolved), updated_at: last_at)
end
