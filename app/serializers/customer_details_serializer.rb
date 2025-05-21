class CustomerDetailsSerializer < ActiveModel::Serializer
  attributes :id, :full_name, :email, :profile_image_url, :plan_type, :designation, :last_activity, :created_at, :plan_detail

  def full_name
    [object.first_name, object.last_name].compact.join(' ').strip
  end

  def designation
    "full stack"
  end

  def plan_type
    object.active_subscription&.plan&.name
  end

  def last_activity
    object.active_subscription&.created_at
  end

  def subscription_date
    object.active_subscription&.created_at
  end

  def plan_detail
     {
      billing_cycle: object.active_subscription&.billing_cycle,
      plan_type: object.active_subscription&.plan&.name,
      price: object.active_subscription&.billing_cycle == "monthly" ? object.active_subscription&.plan&.monthly_price : object.active_subscription&.plan&.yearly_price,
      credits_remaining: object.credits_remaining,
      total_credits: object.total_credits,
     }
  end

  def profile_image_url
    Rails.application.routes.url_helpers.url_for(object.profile_image) if object.profile_image.attached?
  end


  # def invoice_detail
  #   {
  #     name: [object.first_name, object.last_name].compact.join(' ').strip,
  #     email: object.billing_email,
  #     address: object.billing_address_line1,
  #     city: object.billing_city,
  #     state: object.billing_state,
  #     zipcode: object.billing_zipcode,
  #     country: object.billing_country,
  #   } 
  # end

  # def invoice_history
  #   [
  #     {
  #       id: "in_1Ng1XzABC...",
  #       full_name: [object.first_name, object.last_name].compact.join(' ').strip,
  #       amount_paid: 99.0,
  #       currency: "usd",
  #       status: "paid",
  #       hosted_invoice_url: "https://invoice.stripe.com/...",
  #       created_at: "20-05-2025",
  #       next_payment_attempt: "null",
  #     }
  #   ]
  # end
end

