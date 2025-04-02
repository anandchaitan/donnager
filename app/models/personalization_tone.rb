class PersonalizationTone < ApplicationRecord
  has_many :custom_tones, dependent: :destroy
  has_many :companies, dependent: :destroy
  validates :name, presence: true, uniqueness: true
end
  