class Industry < ApplicationRecord
	has_many :key_problems, dependent: :destroy
	has_many :companies, dependent: :destroy
	validates :name, presence: true, uniqueness: true
end
  