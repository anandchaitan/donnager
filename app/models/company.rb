class Company < ApplicationRecord
  validates :name, :website, :industry, presence: true
  
  belongs_to :user
  belongs_to :industry
  belongs_to :personalization_intro
  belongs_to :personalization_tone
  has_many :custom_tones
  has_many :personalization_limits
  has_many :priority_rankings

  accepts_nested_attributes_for :custom_tones
  accepts_nested_attributes_for :priority_rankings
  accepts_nested_attributes_for :personalization_limits
end