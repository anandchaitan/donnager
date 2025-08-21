# require 'csv'

# class CampaignLeadImportJob < ApplicationJob
#   queue_as :default

#   def perform(campaign_id, linkedin_url, file_path, mappings_param)
#     campaign = Campaign.find(campaign_id)

#     if linkedin_url.present?
#       begin
#         create_lead_from_linkedin(campaign, linkedin_url, nil, nil)
#       rescue => e
#         campaign.leads.create(
#           linkedin_url: linkedin_url,
#           error_message: "Invalid LinkedIn URL - #{e.message}"
#         )
#       end
#     elsif file_path.present?

#       mappings = mappings_param.is_a?(String) ? JSON.parse(mappings_param) : mappings_param

#       linkedin_url_column = mappings[3]["Personal LinkedIn"]

#       start_time = Time.current
#       progress_count = 0
#       total_leads = CSV.read(file_path, headers: true).count { |row| row[linkedin_url_column].present? }


#       CSV.foreach(file_path, headers: true, header_converters: ->(h) { h.strip }).each_with_index do |row, index|
#         row_number = index+2
#         linkedin_url = (row[linkedin_url_column])&.strip
#         next if linkedin_url.blank?

#         attempts = 0
#         begin
#           create_lead_from_linkedin(campaign, linkedin_url, row, mappings)
#         rescue => e
#           attempts += 1
#           if attempts < 2
#             retry
#           else
#             campaign.leads.create(
#               csv_full_name: row[mappings[0]["Full Name"]],
#               csv_company_name: row[mappings[1]["Company Name"]],
#               csv_email: row[mappings[2]["Email"]],
#               csv_linkedin: row[mappings[3]["Personal LinkedIn"]],
#               error_message: "Invalid LinkedIn URL for row #{row_number}. error: #{e.message}"
#             )
#           end
#         end

#         progress_count += 1
#         elapsed_time = Time.current - start_time
#         average_time_per_lead = elapsed_time / progress_count
#         estimated_remaining_time = average_time_per_lead * (total_leads - progress_count)
#         CampaignProgressChannel.broadcast_to(campaign.user, { campaign_id: campaign.id, progress_count: progress_count, estimated_remaining_time:estimated_remaining_time })
#       end
#     end

#     campaign.update(status: :completed)
#   end

#   def create_lead_from_linkedin(campaign, linkedin_url, row, mapping)
#     full_name_column = mapping.present? ? mapping[0]["Full Name"] : nil
#     company_name_column = mapping.present? ? mapping[1]["Company Name"] : nil
#     linkedin_column = mapping.present? ? mapping[3]["Personal LinkedIn"] : nil
#     email_column = mapping.present? ? mapping[2]["Email"] : nil
#     scraped_data = LeadScraperService.new(linkedin_url).scrape
#     campaign.leads.create!(
#       linkedin_url: linkedin_url,
#       first_name: scraped_data['firstName'],
#       last_name: scraped_data['lastName'],
#       linkedin_profile_image_url: scraped_data['profilePic'],
#       full_name: "#{scraped_data['firstName']} #{scraped_data['lastName']}",
#       headline: scraped_data['headline'],
#       location: scraped_data['location'],
#       about: scraped_data['summary'],
#       email: scraped_data['email'],
#       mobile: scraped_data['phone'],
#       company_name: scraped_data['companyName'],
#       donnager_company_name: campaign.user&.company&.name,
#       designation: scraped_data['jobTitle'],
#       title: scraped_data['jobTitle'],
#       experiences: scraped_data['experiences'],
#       educations: scraped_data['educations'],
#       skills: scraped_data['skills'],
#       recommendations: scraped_data['recommendations'],
#       post_1: scraped_data[:"Post 1"],
#       post_2: scraped_data[:"Post 2"],
#       post_3: scraped_data[:"Post 3"],
#       post_4: scraped_data[:"Post 4"],
#       post_5: scraped_data[:"Post 5"],
#       post_6: scraped_data[:"Post 6"],
#       csv_full_name: full_name_column.present? ? row[full_name_column] : nil,
#       csv_company_name: company_name_column.present? ? row[company_name_column] : nil,
#       csv_email: email_column.present? ? row[email_column] : nil,
#       csv_linkedin: linkedin_column.present? ? row[linkedin_column] : nil
#     )
#   end
# end
require 'csv'

class CampaignLeadImportJob < ApplicationJob
  queue_as :default

  def perform(campaign_id, linkedin_url, file_path, mappings_param)
    campaign = Campaign.find_by(id: campaign_id)
    return unless campaign

    mappings = mappings_param.is_a?(String) ? JSON.parse(mappings_param) : JSON.parse(mappings_param.to_json)

    campaign.update(status: :in_progress, started_at: Time.current, processed_leads: 0, total_leads: 0)

    if linkedin_url.present?
      campaign.update(total_leads: 1)
      LeadImportRowJob.perform_later(campaign.id, linkedin_url, nil, mappings)
    elsif file_path.present?
      header_map = mappings.index_by { |m| m.keys.first }
      linkedin_url_column = header_map["Personal LinkedIn"].values.first

      rows = CSV.read(file_path, headers: true, header_converters: ->(h) { h.strip })
      total_leads = rows.count { |row| row[linkedin_url_column].present? }

      campaign.update(total_leads: total_leads)

      rows.each do |row|
        linkedin_url = (row[linkedin_url_column])&.strip
        next if linkedin_url.blank?

        normalized_row = row.to_h.transform_keys(&:strip)

        LeadImportRowJob.perform_later(
          campaign.id,
          linkedin_url,
          normalized_row,
          JSON.parse(mappings.to_json)
        )
      end
    end
  end
end

