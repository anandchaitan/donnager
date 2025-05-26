class UserSerializer < ActiveModel::Serializer

  attributes :id, :first_name, :last_name, :email, :profile_image_url, :is_onboarded, :credits_remaining, :total_credits, :role, :created_at, :current_plan,:discount_percentage, :personalization_count


  def current_plan
    object.active_subscription&.plan&.name
  end

  def profile_image_url
    return unless object.profile_image.attached?
  
    "https://#{ENV['AWS_BUCKET']}.s3.amazonaws.com/#{object.profile_image.key}"
  end

  
  def personalization_count
    object.company&.personalization_count.to_i
  end

end
