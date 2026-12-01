class PriorityIndicatorComponent < ViewComponent::Base
  COLORS = {
    "urgent" => "text-priority-urgent font-semibold",
    "high" => "text-priority-high font-semibold",
    "medium" => "text-priority-medium",
    "low" => "text-priority-low"
  }.freeze

  def initialize(priority:)
    @priority = priority.to_s
  end

  def label
    t("tickets.priorities.#{@priority}")
  end

  def color
    COLORS.fetch(@priority)
  end
end
