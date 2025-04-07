# == Schema Information
#
# Table name: personalization_intros
#
#  id         :bigint           not null, primary key
#  count      :integer
#  name       :string
#  created_at :datetime         not null
#  updated_at :datetime         not null
#
class PersonalizationIntro < ApplicationRecord
  has_many :personalization_limits
end
  
