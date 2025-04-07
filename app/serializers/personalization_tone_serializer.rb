class PersonalizationToneSerializer < ActiveModel::Serializer
  attributes :id, :name
  has_many :custom_tones, serializer: CustomToneSerializer
end
