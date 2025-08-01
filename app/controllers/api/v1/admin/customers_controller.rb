class Api::V1::Admin::CustomersController < ApplicationController
  before_action :authorize_request
  before_action :authorize_admin!
  before_action :set_customer, only: [:show, :add_credits, :destroy, :update_discount]

  def index
    case params[:filter]
    when 'free'
      @customers = User.joins(subscriptions: :plan)
                       .where(plans: { name: 'Free' }, subscriptions: { status: 'active' })
                       .distinct
                       .order(created_at: :desc)
                       .page(params[:page])
                       .per(params[:per_page] || 10)
    when 'paid'
      @customers = User.joins(subscriptions: :plan)
                       .where.not(plans: { name: 'Free' })
                       .where(subscriptions: { status: 'active' })
                       .distinct
                       .order(created_at: :desc)
                       .page(params[:page])
                       .per(params[:per_page] || 10)
    when 'new'
      @customers = User.where(created_at: 1.day.ago..Time.current)
                       .order(created_at: :desc)
                       .page(params[:page])
                       .per(params[:per_page] || 10)
    else
      @customers = User.order(created_at: :desc)
                       .page(params[:page])
                       .per(params[:per_page] || 10)
    end
    customers = ActiveModelSerializers::SerializableResource.new(@customers, each_serializer: CustomerSerializer)
    render json: {
      customers: customers,
      counts: {
        total_customers: User.count,
        free_plan_customers: Subscription.joins(:plan).where("plans.name = ? AND subscriptions.status = ? ", 'Free', 'active').count,
        paid_plan_customers: Subscription.joins(:plan).where("plans.name != ? AND subscriptions.status = ? ", 'Free', 'active').count,
        new_customers: User.where(created_at: 1.days.ago..Time.current).count,
      },
      meta: pagination_dict(@customers),
      status_code: 200
    }, status: :ok
  end

  def show
    customer = ActiveModelSerializers::SerializableResource.new(@customer, serializer: CustomerDetailsSerializer)
    render json: {
      customer: customer,
      status_code: 200
    }, status: :ok
  end

  def add_credits
    new_total = @customer.credits_remaining + credits_param
    total_credit = @customer.total_credits + credits_param
    if @customer.update(credits_remaining: new_total, total_credits: total_credit)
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
    begin
      @customer.destroy
      render json: { message: "Customer deleted successfully", status_code: 200 }
    rescue ActiveRecord::RecordNotDestroyed => e
      render json: { error: "Failed to delete customer: #{e.message}", status_code: 422 }
    rescue StandardError => e
      render json: { error: "An unexpected error occurred: #{e.message}", status_code: 500 }
    end
  end

  def breakup_graph
    today = Date.today
  
    # Determine the range and label based on the param
    range, label = case params[:range]
    when 'week'
      [today.beginning_of_week(:sunday)..today.end_of_week(:saturday), "WEEK OF #{today.strftime('%B %d, %Y').upcase}"]
    when 'month'
      [today.beginning_of_month..today.end_of_month, today.strftime('%B - %Y').upcase]
    when 'year'
      [today.beginning_of_year..today.end_of_year, today.strftime('%Y')]
    else
      return render json: { error: 'Invalid or missing range. Use week, month, or year.' }, status: :unprocessable_entity
    end
  
    # Fetch users in the given date range
    companies = Company.where(created_at: range)
  
    # Title-based breakdown
    cofounder_count = companies.where("LOWER(title) = ?", 'cofounder').count
    founder_count   = companies.where("LOWER(title) = ?", 'founder').count
    others_count    = companies.where.not("LOWER(title) IN (?)", ['cofounder', 'founder']).count
    total           = companies.count
  
    render json: {
      data: {
        label: label,
        total_companies: total,
        cofounder: cofounder_count,
        founder: founder_count,
        others: others_count
      },
      status_code: 200
    }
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
    render json: payload.merge(status_code: Rack::Utils::SYMBOL_TO_STATUS_CODE[status] ), status: status
  end

  def render_error(message, status = :bad_request)
    render json: { error: message, status_code: Rack::Utils::SYMBOL_TO_STATUS_CODE[status] }, status: status
  end

  def  pagination_dict(object)
    {
      current_page: object.current_page,
      next_page: object.next_page,
      total_pages: object.total_pages,
      total_count: object.total_count,
    }
  end

end
