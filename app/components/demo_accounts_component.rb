class DemoAccountsComponent < ViewComponent::Base
  PASSWORD = "password".freeze

  def initialize(users:)
    @users = users
  end

  def role(user)
    t("users.roles.#{user.role}")
  end
end
