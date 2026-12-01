class CommentsController < ApplicationController
  before_action :set_ticket

  def create
    comment = @ticket.comments.build(comment_params.merge(author: current_user))

    if comment.save
      redirect_back_or_to root_path, notice: "Comentário enviado."
    else
      redirect_back_or_to root_path, alert: "Escreva um comentário antes de enviar."
    end
  end

  private
    def set_ticket
      @ticket = Ticket.visible_to(current_user).find(params[:ticket_id])
    end

    def comment_params
      params.expect(comment: [ :body ])
    end
end
