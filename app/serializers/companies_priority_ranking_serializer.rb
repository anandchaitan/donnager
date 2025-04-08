class CompaniesPriorityRankingSerializer < ActiveModel::Serializer
  attributes :id, :weightage, :name

  def name
    object.priority_ranking&.name
  end
end
