require 'csv'

class CampaignLeadImportJob < ApplicationJob
  queue_as :default

  def perform(campaign_id, linkedin_url, file_path, mappings_param)
    campaign = Campaign.find(campaign_id)

    if linkedin_url.present?
      begin
        create_lead_from_linkedin(campaign, linkedin_url, nil, nil)
      rescue => e
        campaign.leads.create(
          linkedin_url: linkedin_url,
          error_message: "Invalid LinkedIn URL - #{e.message}"
        )
      end
    elsif file_path.present?

      mappings = mappings_param.is_a?(String) ? JSON.parse(mappings_param) : mappings_param

      linkedin_url_column = mappings[3]["Personal LinkedIn"]
      
      start_time = Time.current
      progress_count = 0
      total_leads = CSV.read(file_path, headers: true).count { |row| row[linkedin_url_column].present? }


      CSV.foreach(file_path, headers: true, header_converters: ->(h) { h.strip }).each_with_index do |row, index|
        row_number = index+2
        linkedin_url = (row[linkedin_url_column])&.strip
        next if linkedin_url.blank?

        begin
          create_lead_from_linkedin(campaign, linkedin_url, row, mappings)
        rescue => e
          campaign.leads.create(
            first_name: extract_field(row, ['first_name', 'firstname', 'FirstName', 'firstName']),
            last_name: extract_field(row, ['last_name', 'lastname', 'LastName', 'lastName']),
            linkedin_url: linkedin_url,
            error_message: "Invalid LinkedIn URL for row #{row_number}"
          )
        end

        progress_count += 1
        elapsed_time = Time.current - start_time
        average_time_per_lead = elapsed_time / progress_count
        estimated_remaining_time = average_time_per_lead * (total_leads - progress_count)
        CampaignProgressChannel.broadcast_to(campaign.user, { campaign_id: campaign.id, progress_count: progress_count, estimated_remaining_time:estimated_remaining_time })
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

  def create_lead_from_linkedin(campaign, linkedin_url, row, mapping)
    full_name_column = mapping.present? ? mapping[0]["Full Name"] : nil
    company_name_column = mapping.present? ? mapping[1]["Company Name"] : nil
    linkedin_column = mapping.present? ? mapping[3]["Personal LinkedIn"] : nil
    email_column = mapping.present? ? mapping[2]["Email"] : nil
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
      donnager_company_name: campaign.user&.company&.name,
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
      post_6: scraped_data[:"Post 6"],
      csv_full_name: full_name_column.present? ? row[full_name_column] : nil,
      csv_company_name: company_name_column.present? ? row[company_name_column] : nil,
      csv_email: email_column.present? ? row[email_column] : nil,
      csv_linkedin: linkedin_column.present? ? row[linkedin_column] : nil
    )
  end
end
