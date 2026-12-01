require "test_helper"

class SlaBadgesControllerTest < ActionDispatch::IntegrationTest
  def setup
    @customer = users(:customer)
    @own = tickets(:on_track)
    @other = tickets(:other_customer)
    sign_in @customer
  end

  test "returns the current sla badge of each visible ticket" do
    @own.update_column(:sla_due_at, 1.minute.ago)

    get sla_badges_path(ids: [ @own.id, @other.id ].join(",")), as: :turbo_stream

    assert_response :success
    assert_dom "turbo-stream[action=replace][target=sla_ticket_#{@own.id}]" do
      assert_dom "template [data-sla-state=breached]"
    end
    assert_dom "turbo-stream[target=sla_ticket_#{@other.id}]", count: 0
  end
end
