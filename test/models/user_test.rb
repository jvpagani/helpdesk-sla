require "test_helper"

class UserTest < ActiveSupport::TestCase
  def setup
    @user = User.new(name: "Ana Souza", email: "ana@example.com", password: "secret123")
  end

  test "is valid with name, email and password" do
    assert @user.valid?
  end

  test "is a customer by default" do
    assert @user.customer?
  end

  test "requires a name" do
    @user.name = ""

    assert_not @user.valid?
    assert_includes @user.errors[:name], "não pode ficar em branco"
  end

  test "only accepts customer or agent as role" do
    @user.role = "admin"

    assert_not @user.valid?
    assert @user.errors[:role].any?
  end
end
