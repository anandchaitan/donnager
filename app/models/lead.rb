class Lead < ApplicationRecord
  belongs_to :campaign
  has_many :personalization_messages, dependent: :destroy

  after_create :create_personalization_messages, :update_campaign_name_unless_csv
  before_save :calculate_score

  scope :with_score_between, ->(min, max) { where(score: min..max) }
  scope :with_score_above,   ->(min)      { where("score > ?", min) }
  scope :with_score_below,   ->(max)      { where("score < ?", max) }


  def lead_has_posts?
    [post_1, post_2, post_3, post_4, post_5].all?(&:present?)
  end


  private
  
  def calculate_score
    total_points = 12.0
    score = 0

    # Posts
    (1..6).each do |i|
      score += 1 if self.send("post_#{i}").present?
    end

    # Profile fields
    score += 1 if headline.present?
    score += 1 if about.present?
    score += 1 if experiences.present? && experiences.any?
    score += 1 if skills.present? && skills.any?
    score += 1 if educations.present? && educations.any?
    score += 1 if recommendations.present? && recommendations.any?

    # Convert to percentage
    self.score = ((score / total_points) * 100).to_i
  end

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
