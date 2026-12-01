require "application_system_test_case"

class KanbanTest < ApplicationSystemTestCase
  def setup
    @agent = users(:agent)
    @open_ticket = tickets(:breached)
    @in_progress = tickets(:on_track)
    sign_in @agent
    visit agent_tickets_path
  end

  test "dragging a card to another column changes its status" do
    find("#ticket_#{@in_progress.id}").drag_to find("[data-column=waiting_customer]")

    within("[data-column=waiting_customer]") { assert_text @in_progress.title }
    assert_text "Status alterado para Aguardando cliente."
  end

  test "dropping an open card on Em atendimento takes it" do
    find("#ticket_#{@open_ticket.id}").drag_to find("[data-column=in_progress]")

    within("[data-column=in_progress]") { assert_selector "#ticket_#{@open_ticket.id} [title='#{@agent.name}']" }
  end

  test "a card cannot be dropped on a column it cannot move to" do
    find("#ticket_#{@open_ticket.id}").drag_to find("[data-column=resolved]")

    within("[data-column=open]") { assert_text @open_ticket.title }
    within("[data-column=resolved]") { assert_no_text @open_ticket.title }
  end
end
