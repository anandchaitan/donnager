class LeadSerializer < ActiveModel::Serializer
  attributes :id,
             :first_name,
             :last_name,
             :full_name,
             :linkedin_profile_image_url,
             :email,
             :mobile,
             :linkedin_url,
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
             :post_5,
             :campaign_id,
             :is_csv


             has_many :personalization_messages, serializer: PersonalizationMessageSerializer

  def is_csv
    object.campaign.is_csv
  end

end
