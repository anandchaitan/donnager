class UserPersonalizedMessage < ApplicationRecord
  belongs_to :user
  belongs_to :personalization_message
  validates :like_status, inclusion: { in: [true, false, nil] } 
end
