class PersonalizationMessage < ApplicationRecord
  belongs_to :lead
  has_many :user_personalized_messages
  has_many :users, through: :user_personalized_messages
end
