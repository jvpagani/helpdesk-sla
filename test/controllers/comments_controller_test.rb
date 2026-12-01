require "test_helper"

class CommentsControllerTest < ActionDispatch::IntegrationTest
  def setup
    @customer = users(:customer)
    @agent = users(:agent)
    @ticket = tickets(:breached)
    @other_ticket = tickets(:other_customer)
    @params = { comment: { body: "Alguma novidade?" } }
  end

  test "a customer comments on their own ticket" do
    sign_in @customer

    assert_difference -> { @ticket.comments.count } do
      post ticket_comments_path(@ticket), params: @params
    end
    assert_equal @customer, @ticket.comments.last.author
  end

  test "a customer gets 404 commenting on another customer's ticket" do
    sign_in @customer

    assert_no_difference -> { Comment.count } do
      post ticket_comments_path(@other_ticket), params: @params
    end
    assert_response :not_found
  end

  test "an agent comments on any ticket" do
    sign_in @agent

    assert_difference -> { @other_ticket.comments.count } do
      post ticket_comments_path(@other_ticket), params: @params
    end
    assert_equal @agent, @other_ticket.comments.last.author
  end

  test "a customer comments on a resolved ticket and it stays resolved" do
    resolved = tickets(:resolved_late)
    sign_in @customer

    assert_difference -> { resolved.comments.count } do
      post ticket_comments_path(resolved), params: @params
    end
    assert resolved.reload.resolved?
  end

  test "a blank comment is not saved" do
    sign_in @customer

    assert_no_difference -> { Comment.count } do
      post ticket_comments_path(@ticket), params: { comment: { body: "" } }
    end
  end

  test "without JS a customer's comment goes back to the ticket" do
    sign_in @customer

    post ticket_comments_path(@ticket), params: @params

    assert_redirected_to customer_ticket_path(@ticket)
  end

  test "with Turbo the comment is appended, the form is reset and a toast shows up" do
    sign_in @customer

    post ticket_comments_path(@ticket), params: @params, as: :turbo_stream

    assert_response :success
    assert_dom "turbo-stream[action=append][target=comments]", text: /Alguma novidade\?/
    assert_dom "turbo-stream[action=replace][target=comment_body_field]"
    assert_dom "turbo-stream[action=append][target=toasts]", text: /Comentário enviado./
  end

  test "with Turbo a blank comment shows the error in the form" do
    sign_in @customer

    post ticket_comments_path(@ticket), params: { comment: { body: "" } }, as: :turbo_stream

    assert_response :unprocessable_content
    assert_dom "turbo-stream[action=replace][target=comment_body_field]", text: /não pode ficar em branco/
  end
end
