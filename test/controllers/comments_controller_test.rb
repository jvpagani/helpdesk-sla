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
end
