class ToastComponentPreview < ViewComponent::Preview
  def notice
    render ToastComponent.new(message: "Comentário enviado.")
  end

  def alert
    render ToastComponent.new(message: "O status não pode mudar de Em atendimento para Aberto.", kind: "alert")
  end
end
