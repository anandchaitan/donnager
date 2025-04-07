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
class PersonalizationIntroSerializer < ActiveModel::Serializer
  attributes :id, :name, :count
end
