class ToastComponent < ViewComponent::Base
  DELAY = 4000
  COLORS = { "notice" => "bg-ok-bg text-ok", "alert" => "bg-alarm-bg text-alarm" }.freeze

  def initialize(message:, kind: "notice", delay: DELAY)
    @message = message
    @kind = kind.to_s
    @delay = delay
  end

  def color
    COLORS.fetch(@kind, COLORS["notice"])
  end

  def data
    return { kind: @kind } unless @delay

    { kind: @kind, controller: "toast", toast_delay_value: @delay, action: "mouseenter->toast#pause mouseleave->toast#start" }
  end
end
