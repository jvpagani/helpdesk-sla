SimpleForm.setup do |config|
  config.wrappers :default, tag: :div, class: "grid gap-1 mb-3" do |b|
    b.use :html5
    b.use :placeholder
    b.optional :maxlength
    b.optional :minlength
    b.optional :readonly
    b.use :label, class: "text-[13px] font-semibold"
    b.use :input, class: "w-full rounded-md border border-line bg-white px-2.5 py-2 text-base focus:outline-2 focus:outline-link", error_class: "border-alarm!"
    b.use :hint, wrap_with: { tag: :span, class: "text-[13px] text-mut" }
    b.use :full_error, wrap_with: { tag: :span, class: "text-[13px] text-alarm" }
  end

  config.default_wrapper = :default
  config.browser_validations = false
  config.label_text = ->(label, _required, _explicit_label) { label }
  config.button_class = "w-full min-h-10 rounded-md bg-ink px-3.5 py-2 text-sm font-semibold text-white hover:opacity-90 cursor-pointer"
end
