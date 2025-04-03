class CompanySerializer < ActiveModel::Serializer
  attributes :id, :name, :website, :location, :industry_id, :key_problem_id, :personalizations_count, :personalization_tone_id, :custom_tone_id, :user_id
  has_one :industry
end
