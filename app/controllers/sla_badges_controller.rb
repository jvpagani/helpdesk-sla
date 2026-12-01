class SlaBadgesController < ApplicationController
  include VisibleTicket

  def index
    @tickets = visible_tickets.where(id: params[:ids].to_s.split(","))
  end
end
