class Company < ApplicationRecord
  validates :name, :website, :location,presence: true
  validates :personalization_count, presence: true, numericality: { only_integer: true, greater_than: 0, less_than: 7 }

  belongs_to :user
  belongs_to :industry

  belongs_to :personalization_tone
  
  has_many :companies_custom_tones, dependent: :destroy
  has_many :custom_tones, through: :companies_custom_tones
  
  has_many :companies_priority_rankings, dependent: :destroy
  has_many :priority_rankings, through: :companies_priority_rankings
  

  has_many :personalization_limits, dependent: :destroy

  after_create :create_default_priority_rankings
  after_save :create_personalization_limits, if: :saved_change_to_personalization_count?
  #before_save :scrap_user_linkedin_profile


  accepts_nested_attributes_for :personalization_limits, allow_destroy: true
  accepts_nested_attributes_for :companies_priority_rankings, allow_destroy: true
  private

  def create_personalization_limits_and_default_priority_rankings
    create_default_priority_rankings
    create_personalization_limits
  end

  # def scrap_user_linkedin_profile
  #   scraped_data = LeadScraperService.new(self.linkedin_url).scrape
  #   LinkedinProfile.create!(
  #     user_id: self.user_id,
  #     linkedin_url: linkedin_url,
  #     first_name: scraped_data['firstName'],
  #     last_name: scraped_data['lastName'],
  #     full_name: "#{scraped_data['firstName']} #{scraped_data['lastName']}",
  #     headline: scraped_data['headline'],
  #     location: scraped_data['location'],
  #     about: scraped_data['summary'],
  #     email: scraped_data['email'],
  #     mobile: scraped_data['phone'],
  #     company_name: scraped_data['companyName'],
  #     designation: scraped_data['jobTitle'],
  #     title: scraped_data['jobTitle'],
  #     experiences: scraped_data['experiences'],
  #     post_1: scraped_data[:"Post 1"],
  #     post_2: scraped_data[:"Post 2"],
  #     post_3: scraped_data[:"Post 3"],
  #     post_4: scraped_data[:"Post 4"],
  #     post_5: scraped_data[:"Post 5"]
  #   )
  # end

  def create_default_priority_rankings
    PriorityRanking.all.each do |priority_ranking|
      companies_priority_rankings.create(
        priority_ranking: priority_ranking,
        weightage: 20
      )
    end
  end

  def create_personalization_limits
    personalization_limits.destroy_all
    
    message_types = ["linkedin", "cold_email", "full_email"]

    personalization_count.to_i.times do |i|
      message_type = message_types[i % message_types.length]
      personalization_limits.create(message_type: message_type)
    end
  end

end