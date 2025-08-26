class User < ApplicationRecord
  has_secure_password
  
  validates :google_uid, uniqueness: true, allow_nil: true
  validates :email, presence: true, uniqueness: true
  validate :image_size_validation

  before_create :generate_verification_token
  before_save :downcase_email


  has_one :company, dependent: :destroy
  has_many :campaigns, dependent: :destroy
  has_many :saved_searches, dependent: :destroy
  has_many :user_personalized_messages
  has_many :personalization_messages, through: :user_personalized_messages
  has_many :subscriptions, dependent: :destroy
  has_many :tickets, dependent: :destroy
  has_many :sent_ticket_messages, class_name: 'TicketMessage', foreign_key: 'sender_id', dependent: :destroy
  has_many :received_ticket_messages, class_name: 'TicketMessage', foreign_key: 'receiver_id', dependent: :destroy
  has_one_attached :profile_image
  has_one :active_subscription,
        -> { where("end_date > ? AND status = ?", Time.current, 'active').order(end_date: :desc) },
        class_name: 'Subscription'


  after_create :assign_free_plan, :create_company

  def current_credits
    active_subscription&.credits_remaining || 0
  end

  def generate_verification_token
    self.verification_token = SecureRandom.hex(10) if verification_token.blank?
  end

  def downcase_email
    self.email = email.downcase if email.present?
  end

  def image_size_validation
    return unless profile_image.attached?
    
    if profile_image.blob.byte_size > 1.megabytes
      errors.add(:profile_image, 'is too large (maximum is 1MB)')
    end
  end

  def verify_email!(token)
    return false if self.verification_token != token
    update(email_verified: true, verification_token: nil)
  end

  def verify_reset_token!(token)
    return false if self.reset_password_token != token || reset_password_sent_at < 2.hours.ago
    update(reset_password_token: nil)
  end

  def expire_free_plan_if_needed
    free_subscription = subscriptions.find_by(plan: Plan.find_by(name: "Free"), status: "active")
    return unless free_subscription.present?

    if free_subscription.end_date.present? && free_subscription.end_date <= Time.current
      free_subscription.update(status: "expired")
      update(credits_remaining: 0,total_credits: 0)
    end
  end

  private

  def create_company
    Company.create!(user: self, personalization_count: 5)
  end

  def assign_free_plan
    plan = Plan.find_by(name: "Free")
    start_date = Time.current
    end_date = start_date + 7.days

    subscriptions.create!(
      plan: plan,
      billing_cycle: "",
      status: "active",
      start_date: start_date,
      end_date: end_date,
      credits_limit: plan.credits
    )

    update(credits_remaining: plan.credits, total_credits: plan.credits)
  end

end