class Api::V1::Admin::CustomersController < ApplicationController
  before_action :authorize_request
  before_action :authorize_admin!
  before_action :set_customer, only: [:show, :add_credits, :destroy, :update_discount]

  def index
    customers = User.all
    render_success(customers: serialize(customers))
  end

  def show
    render_success(customer: serialize(@customer))
  end

  def add_credits
    new_total = @customer.credits_remaining + credits_param
    if @customer.update(credits_remaining: new_total)
      render_success(customer: serialize(@customer))
    else
      render_error(@customer.errors.full_messages, :unprocessable_entity)
    end
  end

  def update_discount
    if @customer.update(discount_percentage: params[:discount_percentage])
      render json: { message: "Discount updated", status_code: 200 }
    else
      render json: { errors: user.errors.full_messages, status_code: 422 }
    end
  end

  def destroy
    @customer.destroy
    head :no_content
  end

  private

  def set_customer
    @customer = User.find_by(id: params[:id])
    render_error("Customer not found", :not_found) unless @customer
  end

  def credits_param
    params.require(:credits).to_i
  end

  def serialize(resource)
    ActiveModelSerializers::SerializableResource.new(resource)
  end

  def render_success(payload = {}, status = :ok)
    render json: payload.merge(status_code: Rack::Utils::SYMBOL_TO_STATUS_CODE[status]), status: status
  end

  def render_error(message, status = :bad_request)
    render json: { error: message, status_code: Rack::Utils::SYMBOL_TO_STATUS_CODE[status] }, status: status
  end
end
