class CompanySerializer < ActiveModel::Serializer
  attributes :id, :name, :website, :location, :industry_id,
             :industry_key_problem, :personalization_tone_id,
             :personalization_intro_id, :user_id
end

