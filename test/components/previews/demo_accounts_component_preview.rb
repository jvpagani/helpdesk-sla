class DemoAccountsComponentPreview < ViewComponent::Preview
  def default
    render DemoAccountsComponent.new(users: [
      User.new(name: "Camila Reis", email: "camila@helpdesk.test", role: :agent),
      User.new(name: "Marina Alves", email: "marina@helpdesk.test", role: :customer)
    ])
  end
end
