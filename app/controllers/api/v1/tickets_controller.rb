class Api::V1::TicketsController < ApplicationController
	before_action :authorize_request
  before_action :set_ticket, only: [:show,:all_messages]

  def index
    @tickets = @current_user.tickets
    render json: {
			tickets: @tickets,
			status_code: 200
		}, status: :ok
  end

  def show
    render json: {
			ticket: @ticket,
			status_code: 200
		}, status: :ok
  end

  def create
    @ticket = @current_user.tickets.new(ticket_params)
    if @ticket.save
      render json: {
				ticket: @ticket,
				status_code: 200
			}, status: :created
    else
      render json: { errors: @ticket.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def create_message
  	message = TicketMessage.new(message_params)
    message.sender_id = @current_user&.id
    message.receiver_id = User.find_by(role: "admin").id

    if message.save
      render json: {
				message: message,
				status_code: 200
			}, status: :created
    else
      render json: { errors: message.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def all_messages
  	messages = @ticket.ticket_messages
	  formatted_messages = messages.map do |msg|
	    {
	      id: msg.id,
	      sender_id: msg&.sender_id,
	      sender_name: msg&.sender&.first_name,
	      receiver_name: msg&.receiver&.first_name,
	      receiver_id: msg&.receiver_id,
	      message: msg&.message,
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

  def set_ticket
    @ticket = @current_user.tickets.find(params[:id])
  end

  def ticket_params
    params.require(:ticket).permit(:title, :description)
  end

  def message_params
    params.require(:ticket_message).permit(:ticket_id, :message)
  end
end
