class PersonalizationTone < ApplicationRecord
  has_many :custom_tones
  validates :name, presence: true, uniqueness: true
end
  
