class CommentsController < ApplicationController
  include VisibleTicket

  before_action :set_ticket

  def create
    @comment = @ticket.comments.build(comment_params.merge(author: current_user))

    if @comment.save
      respond_to do |format|
        format.turbo_stream
        format.html { redirect_to ticket_page, notice: t(".notice") }
      end
    else
      respond_to do |format|
        format.turbo_stream { render turbo_stream: turbo_stream.replace("comment_form", partial: "comments/form", locals: { ticket: @ticket, comment: @comment }), status: :unprocessable_content }
        format.html { redirect_to ticket_page, alert: t(".alert") }
      end
    end
  end

  private
    def comment_params
      params.expect(comment: [ :body ])
    end

    def ticket_page
      current_user.agent? ? agent_ticket_path(@ticket) : customer_ticket_path(@ticket)
    end
end
