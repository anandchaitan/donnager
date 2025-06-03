class Lead < ApplicationRecord
  belongs_to :campaign
  has_many :personalization_messages, dependent: :destroy

  after_create :create_personalization_messages
  validates :linkedin_profile_url, format: URI::DEFAULT_PARSER.make_regexp(%w[http https]), allow_blank: true

  private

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
