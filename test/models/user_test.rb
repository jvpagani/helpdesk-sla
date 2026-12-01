require "test_helper"

class UserTest < ActiveSupport::TestCase
  test "is a customer by default" do
    assert User.new.customer?
  end

  test "requires a name" do
    user = User.new(email: "ana@example.com", password: "secret123")

    assert_not user.valid?
    assert_includes user.errors[:name], "não pode ficar em branco"
  end

  test "only accepts customer or agent as role" do
    user = User.new(name: "Ana", email: "ana@example.com", password: "secret123", role: "admin")

    assert_not user.valid?
    assert user.errors[:role].any?
  end
end
