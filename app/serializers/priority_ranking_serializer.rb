# app/serializers/priority_ranking_serializer.rb
class PriorityRankingSerializer < ActiveModel::Serializer
  attributes :name, :weightage
end
