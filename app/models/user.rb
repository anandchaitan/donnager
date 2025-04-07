# == Schema Information
#
# Table name: users
#
#  id                     :bigint           not null, primary key
#  email                  :string
#  email_verified         :boolean          default(FALSE)
#  is_onboarded           :boolean          default(FALSE)
#  password_digest        :string
#  reset_password_sent_at :datetime
#  reset_password_token   :string
#  verification_token     :string
#  created_at             :datetime         not null
#  updated_at             :datetime         not null
#
class User < ApplicationRecord
  has_secure_password
  validates :email, presence: true, uniqueness: true
  before_create :generate_verification_token

  has_one :companies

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
  
