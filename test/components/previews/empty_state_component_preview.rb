class EmptyStateComponentPreview < ViewComponent::Preview
  def with_link
    render EmptyStateComponent.new(title: "Nenhum ticket ativo", message: "Precisa de ajuda? Abra um ticket e a equipe responde por aqui.", link_text: "Abrir ticket", link_path: "#")
  end

  def without_link
    render EmptyStateComponent.new(title: "Nenhum ticket resolvido", message: "Os tickets resolvidos aparecem aqui.")
  end
end
