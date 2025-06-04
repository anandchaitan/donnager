class Api::V1::SubscriptionsController < ApplicationController
  before_action :authorize_request


  def index
    render json: @current_user.subscriptions.order(start_date: :desc), include: :plan
  end


  def create_intent
    plan = Plan.find(params[:plan_id])
    billing_cycle = params[:billing_cycle]
    customer_id = ensure_stripe_customer(@current_user)

    if billing_cycle == 'monthly'
      amount = plan.monthly_price

      if @current_user.discount_percentage.present?
        discount = (amount * @current_user.discount_percentage) / 100.0
        amount -= discount
      end

      payment_intent = Stripe::PaymentIntent.create(
        amount: (amount * 100).to_i,
        currency: 'usd',
        customer: customer_id,
        automatic_payment_methods: { enabled: true },
        setup_future_usage: 'off_session',
        confirm: false,
        metadata: { user_id: @current_user.id, plan_id: plan.id }
      )

      render json: { client_secret: payment_intent.client_secret, status_code: 200 }, status: :ok
    
    elsif billing_cycle == 'yearly'
      setup_intent = Stripe::SetupIntent.create(
        customer: customer_id,
        automatic_payment_methods: { enabled: true }
      )

      render json: { client_secret: setup_intent.client_secret, status_code: 200 }, status: :ok
    else
      render json: { error: 'Invalid billing_cycle',status_code: 400 }, status: :bad_request
    end
  end

  def create
    plan = Plan.find(params[:plan_id])
    billing_cycle = params[:billing_cycle]
    customer_id = ensure_stripe_customer(@current_user)

    case billing_cycle
    when 'monthly'
      handle_monthly_subscription(plan, customer_id)
    when 'yearly'
      handle_yearly_subscription(plan, customer_id)
    else
      render json: { error: 'Invalid billing_cycle', status_code: 400 }, status: :bad_request
    end
  rescue => e
    render json: { error: e.message, status_code: 400 }, status: :unprocessable_entity
  end

  def credits_graph
    start_date = Date.today.beginning_of_month
    end_date = Date.today.end_of_month

    messages = PersonalizationMessage
      .joins(lead: :campaign)
      .where(campaigns: { user_id: @current_user.id })
      .where(created_at: start_date..end_date)

    # Custom week grouping starting from 1st
    weeks = []
    current_day = start_date

    while current_day <= end_date
      week_end = [current_day + 6, end_date].min
      weeks << (current_day..week_end)
      current_day = week_end + 1
    end

    data = []
    categories = []

    weeks.each_with_index do |range, index|
      count = messages.select { |m| range.cover?(m.created_at.to_date) }.size
      data << count
      categories << "WEEK-#{index + 1}"
    end

    render json: { data:, categories:, status_code: 200 }
  end

  private

  def handle_monthly_subscription(plan, customer_id)
    payment_intent_id = params[:payment_intent_id]
    payment_intent = Stripe::PaymentIntent.retrieve(payment_intent_id)

    unless payment_intent.status == 'succeeded'
      return render json: { error: 'Payment not successful' }, status: :unprocessable_entity
    end
    # Assume webhook is setting subscription asynchronously
    render json: {
      message: 'Payment successful. Subscription will be created shortly via webhook.', status_code: 200
    }, status: :ok  end

    def handle_yearly_subscription(plan, customer_id)
      payment_method_id = params[:payment_intent_id]
      price_id = plan.stripe_yearly_price_id
    
      # Attach the payment method to the customer
      Stripe::PaymentMethod.attach(payment_method_id, customer: customer_id)
    
      # Set default payment method for the customer
      Stripe::Customer.update(
        customer_id,
        invoice_settings: { default_payment_method: payment_method_id }
      )
    
      # Create the subscription with metadata (on subscription only)
      subscription_params = {
        customer: customer_id,
        items: [{ price: price_id }],
        metadata: {
          user_id: @current_user.id,
          plan_id: plan.id
        }
      }
    
      apply_coupon_if_applicable(subscription_params)

      stripe_sub = Stripe::Subscription.create(subscription_params)    
      render json: { subscription: stripe_sub, status_code: 200 }
    end
    

  def apply_coupon_if_applicable(subscription_params)
    return unless @current_user.discount_percentage.to_i > 0

    coupon_id = "yearly_#{@current_user.discount_percentage}_off"

    begin
      Stripe::Coupon.retrieve(coupon_id)
    rescue Stripe::InvalidRequestError
      Stripe::Coupon.create(
        id: coupon_id,
        percent_off: @current_user.discount_percentage,
        duration: 'forever'
      )
    end

    subscription_params[:discounts] = [{ coupon: coupon_id }]
  end

  def find_plan
    @plan = Plan.find(params[:subscription][:plan_id])
    rescue ActiveRecord::RecordNotFound
    render json: {message: "Plan not found"}, status: :not_found
  end

  def ensure_stripe_customer(user)
    return user.stripe_customer_id if user.stripe_customer_id.present?

    customer = Stripe::Customer.create(email: user.email)
    user.update!(stripe_customer_id: customer.id)
    customer.id
  end
  
end

