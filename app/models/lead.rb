class Lead < ApplicationRecord
  belongs_to :campaign
  has_many :personalization_messages, dependent: :destroy

  after_create :create_personalization_messages, :update_campaign_name_unless_csv

  def lead_has_posts?
    [post_1, post_2, post_3, post_4, post_5].all?(&:present?)
  end


  private

  def update_campaign_name_unless_csv
    return if campaign.is_csv?

    formatted_date = created_at.strftime('%Y-%m-%d')
    campaign.update(name: "#{full_name} - #{formatted_date}")
  end

  def create_personalization_messages
    user = campaign.user
    company = user.company

    return if user.credits_remaining <= 0

    service = OpenaiPersonalizationService.new(self)

    messages_created = 0

    company.personalization_limits.each do |limit|
      break if user.credits_remaining <= 0

      message_type = limit.message_type.to_sym
      content = service.generate_personalization(message_type)

      next if content.blank?

      personalization_messages.create!(content: content)
      user.decrement!(:credits_remaining)
      messages_created += 1
    end

    if messages_created.positive?
      CreditsChannel.broadcast_to(user, { credits_remaining: user.credits_remaining })
    end
  end
end
