require 'csv'

class CampaignLeadImportJob < ApplicationJob
  queue_as :default

  def perform(campaign_id, file_path)
    campaign = Campaign.find(campaign_id)


    CSV.foreach(file_path, headers: true, header_converters: lambda { |h| h.strip } ) do |row|
      linkedin_url = (row['linkedin'] || row['Linkedin'] || row['LinkedIn'] || row['URL'])&.strip
      next if linkedin_url.blank?

      begin
        lead = create_lead_from_linkedin(campaign, linkedin_url)
      rescue => e
        lead = campaign.leads.create(linkedin_url: linkedin_url, error_message: "Invalid LinkedIn URL - #{e.message}")
      end
    end

    campaign.update(status: :completed)
  end

  def create_lead_from_linkedin(campaign, linkedin_url)
    scraped_data = LeadScraperService.new(linkedin_url).scrape

    lead = campaign.leads.new(
      linkedin_url: linkedin_url,
      first_name: scraped_data['firstName'],
      last_name: scraped_data['lastName'],
      full_name: "#{scraped_data['firstName']} #{scraped_data['lastName']}",
      headline: scraped_data['headline'],
      location: scraped_data['addressWithCountry'] || scraped_data['location'],
      about: scraped_data['summary'],
      email: scraped_data['email'],
      mobile: scraped_data['phone'],
      company_name: scraped_data['companyName'],
      designation: scraped_data['jobTitle'],
      title: scraped_data['jobTitle'],
      experiences: scraped_data['experiences'],
      post_1: scraped_data[:"Post 1"],
      post_2: scraped_data[:"Post 2"],
      post_3: scraped_data[:"Post 3"],
      post_4: scraped_data[:"Post 4"],
      post_5: scraped_data[:"Post 5"]
    )

    # Attach profile image from LinkedIn
    if scraped_data['profilePic'].present?
      begin
        downloaded_image = URI.open(scraped_data['profilePic'])
        lead.profile_image.attach(
          io: downloaded_image,
          filename: "linkedin_#{SecureRandom.hex(6)}.jpg",
          content_type: 'image/jpeg'
        )
      rescue => e
        Rails.logger.error "Failed to attach profile image: #{e.message}"
      end
    end
    lead.save!
    lead
  end
  
end
