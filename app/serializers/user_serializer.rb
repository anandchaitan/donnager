class UserSerializer < ActiveModel::Serializer

  attributes :id, :first_name, :last_name, :email, :profile_image_url, :is_onboarded, :credits_remaining, :total_credits, :role

  def profile_image_url
    Rails.application.routes.url_helpers.url_for(object.profile_image) if object.profile_image.attached?
  end
end
