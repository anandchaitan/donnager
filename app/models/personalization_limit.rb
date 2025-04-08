class PersonalizationLimit < ApplicationRecord
  belongs_to :company, optional: true
end
