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
end

