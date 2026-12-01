require "test_helper"

class Agent::KanbanDropTest < ActionDispatch::IntegrationTest
  def setup
    @agent = users(:agent)
    @open_ticket = tickets(:breached)
    @in_progress = tickets(:on_track)
    sign_in @agent
  end

  test "dropping a card refreshes the queue and shows a toast" do
    patch agent_ticket_status_path(@in_progress), params: { status: "waiting_customer", source: "queue" }, as: :turbo_stream

    assert_response :success
    assert @in_progress.reload.waiting_customer?
    assert_dom "turbo-stream[action=refresh]"

    get agent_tickets_path
    assert_dom "#toasts", text: /Status alterado para Aguardando cliente/
  end

  test "dropping an open ticket on Em atendimento takes it" do
    patch agent_ticket_status_path(@open_ticket), params: { status: "in_progress", source: "queue" }, as: :turbo_stream

    @open_ticket.reload
    assert @open_ticket.in_progress?
    assert_equal @agent, @open_ticket.agent
  end

  test "a drop that is not allowed is refused with an alert" do
    patch agent_ticket_status_path(@in_progress), params: { status: "open", source: "queue" }, as: :turbo_stream

    assert_response :unprocessable_content
    assert @in_progress.reload.in_progress?
    assert_dom "turbo-stream[action=append][target=toasts]", text: /não pode/
  end
end
