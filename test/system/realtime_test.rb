require "application_system_test_case"

class RealtimeTest < ApplicationSystemTestCase
  include ActiveJob::TestHelper

  def setup
    @customer = users(:customer)
    @agent = users(:agent)
    @ticket = tickets(:breached)
  end

  test "a comment made in another session shows up without reloading" do
    sign_in @customer
    visit customer_ticket_path(@ticket)
    execute_script "window.notReloaded = true"

    using_session(:agent) do
      sign_in @agent
      visit agent_ticket_path(@ticket)
      fill_in "Responder", with: "Já estou olhando o seu caso."
      perform_enqueued_jobs do
        click_on "Enviar comentário"
        within("#comments") { assert_text "Já estou olhando o seu caso." }
      end
    end

    within("#comments") { assert_text "Já estou olhando o seu caso." }
    assert evaluate_script("window.notReloaded")
  end

  test "the text being typed survives a refresh" do
    sign_in @customer
    visit customer_ticket_path(@ticket)
    fill_in "Responder", with: "Rascunho em andamento"

    using_session(:agent) do
      sign_in @agent
      visit agent_ticket_path(@ticket)
      fill_in "Responder", with: "Pode testar de novo?"
      perform_enqueued_jobs do
        click_on "Enviar comentário"
        within("#comments") { assert_text "Pode testar de novo?" }
      end
    end

    within("#comments") { assert_text "Pode testar de novo?" }
    assert_field "Responder", with: "Rascunho em andamento"
  end
end
