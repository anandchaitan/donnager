require 'csv'

class Api::V1::LeadsController < ApplicationController
  before_action :authorize_request

  def create
    linkedin_url = params[:linkedin_url]
    raise ActionController::BadRequest, "Missing LinkedIn URL" if linkedin_url.blank?

    campaign = @current_user.campaigns.create!(name: "Manual - #{Time.now.to_i}")
    lead = create_lead_from_linkedin(campaign, linkedin_url)

    render json: { lead: ::LeadSerializer.new(lead) }, status: :created
  rescue StandardError => e
    render json: { error: e.message }, status: :unprocessable_entity
  end

  def create_bulk_lead
    file = params[:file] || params[:File]
    return render json: { success: false, error: "No file uploaded" }, status: :bad_request if file.blank?

    campaign_name = File.basename(file.original_filename, File.extname(file.original_filename))
    campaign = @current_user.campaigns.create!(name: campaign_name)

    leads = []
    errors = []

    CSV.foreach(file.tempfile, headers: true) do |row|
      linkedin_url = (row['URL'] || row['ULR'])&.strip
      next if linkedin_url.blank?

      begin
        lead = create_lead_from_linkedin(campaign, linkedin_url)
        leads << lead
      rescue => e
        errors << { linkedin_url: linkedin_url, error: e.message }
      end
    end

    render json: {
      success: true,
      campaign: campaign,
      created_leads: leads.map { |lead| ::LeadSerializer.new(lead) },
      created_leads_count: leads.count,
      failed_leads_count: errors.count,
      failed_leads: errors
    }, status: :created
  end

  def show
    lead = Lead.find(params[:id])
    render json: { lead: ::LeadSerializer.new(lead) }, status: :ok
  rescue ActiveRecord::RecordNotFound
    render json: { error: "Lead not found" }, status: :not_found
  end  

  private

  def create_lead_from_linkedin(campaign, linkedin_url)
    scraped_data = LeadScraperService.new(linkedin_url).scrape.first

    campaign.leads.create!(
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
  end
end
