class PriorityIndicatorComponentPreview < ViewComponent::Preview
  def urgent
    render PriorityIndicatorComponent.new(priority: "urgent")
  end

  def high
    render PriorityIndicatorComponent.new(priority: "high")
  end

  def medium
    render PriorityIndicatorComponent.new(priority: "medium")
  end

  def low
    render PriorityIndicatorComponent.new(priority: "low")
  end
end
