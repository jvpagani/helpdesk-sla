class AvatarComponentPreview < ViewComponent::Preview
  def full_name
    render AvatarComponent.new(user: User.new(name: "Marina Alves"))
  end

  def single_name
    render AvatarComponent.new(user: User.new(name: "Marina"))
  end
end
