# == Schema Information
#
# Table name: priority_rankings
#
#  id         :bigint           not null, primary key
#  name       :string
#  weightage  :integer
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  company_id :bigint           not null
#
# Indexes
#
#  index_priority_rankings_on_company_id  (company_id)
#
# Foreign Keys
#
#  fk_rails_...  (company_id => companies.id)
#
# app/serializers/priority_ranking_serializer.rb
class PriorityRankingSerializer < ActiveModel::Serializer
  attributes :id, :name, :weightage
end
