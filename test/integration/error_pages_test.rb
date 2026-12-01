require "test_helper"

class ErrorPagesTest < ActiveSupport::TestCase
  def setup
    @exceptions_app = ActionDispatch::PublicExceptions.new(Rails.public_path.to_s)
  end

  test "the 404 page is in portuguese and links back home" do
    status, body = render_error(404)

    assert_equal 404, status
    assert_includes body, "Página não encontrada"
    assert_includes body, %(href="/")
  end

  test "the 500 page is in portuguese and links back home" do
    status, body = render_error(500)

    assert_equal 500, status
    assert_includes body, "Algo deu errado"
    assert_includes body, %(href="/")
  end

  private
    def render_error(code)
      status, _headers, body = @exceptions_app.call(Rack::MockRequest.env_for("/#{code}", "HTTP_ACCEPT" => "text/html"))
      [ status, body.join ]
    end
end
