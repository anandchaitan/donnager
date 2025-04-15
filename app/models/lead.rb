class Lead < ApplicationRecord
  belongs_to :campaign
  has_many :personalization_messages, dependent: :destroy

  after_create :create_personalization_messages

  private

  def create_personalization_messages
    user = campaign.user
    message_count = user.company.personalization_count.to_i
  
    raw_response = OpenaiPersonalizationService.new(self).generate_personalizations
    cleaned_json = raw_response.gsub(/```json\n?|\n```/, '')
    parsed_response = JSON.parse(cleaned_json)
  
    (1..message_count).each do |i|
      content = parsed_response["personalization_#{i}"]
      personalization_messages.create!(content: content) if content.present?
    end
  end
  
end
