require "test_helper"

class AvatarComponentTest < ViewComponent::TestCase
  def setup
    @user = User.new(name: "Marina Alves")
  end

  test "shows the initials of the first and last name" do
    render_inline AvatarComponent.new(user: @user)

    assert_selector "span[title='Marina Alves']", text: "MA"
  end

  test "a single name shows one initial" do
    @user.name = "Marina"

    render_inline AvatarComponent.new(user: @user)

    assert_selector "span", text: "M"
  end
end
