class Customer::BaseController < ApplicationController
  before_action :require_customer

  private
    def require_customer
      redirect_to root_path unless current_user.customer?
    end
end
