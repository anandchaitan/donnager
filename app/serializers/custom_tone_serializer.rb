class CustomToneSerializer < ActiveModel::Serializer
  attributes :id, :name
  # belongs_to :personalization_tone
end
