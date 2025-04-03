class Company < ApplicationRecord
  validates :name, :website, :industry, presence: true
  belongs_to :user
  belongs_to :industry
  has_many :personalization_tone
end
