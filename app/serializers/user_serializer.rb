class UserSerializer < ActiveModel::Serializer

  attributes :id, :first_name, :last_name, :email, :profile_image_url, :is_onboarded, :credits_remaining, :total_credits, :role, :created_at, :current_plan,:discount_percentage


  def current_plan
    object.active_subscription.plan.name rescue 'Free'
  end

  def profile_image_url
    object.profile_image.url
  end
end
