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
             :score_text,
             :experiences,
             :error_message,
             :post_1,
             :post_2,
             :post_3,
             :post_4,
             :post_5,
             :campaign_id,
             :is_csv,
             :score


             has_many :personalization_messages, serializer: PersonalizationMessageSerializer

  def is_csv
    object.campaign.is_csv
  end

  def score_text
    case object.score
    when 60..Float::INFINITY then "High Score"
    when 40...60             then "Medium Score"
    else                         "Low Score"
    end
  end
  

end
