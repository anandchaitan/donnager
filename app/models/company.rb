class Company < ApplicationRecord
  validates :name, :website, :industry, presence: true
  belongs_to :user
end
