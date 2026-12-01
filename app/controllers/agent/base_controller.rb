class Agent::BaseController < ApplicationController
  before_action :require_agent

  private
    def require_agent
      redirect_to root_path unless current_user.agent?
    end
end
