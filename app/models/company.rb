class Company < ApplicationRecord
  validates :name, :website, :industry, presence: true
  
  belongs_to :user
  belongs_to :industry
  belongs_to :key_problem
  belongs_to :personalization_tone
  belongs_to :custom_tone
  belongs_to :personalization_intro
  has_many :priority_rankings, dependent: :destroy
end
