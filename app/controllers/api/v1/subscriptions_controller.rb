class Api::V1::SubscriptionsController < ApplicationController
  before_action :authorize_request
  #before_action :find_plan, only: [:create]
  #skip_before_action :verify_authenticity_token, only: [:stripe_webhooks]


  def index
    render json: @current_user.subscriptions.order(start_date: :desc), include: :plan
  end

  # def create_intent
  #   plan = Plan.find(params[:plan_id])
  #   amount = plan.monthly_price * 100 # convert to cents

  #   payment_intent = Stripe::PaymentIntent.create(
  #     amount: amount.to_i,
  #     currency: 'usd',
  #     customer: @current_user.stripe_customer_id,
  #     automatic_payment_methods: { enabled: true },
  #     setup_future_usage: 'off_session' # saves card for later use
  #   )

  #   render json: { client_secret: payment_intent.client_secret, status_code: 200 }, status: :ok
  # rescue => e
  #   render json: { error: e.message }, status: :unprocessable_entity
  # end

  def create_intent
    plan = Plan.find(params[:plan_id])
    base_amount = plan.monthly_price.to_f
    discount = @current_user.discount_percentage.to_f || 0

    discounted_amount = base_amount - (base_amount * discount / 100)
    amount_in_cents = (discounted_amount * 100).round

    payment_intent = Stripe::PaymentIntent.create(
      amount: amount_in_cents,
      currency: 'usd',
      customer: @current_user.stripe_customer_id,
      automatic_payment_methods: { enabled: true },
      setup_future_usage: 'off_session'
    )

    render json: {
      client_secret: payment_intent.client_secret,
      discounted_amount: discounted_amount,
      original_amount: base_amount,
      discount_percentage: discount,
      status_code: 200
    }, status: :ok
  rescue => e
    render json: { error: e.message }, status: :unprocessable_entity
  end

  def create
    plan = Plan.find(params[:plan_id])
    payment_intent_id = params[:payment_intent_id]

    # Retrieve the payment intent to confirm the payment status
    payment_intent = Stripe::PaymentIntent.retrieve(payment_intent_id)

    if payment_intent.status == 'succeeded'
      # Create the subscription only if the payment succeeded
      stripe_price_id = params[:price_id] # Use the correct price ID

      # Create the subscription on Stripe
      subscription = Stripe::Subscription.create({
        customer: @current_user.stripe_customer_id,
        items: [{ price: stripe_price_id }],
        default_payment_method: payment_intent.payment_method, # Use the payment method from PaymentIntent
        payment_behavior: 'allow_incomplete',
        expand: ['latest_invoice']
      })

      # Save subscription details in your database
      local_subscription = @current_user.subscriptions.create!(
        plan_id: plan.id,
        stripe_subscription_id: subscription.id,
        status: subscription.status,
        billing_cycle: params[:billing_cycle]
      )

      render json: { subscription: local_subscription, status_code: 200 }
    else
      render json: { error: 'Payment not successful' }, status: :unprocessable_entity
    end
  rescue => e
    render json: { error: e.message }, status: :unprocessable_entity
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

  def find_plan
    @plan = Plan.find(params[:subscription][:plan_id])
    rescue ActiveRecord::RecordNotFound
    render json: {message: "Plan not found"}, status: :not_found
  end
  
end
