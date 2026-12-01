require "test_helper"

class SeedsTest < ActiveSupport::TestCase
  def setup
    Comment.delete_all
    Ticket.delete_all
    User.delete_all
    Rails.application.load_seed
  end

  test "seeds 2 agents and 5 customers who sign in with password" do
    assert_equal 2, User.agent.count
    assert_equal 5, User.customer.count
    assert User.find_by(email: "camila@helpdesk.test").valid_password?("password")
  end

  test "seeds 40 tickets in every status and priority" do
    assert_equal 40, Ticket.count
    assert_equal Ticket.statuses.keys.sort, Ticket.distinct.pluck(:status).sort
    assert_equal Ticket.priorities.keys.sort, Ticket.distinct.pluck(:priority).sort
  end

  test "exactly 3 tickets are already breached" do
    assert_equal 3, Ticket.sla_breached.count
  end

  test "tickets taken by an agent have one, open ones do not" do
    assert Ticket.where.not(status: :open).all?(&:agent)
    assert Ticket.open.none?(&:agent)
  end

  test "every ticket has a conversation" do
    assert Ticket.all.all? { it.comments.any? }
  end

  test "running the seeds again does not duplicate anything" do
    Rails.application.load_seed

    assert_equal 7, User.count
    assert_equal 40, Ticket.count
  end
end
