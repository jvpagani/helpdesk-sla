class StatusBadgeComponent < ViewComponent::Base
  COLORS = {
    "open" => "bg-status-open-bg text-status-open",
    "in_progress" => "bg-status-in-progress-bg text-status-in-progress",
    "waiting_customer" => "bg-status-waiting-customer-bg text-status-waiting-customer",
    "resolved" => "bg-status-resolved-bg text-status-resolved"
  }.freeze

  def initialize(status:)
    @status = status.to_s
  end

  def label
    t("tickets.statuses.#{@status}")
  end

  def color
    COLORS.fetch(@status)
  end
end
