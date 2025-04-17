class Campaign < ApplicationRecord
  belongs_to :user
  has_many :leads, dependent: :destroy
  has_many :  , dependent: :destroy
end
