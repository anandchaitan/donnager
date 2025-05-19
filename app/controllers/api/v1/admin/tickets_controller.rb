class Api::V1::Admin::TicketsController < ApplicationController
	before_action :authorize_admin!
	before_action :find_ticket,only: [:show, :update,:all_messages]

  def index
	  @tickets = Ticket.order(created_at: :desc)
	  serialized = ActiveModelSerializers::SerializableResource.new(@tickets, each_serializer: TicketSerializer)
	  render json: {
	    tickets: serialized,
	    status_code: 200
	  }, status: :ok
	end

  def update
	  valid_titles = [
	    "Login Issue",
	    "Billing",
	    "Technical issues",
	    "Email Issues",
	    "Password Reset",
	    "Settings & Preferences",
	    "Integration Issues",
	    "Others"
	  ]

	  if params[:title].present? && valid_titles.include?(params[:title])
	    if @ticket.update(title: params[:title])
	      render json: { ticket: @ticket, status_code: 200 }, status: :ok
	    else
	      render json: { errors: @ticket.errors.full_messages, status_code: 422 }, status: :unprocessable_entity
	    end

	  elsif params[:status].present?
	    if @ticket.update(status: params[:status])
	      render json: { ticket: @ticket, status_code: 200 }, status: :ok
	    else
	      render json: { errors: @ticket.errors.full_messages, status_code: 422 }, status: :unprocessable_entity
	    end

	  else
	    render json: { error: "Invalid parameters", status_code: 400 }, status: :bad_request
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
		render json: {
      ticket: @ticket,
      status_code: 200
    }, status: :ok
  end

  def all_messages
		messages = @ticket.ticket_messages
                  .includes(:sender, :receiver)
                  .order(created_at: :desc)
                  .limit(params[:limit] || 20)
                  .offset(params[:offset] || 0)

		render json: {
	    ticket_id: @ticket.id,
	    messages: ActiveModelSerializers::SerializableResource.new(messages, each_serializer: MessageSerializer, scope: @current_user),<<<<<<< HEAD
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

  def tickets_status
	  counts = Ticket.group(:status).count

	  render json: {
	    status: {
	    	open: counts['open'] || 0,
	    	in_progress: counts['in_progress'] || 0,
	    	closed: counts['closed'] || 0,
	    },
	    status_code: 200
	  }, status: :ok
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

end
