class StyleguidesController < ApplicationController
  skip_before_action :authenticate_user!
  before_action { head :not_found unless Rails.configuration.x.styleguide }

  def show
    @user = User.new(name: "Marina Alves")
    @sla_tickets = {
      on_track: Ticket.new(priority: :medium, sla_due_at: 20.hours.from_now),
      at_risk: Ticket.new(priority: :medium, sla_due_at: 3.hours.from_now),
      breached: Ticket.new(priority: :medium, sla_due_at: 72.minutes.ago),
      met: Ticket.new(priority: :medium, sla_due_at: 1.day.ago, resolved_at: 2.days.ago),
      missed: Ticket.new(priority: :medium, sla_due_at: 2.days.ago, resolved_at: 1.day.ago)
    }
  end
end
