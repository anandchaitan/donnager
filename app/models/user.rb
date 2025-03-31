class User < ApplicationRecord
  has_secure_password # Enables bcrypt for password hashing
  enum wizard_step: { not_started: 0, step1: 1, step2: 2, step3: 3, step4: 4, completed: 5 }
  validates :email, presence: true, uniqueness: true
  before_create :generate_verification_token


  def generate_verification_token
    self.verification_token = SecureRandom.hex(10) if verification_token.blank?
  end

  def verify_email!(token)
    return false if self.verification_token != token
    update(email_verified: true, verification_token: nil)
  end

end
  