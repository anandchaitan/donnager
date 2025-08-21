class LeadImportRowJob < ApplicationJob
  queue_as :default

  def perform(campaign_id, linkedin_url, row, mapping)
    campaign = Campaign.find_by(id: campaign_id)
    return unless campaign

    begin
      create_lead_from_linkedin(campaign, linkedin_url, row, mapping)
    rescue => e
      campaign.leads.create(
        csv_full_name: row ? row[mapping[0]["Full Name"]] : nil,
        csv_company_name: row ? row[mapping[1]["Company Name"]] : nil,
        csv_email: row ? row[mapping[2]["Email"]] : nil,
        csv_linkedin: row ? row[mapping[3]["Personal LinkedIn"]] : linkedin_url,
        error_message: "Invalid LinkedIn URL - #{e.message}"
      )
    ensure
      update_progress(campaign)
    end
  end

  private

  def update_progress(campaign)
    campaign.with_lock do
      campaign.increment!(:processed_leads)

      progress_count = campaign.processed_leads
      total_leads    = campaign.total_leads
      elapsed_time   = Time.current - (campaign.started_at || Time.current)
      average_time   = progress_count.zero? ? 0 : elapsed_time / progress_count
      remaining_time = average_time * (total_leads - progress_count)

      CampaignProgressChannel.broadcast_to(
        campaign.user,
        {
          campaign_id: campaign.id,
          progress_count: progress_count,
          total_leads: total_leads,
          estimated_remaining_time: remaining_time
        }
      )

      campaign.update(status: :completed) if progress_count >= total_leads
    end
  end

  def create_lead_from_linkedin(campaign, linkedin_url, row, mapping)
    scraped_data = LeadScraperService.new(linkedin_url).scrape

    campaign.leads.create!(
      linkedin_url: linkedin_url,
      first_name: scraped_data["firstName"],
      last_name: scraped_data["lastName"],
      linkedin_profile_image_url: scraped_data["profilePic"],
      full_name: "#{scraped_data['firstName']} #{scraped_data['lastName']}",
      headline: scraped_data["headline"],
      location: scraped_data["location"],
      about: scraped_data["summary"],
      email: scraped_data["email"],
      mobile: scraped_data["phone"],
      company_name: scraped_data["companyName"],
      donnager_company_name: campaign.user&.company&.name,
      designation: scraped_data["jobTitle"],
      title: scraped_data["jobTitle"],
      experiences: scraped_data["experiences"],
      educations: scraped_data["educations"],
      skills: scraped_data["skills"],
      recommendations: scraped_data["recommendations"],
      post_1: scraped_data["Post 1"],
      post_2: scraped_data["Post 2"],
      post_3: scraped_data["Post 3"],
      post_4: scraped_data["Post 4"],
      post_5: scraped_data["Post 5"],
      post_6: scraped_data["Post 6"],
      csv_full_name: row ? row[mapping[0]["Full Name"]] : nil,
      csv_company_name: row ? row[mapping[1]["Company Name"]] : nil,
      csv_email: row ? row[mapping[2]["Email"]] : nil,
      csv_linkedin: row ? row[mapping[3]["Personal LinkedIn"]] : linkedin_url
    )
  end
end
