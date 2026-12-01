class AvatarComponent < ViewComponent::Base
  def initialize(user:)
    @user = user
  end

  def initials
    @user.name.split.values_at(0, -1).uniq.map(&:first).join.upcase
  end
end
