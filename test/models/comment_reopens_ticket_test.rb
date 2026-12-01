require "test_helper"

class CommentReopensTicketTest < ActiveSupport::TestCase
  def setup
    @customer = users(:customer)
    @agent = users(:agent)
    @ticket = tickets(:on_track)
    @ticket.update_column(:status, "waiting_customer")
  end

  test "a customer reply moves a ticket waiting for them back to in progress" do
    @ticket.comments.create!(author: @customer, body: "A versão é a 3.2.1.")

    assert @ticket.reload.in_progress?
  end

  test "an agent reply keeps the ticket waiting for the customer" do
    @ticket.comments.create!(author: @agent, body: "Consegue mandar um print?")

    assert @ticket.reload.waiting_customer?
  end

  test "a customer reply on a ticket that is not waiting keeps its status" do
    resolved = tickets(:resolved_late)

    resolved.comments.create!(author: @customer, body: "Obrigado!")

    assert resolved.reload.resolved?
  end
end
