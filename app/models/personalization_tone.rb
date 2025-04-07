# == Schema Information
#
# Table name: personalization_tones
#
#  id         :bigint           not null, primary key
#  name       :string
#  created_at :datetime         not null
#  updated_at :datetime         not null
#
class PersonalizationTone < ApplicationRecord
  has_many :custom_tones
  validates :name, presence: true, uniqueness: true
end
  
