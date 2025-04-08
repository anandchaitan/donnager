class Company < ApplicationRecord
  validates :name, :website, :location,presence: true
  validates :personalization_count, presence: true, numericality: { only_integer: true, greater_than: 0, less_than: 6 }

  belongs_to :user
  belongs_to :industry

  belongs_to :personalization_tone
  
  has_many :companies_custom_tones, dependent: :destroy
  has_many :custom_tones, through: :companies_custom_tones
  
  has_many :companies_priority_rankings, dependent: :destroy
  has_many :priority_rankings, through: :companies_priority_rankings

  has_many :personalization_limits, dependent: :destroy

  after_create :create_personalization_limits_and_default_priority_rankings

  accepts_nested_attributes_for :personalization_limits, allow_destroy: true
  accepts_nested_attributes_for :companies_priority_rankings, allow_destroy: true
  private

  def create_personalization_limits_and_default_priority_rankings
    create_default_priority_rankings
    create_personalization_limits
  end

  private

  def create_default_priority_rankings
    PriorityRanking.all.each do |priority_ranking|
      companies_priority_rankings.create(
        priority_ranking: priority_ranking,
        weightage: 20
      )
    end
  end

  def create_personalization_limits
    personalization_count.to_i.times do
      personalization_limits.create(character_limit: 200)
    end
  end

end