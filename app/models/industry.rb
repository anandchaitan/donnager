class Industry < ApplicationRecord
	has_many :key_problems, dependent: :destroy
	has_many :companies
	validates :name, presence: true, uniqueness: true
end
  