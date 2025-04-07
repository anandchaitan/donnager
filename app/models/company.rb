# == Schema Information
#
# Table name: companies
#
#  id                       :bigint           not null, primary key
#  industry_key_problem     :string
#  location                 :string
#  name                     :string
#  website                  :string
#  created_at               :datetime         not null
#  updated_at               :datetime         not null
#  industry_id              :bigint           not null
#  personalization_intro_id :bigint           not null
#  personalization_tone_id  :bigint           not null
#  user_id                  :bigint           not null
#
# Indexes
#
#  index_companies_on_industry_id               (industry_id)
#  index_companies_on_personalization_intro_id  (personalization_intro_id)
#  index_companies_on_personalization_tone_id   (personalization_tone_id)
#  index_companies_on_user_id                   (user_id)
#
# Foreign Keys
#
#  fk_rails_...  (industry_id => industries.id)
#  fk_rails_...  (personalization_intro_id => personalization_intros.id)
#  fk_rails_...  (personalization_tone_id => personalization_tones.id)
#  fk_rails_...  (user_id => users.id)
#
class Company < ApplicationRecord
  validates :name, :website, :industry, presence: true
  
  belongs_to :user
  belongs_to :industry
  belongs_to :personalization_intro
  belongs_to :personalization_tone
  has_many :custom_tones
  has_many :personalization_limits
  has_many :priority_rankings

  accepts_nested_attributes_for :custom_tones
  accepts_nested_attributes_for :priority_rankings
  accepts_nested_attributes_for :personalization_limits
end