# == Schema Information
#
# Table name: custom_tones
#
#  id                      :bigint           not null, primary key
#  name                    :string
#  created_at              :datetime         not null
#  updated_at              :datetime         not null
#  company_id              :bigint
#  personalization_tone_id :bigint           not null
#
# Indexes
#
#  index_custom_tones_on_company_id               (company_id)
#  index_custom_tones_on_personalization_tone_id  (personalization_tone_id)
#
# Foreign Keys
#
#  fk_rails_...  (company_id => companies.id)
#  fk_rails_...  (personalization_tone_id => personalization_tones.id)
#
class CustomTone < ApplicationRecord
  belongs_to :personalization_tone
  belongs_to :company, optional: true
end
