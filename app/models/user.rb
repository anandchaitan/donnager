class User < ApplicationRecord
  has_secure_password
  
  validates :email, presence: true, uniqueness: true

  before_create :generate_verification_token

  has_one :company, dependent: :destroy
  has_many :campaigns, dependent: :destroy
  
  has_many :user_personalized_messages
  has_many :personalization_messages, through: :user_personalized_messages

  has_one_attached :profile_image

  def generate_verification_token
    self.verification_token = SecureRandom.hex(10) if verification_token.blank?
  end

  def verify_email!(token)
    return false if self.verification_token != token
    update(email_verified: true, verification_token: nil)
  end

  def verify_reset_token!(token)
    return false if self.reset_password_token != token || reset_password_sent_at < 2.hours.ago
    update(reset_password_token: nil)
  end
end
