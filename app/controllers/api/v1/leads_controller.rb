class Api::V1::LeadsController < ApplicationController

  def create
    linkedin_url = params[:linkedin_url]
    raise ActionController::BadRequest, "Missing LinkedIn URL" if linkedin_url.blank?

    campaign = @current_user.campaigns.create!(name: "Manual - #{Time.now.to_i}")

    scraped_data = LeadScraperService.new(linkedin_url).scrape[0]

    lead = campaign.leads.create!(
      linkedin_url: linkedin_url,
      first_name: scraped_data['firstName'],
      last_name: scraped_data['lastName'],
      full_name: "#{scraped_data['firstName']} #{scraped_data['lastName']}",
      headline: scraped_data['headline'],
      location: scraped_data['location'],
      about: scraped_data['summary'],
      email: scraped_data['email'],
      mobile: scraped_data['phone'],
      company_name: scraped_data['companyName'],
      designation: scraped_data['jobTitle'],
      title: scraped_data['jobTitle'],
      experiences: scraped_data['experiences']
    )
    render json: { lead: ::LeadSerializer.new(lead) }, status: :created
  rescue StandardError => e
    render json: { error: e.message }, status: :unprocessable_entity
  end

end
  