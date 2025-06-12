require 'csv'

class CampaignLeadImportJob < ApplicationJob
  queue_as :default

  def perform(campaign_id, linkedin_url, file_path)
    campaign = Campaign.find(campaign_id)

    if linkedin_url.present?
      begin
        create_lead_from_linkedin(campaign, linkedin_url)
      rescue => e
        campaign.leads.create(
          linkedin_url: linkedin_url,
          error_message: "Invalid LinkedIn URL - #{e.message}"
        )
      end
    elsif file_path.present?
      CSV.foreach(file_path, headers: true, header_converters: ->(h) { h.strip }).each_with_index do |row, index|
        row_number = index+2
        linkedin_url = (row['linkedin'] || row['Linkedin'] || row['LinkedIn'] || row['URL'])&.strip
        next if linkedin_url.blank?

        begin
          create_lead_from_linkedin(campaign, linkedin_url)
        rescue => e
          campaign.leads.create(
            first_name: extract_field(row, ['first_name', 'firstname', 'FirstName', 'firstName']),
            last_name: extract_field(row, ['last_name', 'lastname', 'LastName', 'lastName']),
            linkedin_url: linkedin_url,
            error_message: "Invalid LinkedIn URL for row #{row_number}"
          )
        end
      end
    end

    campaign.update(status: :completed)
  end

  def extract_field(row, keys)
    keys.each do |key|
      return row[key] if row[key].present?
    end
    nil
  end

  def create_lead_from_linkedin(campaign, linkedin_url)
    scraped_data = LeadScraperService.new(linkedin_url).scrape
    campaign.leads.create!(
      linkedin_url: linkedin_url,
      first_name: scraped_data['firstName'],
      last_name: scraped_data['lastName'],
      linkedin_profile_image_url: scraped_data['profilePic'],
      full_name: "#{scraped_data['firstName']} #{scraped_data['lastName']}",
      headline: scraped_data['headline'],
      location: scraped_data['location'],
      about: scraped_data['summary'],
      email: scraped_data['email'],
      mobile: scraped_data['phone'],
      company_name: scraped_data['companyName'],
      designation: scraped_data['jobTitle'],
      title: scraped_data['jobTitle'],
      experiences: scraped_data['experiences'],
      educations: scraped_data['educations'],
      skills: scraped_data['skills'],
      recommendations: scraped_data['recommendations'],
      post_1: scraped_data[:"Post 1"],
      post_2: scraped_data[:"Post 2"],
      post_3: scraped_data[:"Post 3"],
      post_4: scraped_data[:"Post 4"],
      post_5: scraped_data[:"Post 5"],
      post_6: scraped_data[:"Post 6"]
    )
  end
end
