class UserSerializer < ActiveModel::Serializer

  attributes :id, :first_name,:google_uid, :last_name, :email, :profile_image_url, :is_onboarded, :credits_remaining, :total_credits, :role, :created_at, :current_plan


  def current_plan
    object.active_subscription.plan.name rescue 'Free'
  end

  def profile_image_url
    object.profile_image.url
  end
end
