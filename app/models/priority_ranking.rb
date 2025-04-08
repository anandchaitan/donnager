class PriorityRanking < ApplicationRecord
  has_many :companies_priority_rankings, dependent: :destroy
  has_many :companies, through: :companies_priority_rankings
end
