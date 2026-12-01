require "test_helper"

class Agent::TicketDetailTest < ActionDispatch::IntegrationTest
  def setup
    @agent = users(:agent)
    @other_agent = users(:other_agent)
    @customer = users(:customer)
    @open_ticket = tickets(:breached)
    @in_progress = tickets(:on_track)
  end

  test "an agent opens any ticket with the conversation" do
    sign_in @agent

    get agent_ticket_path(@open_ticket)

    assert_response :success
    assert_dom "h1", text: @open_ticket.title
    assert_dom "#ticket_sidebar", text: /#{@customer.name}/
    assert_dom "#comments > *", 2
  end

  test "a customer cannot open the agent detail" do
    sign_in @customer

    get agent_ticket_path(@open_ticket)

    assert_redirected_to root_path
  end

  test "an open ticket offers to take it" do
    sign_in @agent

    get agent_ticket_path(@open_ticket)

    assert_dom "#ticket_sidebar button", text: "Assumir"
  end

  test "the status select shows only the allowed transitions" do
    sign_in @agent

    get agent_ticket_path(@in_progress)

    assert_dom "#ticket_sidebar select[name=status] option[value]" do |options|
      assert_equal %w[waiting_customer resolved], options.map { it["value"] }
    end
  end

  test "taking a ticket records the agent and moves it to in progress" do
    sign_in @agent

    post agent_ticket_assignment_path(@open_ticket), as: :turbo_stream

    @open_ticket.reload
    assert_equal @agent, @open_ticket.agent
    assert @open_ticket.in_progress?
    assert_dom "turbo-stream[action=replace][target=ticket_header]"
    assert_dom "turbo-stream[action=replace][target=ticket_sidebar]"
    assert_dom "turbo-stream[action=append][target=toasts]", text: /assumiu/
  end

  test "taking a ticket without JS goes back to the detail" do
    sign_in @agent

    post agent_ticket_assignment_path(@open_ticket)

    assert_redirected_to agent_ticket_path(@open_ticket)
  end

  test "an allowed status change is saved" do
    sign_in @agent

    patch agent_ticket_status_path(@in_progress), params: { status: "waiting_customer" }, as: :turbo_stream

    assert @in_progress.reload.waiting_customer?
    assert_dom "turbo-stream[action=replace][target=ticket_header]"
    assert_dom "turbo-stream[action=append][target=toasts]", text: /Aguardando cliente/
  end

  test "an invalid status change is refused" do
    sign_in @agent

    patch agent_ticket_status_path(@in_progress), params: { status: "open" }, as: :turbo_stream

    assert_response :unprocessable_content
    assert @in_progress.reload.in_progress?
    assert_dom "turbo-stream[action=append][target=toasts]", text: /não pode/
  end

  test "an agent changes the status of a ticket another agent took" do
    sign_in @other_agent

    patch agent_ticket_status_path(@in_progress), params: { status: "resolved" }

    assert @in_progress.reload.resolved?
    assert_redirected_to agent_ticket_path(@in_progress)
  end

  test "without JS an agent's comment goes back to the agent detail" do
    sign_in @agent

    post ticket_comments_path(@open_ticket), params: { comment: { body: "Estou verificando." } }

    assert_redirected_to agent_ticket_path(@open_ticket)
  end
end
