class Api::V1::Admin::TicketsController < ApplicationController
	before_action :authorize_admin!
	before_action :ensure_admin!
	before_action :find_ticket,only: [:show, :update]

	def index
    @tickets = Ticket.all.order(created_at: :desc)
    render json: {
			tickets: @tickets,
			status_code: 200
		}, status: :ok
  end

  def update
	  if @ticket.update(status: 1)
	    render json: {
	      ticket: @ticket,
	      status_code: 200
	    }, status: :ok
	  else
	    render json: {
	      errors: @ticket.errors.full_messages,
	      status_code: 422
	    }, status: :unprocessable_entity
	  end
	end
	
  def create
    message = TicketMessage.new(message_params)
    message.sender_id = User.find_by(role: "admin").id
    message.receiver_id = message&.ticket&.user&.id

    if message.save
      render json: {
				message: message,
				status_code: 200
			}, status: :created
    else
      render json: { errors: message.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def show
	  messages = @ticket.ticket_messages
	  formatted_messages = messages.map do |msg|
	    {
	      id: msg.id,
	      sender_id: msg.sender_id,
	      sender_name: msg.sender.first_name,
	      receiver_name: msg.receiver.first_name,
	      receiver_id: msg.receiver_id,
	      message: msg.message,
	      created_at: msg.created_at.strftime("%d-%m-%Y %H:%M")
	    }
	  end

	  render json: {
	    ticket_id: @ticket.id,
	    messages: formatted_messages,
	    status_code: 200
	  }
  end

	private

	def find_ticket
		@ticket = Ticket.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    render json: { message: 'Ticket not found.',status_code: 400 }, status: :ok
  end

  def message_params
    params.require(:ticket_message).permit(:ticket_id, :message)
  end

  def ensure_admin!
    render json: { error: "Unauthorized" }, status: :unauthorized unless @current_user&.role == "admin"
  end

end
