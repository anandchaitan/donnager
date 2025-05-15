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

    return if user.credits_remaining <= 0

    messages_created = 0

    (1..message_count).each do |i|
      content = parsed_response["personalization_#{i}"]
      if user.credits_remaining > 0
        personalization_messages.create!(content: content) if content.present?
        user.decrement!(:credits_remaining)
        messages_created += 1
      else
        break;
      end
    end
    CreditsChannel.broadcast_to(user, { credits_remaining: user.credits_remaining }) if messages_created > 0
  end
  
end
