class EmptyStateComponent < ViewComponent::Base
  def initialize(title:, message:, link_text: nil, link_path: nil)
    @title = title
    @message = message
    @link_text = link_text
    @link_path = link_path
  end
end
