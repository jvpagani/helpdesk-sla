require "test_helper"

class StyleguideTest < ActionDispatch::IntegrationTest
  def teardown
    Rails.configuration.x.styleguide = false
  end

  test "the styleguide is not available by default" do
    get styleguide_path

    assert_response :not_found
  end

  test "the styleguide shows every sla state, status and priority" do
    Rails.configuration.x.styleguide = true

    get styleguide_path

    assert_response :success
    assert_equal %w[at_risk breached met missed on_track], css_select("[data-sla-state]").map { it["data-sla-state"] }.uniq.sort
    %w[Aberto Em\ atendimento Aguardando\ cliente Resolvido Urgente Alta Média Baixa].each do |label|
      assert_dom "span", text: label
    end
  end
end
