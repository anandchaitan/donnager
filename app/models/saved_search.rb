class SavedSearch < ApplicationRecord
  belongs_to :user
  validates :filters, presence: true
end
