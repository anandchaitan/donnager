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
	    # Find the first admin user (or handle if not found)
	    admin_user = User.find_by(role: "admin")

	    if admin_user
	      @ticket.ticket_messages.create(
	        message: @ticket.description,
	        sender_id: @ticket.user_id,
	        receiver_id: admin_user.id
	      )
	    end

	    render json: {
	      ticket: @ticket,
	      status_code: 200
	    }, status: :created
	  else
	    render json: {
	      errors: @ticket.errors.full_messages
	    }, status: :unprocessable_entity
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
                  .includes(:sender, :receiver)
                  .order(created_at: :desc)
                  .limit(params[:limit] || 20)
                  .offset(params[:offset] || 0)

		render json: {
	    ticket_id: @ticket.id,
	    messages: ActiveModelSerializers::SerializableResource.new(messages, each_serializer: MessageSerializer, scope: @current_user),
	    pagination: {
	      current_page: messages.current_page,
	      next_page: messages.next_page,
	      prev_page: messages.prev_page,
	      total_pages: messages.total_pages,
	      total_messages: messages.total_count
	    },
	    status_code: 200
	  }, status: :ok
	end

  def ticket_issue
  	issueOptions = [
			  "Login Issue",
			  "Billing",
			  "Technical issues",
			  "Email Issues",
			  "Password Reset",
			  "Settings & Preferences",
			  "Integration Issues",
			  "Others"
			]
  	render json: {
	    data: issueOptions,
	    status_code: 200
	  }
  end

  private

  def set_ticket
    @ticket = @current_user.tickets.find(params[:id])
    rescue ActiveRecord::RecordNotFound
    render json: { message: 'Ticket not found.', status_code: 400 }, status: :not_found
	end

  def ticket_params
    params.require(:ticket).permit(:title, :description)
  end

  def message_params
    params.require(:ticket_message).permit(:ticket_id, :message)
  end
end
