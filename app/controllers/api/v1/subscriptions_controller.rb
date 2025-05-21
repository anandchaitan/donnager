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

      payment_intent = Stripe::PaymentIntent.create(
        amount: (amount * 100).to_i, # convert to cents
        currency: 'usd',
        customer: customer_id,
        automatic_payment_methods: { enabled: true },
        setup_future_usage: 'off_session'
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

  # Create final subscription (monthly or yearly)
  def create
    plan = Plan.find(params[:plan_id])
    billing_cycle = params[:billing_cycle]

    customer_id = ensure_stripe_customer(@current_user)

    if billing_cycle == 'monthly'
      payment_intent_id = params[:payment_intent_id]
      payment_intent = Stripe::PaymentIntent.retrieve(payment_intent_id)

      return render json: { error: 'Payment not successful' }, status: :unprocessable_entity if payment_intent.status != 'succeeded'

      subscription = Subscription.create!(
        user: @current_user,
        plan: plan,
        billing_cycle: 'monthly',
        status: 'active',
        start_date: Time.current,
        end_date: 1.month.from_now,
        credits_limit: plan.credits
      )

      render json: { subscription: subscription, status_code: 200 }

    elsif billing_cycle == 'yearly'
      payment_method_id = params[:payment_intent_id]
      price_id = plan.stripe_yearly_price_id

      Stripe::PaymentMethod.attach(payment_method_id, { customer: customer_id })
      Stripe::Customer.update(customer_id, {
        invoice_settings: { default_payment_method: payment_method_id }
      })

      subscription_params = {
        customer: customer_id,
        items: [{ price: price_id }],
        metadata: {
          user_id: @current_user.id,
          plan_id: plan.id
        }
      }
      if @current_user.discount_percentage.present?
        coupon_id = "yearly_#{@current_user.discount_percentage}_off"
        # Ensure coupon exists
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

      stripe_sub = Stripe::Subscription.create(subscription_params)
      subscription = Subscription.create!(
        user: @current_user,
        plan: plan,
        billing_cycle: 'yearly',
        status: 'active',
        start_date: Time.current,
        stripe_subscription_id: stripe_sub.id,
        credits_limit: plan.credits
      )

      render json: { subscription: subscription, status_code: 200 }
    else
      render json: { error: 'Invalid billing_cycle',status_code: 400 }, status: :bad_request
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

