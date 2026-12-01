class ButtonComponent < ViewComponent::Base
  COMMON = "inline-flex items-center justify-center gap-2 text-sm transition duration-150 ease-out cursor-pointer " \
           "focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-link disabled:pointer-events-none disabled:opacity-50".freeze
  SOLID = "min-h-10 rounded-lg px-4 py-2 font-semibold shadow-sm hover:-translate-y-px hover:shadow-md active:translate-y-0 active:scale-[0.98]".freeze
  VARIANTS = {
    primary: "#{SOLID} bg-ink text-white hover:bg-ink/85",
    secondary: "#{SOLID} border border-line bg-white text-ink hover:border-ink/30 hover:bg-status-open-bg/40",
    link: "rounded font-medium text-link underline-offset-4 hover:underline",
    back: "group -ml-1 rounded-md px-1 py-1 font-medium text-mut hover:bg-status-open-bg/60 hover:text-ink",
    menu: "w-full justify-start rounded-md px-3 py-2 font-medium text-ink hover:bg-status-open-bg"
  }.freeze

  def initialize(label = nil, href: nil, method: nil, type: :button, variant: :primary, block: false, params: nil, **html)
    @label = label
    @href = href
    @method = method
    @type = type
    @variant = variant
    @block = block
    @params = params
    @html = html
  end

  def classes
    [ COMMON, VARIANTS.fetch(@variant), ("w-full" if @block), @html[:class] ].compact.join(" ")
  end

  def html
    @html.except(:class)
  end

  def back?
    @variant == :back
  end

  def text
    content.presence || @label
  end
end
