class CustomTone < ApplicationRecord
  belongs_to :personalization_tone
  belongs_to :company, optional: true
end
