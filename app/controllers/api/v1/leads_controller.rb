# app/controllers/leads_controller.rb
class LeadsController < ApplicationController
    before_action :authenticate_user!
  
    def create
      linkedin_url = params[:linkedin_url]
      raise ActionController::BadRequest, "Missing LinkedIn URL" if linkedin_url.blank?
  
      # Optional: find or create campaign
      campaign = current_user.campaigns.create!(name: "Manual - #{Time.now.to_i}")
  
      scraped_data = LeadScraperService.new(linkedin_url).scrape
  
      lead = campaign.leads.create!(
        linkedin_url: linkedin_url,
        first_name: scraped_data[:firstName],
        last_name: scraped_data[:lastName],
        company: scraped_data[:company],
        designation: scraped_data[:jobTitle],
        title: scraped_data[:jobTitle],
        experiences: scraped_data[:experience] # Adjust keys based on Apify response
      )
  
      render json: { lead: lead, campaign: campaign }, status: :created
    rescue StandardError => e
      render json: { error: e.message }, status: :unprocessable_entity
    end
  end
  