class Campaign < ApplicationRecord
  belongs_to :user
  has_many :leads, dependent: :destroy
  has_many :csv_column_mappings, dependent: :destroy
end
