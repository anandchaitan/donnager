# app/serializers/company_serializer.rb
class CompanySerializer < ActiveModel::Serializer
  attributes :id, :name, :website, :location, :industry_id,
             :key_problem_id, :personalization_tone_id,
             :personalization_intro_id, :custom_tone_id, :user_id

end
