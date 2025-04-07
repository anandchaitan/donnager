# == Schema Information
#
# Table name: personalization_tones
#
#  id         :bigint           not null, primary key
#  name       :string
#  created_at :datetime         not null
#  updated_at :datetime         not null
#
class PersonalizationToneSerializer < ActiveModel::Serializer
  attributes :id, :name
end
