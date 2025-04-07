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
class UserSerializer < ActiveModel::Serializer
  attributes :id, :email, :email_verified, :verification_token, :is_onboarded
end
