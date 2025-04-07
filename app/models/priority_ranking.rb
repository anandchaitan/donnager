class PriorityRanking < ApplicationRecord
  has_many :company_priority_rankings, dependent: :destroy
  has_many :companies, through: :company_priority_rankings
end
