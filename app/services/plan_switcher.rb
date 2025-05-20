class PlanSwitcher

  def initialize(user:, new_plan:, price_id:, billing_cycle:, payment_method: nil)
    @user = user
    @new_plan = new_plan
    @price_id = price_id
    @billing_cycle = billing_cycle
    @payment_method = payment_method
  end

  def call
    @user.active_subscription.plan.name == 'Free' ? create_stripe_subscription : update_stripe_subscription
    finalize_local_subscription
    update_credits
    @new_subscription
  end

  private

  def update_stripe_subscription
    old_sub = @user.subscriptions.active.last
    stripe_sub = Stripe::Subscription.retrieve(old_sub.stripe_subscription_id)

    Stripe::Subscription.update(
      stripe_sub.id,
      {
        items: [{
          id: stripe_sub.items.data[0].id,
          price: @price_id
        }],
        proration_behavior: 'create_prorations'
      }
    )

    old_sub.update!(status: 'inactive')
    @stripe_subscription_id = stripe_sub.id
    @stripe_status = stripe_sub.status
  end

  def create_stripe_subscription
    stripe_sub = Stripe::Subscription.create(
      {
        customer: @user.stripe_customer_id,
        items: [{ price: @price_id }],
        default_payment_method: @payment_method,
        payment_behavior: 'allow_incomplete',
        expand: ['latest_invoice']
      }
    )

    @stripe_subscription_id = stripe_sub.id
    @stripe_status = stripe_sub.status
  end

  def finalize_local_subscription
    @user.subscriptions.active.update_all(status: 'inactive')

    @new_subscription = @user.subscriptions.create!(
      plan_id: @new_plan.id,
      stripe_subscription_id: @stripe_subscription_id,
      status: @stripe_status,
      billing_cycle: @billing_cycle
    )
  end

  def update_credits
    credits = @new_subscription.credits_limit

    @user.update!(
      total_credits: @user.total_credits + credits,
      credits_remaining: @user.credits_remaining + credits
    )
  end
end