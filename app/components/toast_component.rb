class ToastComponent < ViewComponent::Base
  DELAY = 4000
  COLORS = { "notice" => "bg-ok-bg text-ok", "alert" => "bg-alarm-bg text-alarm" }.freeze

  def initialize(message:, kind: "notice")
    @message = message
    @kind = kind.to_s
  end

  def color
    COLORS.fetch(@kind, COLORS["notice"])
  end
end
