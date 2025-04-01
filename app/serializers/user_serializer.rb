class UserSerializer < ActiveModel::Serializer
  attributes :id, :email, :email_verified, :verification_token
end