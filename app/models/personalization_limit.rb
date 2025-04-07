class PersonalizationLimit < ApplicationRecord
    belongs_to :personalization_intro
    belongs_to :company, optional: true
end
