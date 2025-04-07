# == Schema Information
#
# Table name: personalization_limits
#
#  id                       :bigint           not null, primary key
#  character_limit          :integer
#  name                     :string
#  created_at               :datetime         not null
#  updated_at               :datetime         not null
#  company_id               :bigint
#  personalization_intro_id :bigint           not null
#
# Indexes
#
#  index_personalization_limits_on_company_id                (company_id)
#  index_personalization_limits_on_personalization_intro_id  (personalization_intro_id)
#
# Foreign Keys
#
#  fk_rails_...  (company_id => companies.id)
#  fk_rails_...  (personalization_intro_id => personalization_intros.id)
#
# app/serializers/personalization_limit_serializer.rb

class PersonalizationLimitSerializer < ActiveModel::Serializer
    attributes :id, :name, :character_limit
  end
  
