require "test_helper"

class CommentTest < ActiveSupport::TestCase
  def setup
    @ticket = tickets(:breached)
    @comment = Comment.new(ticket: @ticket, author: users(:customer), body: "Alguma novidade?")
  end

  test "is valid with ticket, author and body" do
    assert @comment.valid?
  end

  test "requires a body" do
    @comment.body = " "

    assert_not @comment.valid?
    assert_includes @comment.errors[:body], "não pode ficar em branco"
  end

  test "touches the ticket when created" do
    @ticket.update_column(:updated_at, 1.day.ago)

    @comment.save!

    assert_in_delta Time.current, @ticket.reload.updated_at, 1.second
  end
end
