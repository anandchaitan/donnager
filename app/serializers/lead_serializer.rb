class LeadSerializer < ActiveModel::Serializer
  attributes :id,
             :first_name,
             :last_name,
             :full_name,
             :email,
             :mobile,
             :linkedin_url,
             :profile_image_url,
             :headline,
             :location,
             :about,
             :company_name,
             :designation,
             :title,
             :experiences,
             :error_message,
             :post_1,
             :post_2,
             :post_3,
             :post_4,
             :post_5

             has_many :personalization_messages, serializer: PersonalizationMessageSerializer

  def profile_image_url
    return unless object.profile_image.attached?
    "https://s3.amazonaws.com/#{ENV['AWS_BUCKET']}/#{object.profile_image.key}"
  end

end
