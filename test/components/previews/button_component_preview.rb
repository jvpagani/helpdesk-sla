class ButtonComponentPreview < ViewComponent::Preview
  def primary
    render ButtonComponent.new("Abrir ticket", href: "#")
  end

  def secondary
    render ButtonComponent.new("Salvar status", type: :submit, variant: :secondary)
  end

  def link
    render ButtonComponent.new("Esqueci minha senha", href: "#", variant: :link)
  end

  def back
    render ButtonComponent.new("Meus tickets", href: "#", variant: :back)
  end

  def menu
    render ButtonComponent.new("Sair", type: :button, variant: :menu)
  end

  def block
    render ButtonComponent.new("Entrar", type: :submit, block: true)
  end
end
