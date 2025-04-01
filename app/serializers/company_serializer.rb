class CompanySerializer < ActiveModel::Serializer
  attributes :id, :name, :website, :location, :industry, :key_problem, :personalizations_count, :personalization_tone, :custom_tone
end