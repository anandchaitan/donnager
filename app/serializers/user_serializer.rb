class UserSerializer < ActiveModel::Serializer

  attributes :id, :first_name, :last_name, :email, :profile_image_url, :is_onboarded, :credits_remaining, :total_credits, :role, :created_at, :current_plan,:discount_percentage, :personalization_count, :subscription_expiry_message, :current_plan_id


  def current_plan
    object.active_subscription&.plan&.name
  end

  def profile_image_url
    return unless object.profile_image.attached?
  
    "https://s3.amazonaws.com/#{ENV['AWS_BUCKET']}/#{object.profile_image.key}"
  end

  def current_plan_id
    object.active_subscription&.plan&.id
  end
  
  def personalization_count
    object.company&.personalization_count.to_i
  end

  def subscription_expiry_message
    active_subscription = object.active_subscription
    return "Your subscription is currently inactive. To continue enjoying our services, please renew or start a new subscription." unless active_subscription

    plan_name = active_subscription.plan.name
    end_date = active_subscription.end_date.to_date
    days_left = (end_date - Date.current).to_i

    "You are currently on the '#{plan_name}' plan, which will expire in #{days_left} day#{'s' unless days_left == 1} (#{end_date.strftime('%B %e, %Y')})." if days_left < 15
  end
end
