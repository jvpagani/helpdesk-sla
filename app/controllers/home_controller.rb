class HomeController < ApplicationController
  def show
    redirect_to current_user.agent? ? agent_tickets_path : customer_tickets_path
  end
end
