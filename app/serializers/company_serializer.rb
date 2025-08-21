class CompanySerializer < ActiveModel::Serializer
  attributes :id, :name, :website, :location, :personalization_count, :key_problem,:linkedin_url

  has_many :industry, serializer: IndustrySerializer
  has_many :personalization_tone, serializer: PersonalizationToneSerializer

  has_many :personalization_limits, serializer: PersonalizationLimitSerializer

  has_many :custom_tones, serializer: CustomToneSerializer
  has_many :companies_priority_rankings, serializer: CompaniesPriorityRankingSerializer
end
