class AuthCardComponentPreview < ViewComponent::Preview
  def default
    render(AuthCardComponent.new(title: "Entrar")) { "Conteúdo do formulário" }
  end
end
