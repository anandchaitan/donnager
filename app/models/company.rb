class Company < ApplicationRecord
  validates :name, :website, :industry, presence: true
  belongs_to :user
  has_many :industries
  has_many :personalization_tone
end
