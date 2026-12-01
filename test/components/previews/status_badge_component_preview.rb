class StatusBadgeComponentPreview < ViewComponent::Preview
  def open
    render StatusBadgeComponent.new(status: "open")
  end

  def in_progress
    render StatusBadgeComponent.new(status: "in_progress")
  end

  def waiting_customer
    render StatusBadgeComponent.new(status: "waiting_customer")
  end

  def resolved
    render StatusBadgeComponent.new(status: "resolved")
  end
end
