# app/controllers/leads_controller.rb
require 'csv'
class Api::V1::LeadsController < ApplicationController
  before_action :authorize_request
  
    def create
      linkedin_url = params[:linkedin_url]
      raise ActionController::BadRequest, "Missing LinkedIn URL" if linkedin_url.blank?
      campaign = @current_user.campaigns.create!(name: "Manual - #{Time.now.to_i}")
  
      scraped_data = LeadScraperService.new(linkedin_url).scrape
  
      lead = campaign.leads.create!(
        linkedin_url: linkedin_url,
        first_name: scraped_data[:firstName],
        last_name: scraped_data[:lastName],
        company: scraped_data[:company],
        designation: scraped_data[:jobTitle],
        title: scraped_data[:jobTitle],
        experiences: scraped_data[:experience]
      )
  
      render json: { lead: lead, campaign: campaign }, status: :created
    rescue StandardError => e
      render json: { error: e.message }, status: :unprocessable_entity
    end

    def create_bulk_lead
      file = params[:file] || params[:File]
    
      if file.blank?
        return render json: { success: false, error: "No file uploaded" }, status: :bad_request
      end
        
      csv_filename = file.original_filename
      campaign_name = File.basename(csv_filename, File.extname(csv_filename)) # remove extension
      campaign = @current_user.campaigns.create!(name: campaign_name)
    
      leads = []
      errors = []
    
      CSV.foreach(file.tempfile, headers: true) do |row|
        linkedin_url = (row['URL'] || row['ULR'])&.strip
    
        next if linkedin_url.blank?
    
        begin
          scraped_data = LeadScraperService.new(linkedin_url).scrape
    
          lead = campaign.leads.create!(
            linkedin_url: linkedin_url,
            first_name: scraped_data[:firstName],
            last_name: scraped_data[:lastName],
            company: scraped_data[:company],
            designation: scraped_data[:jobTitle],
            title: scraped_data[:jobTitle],
            experiences: scraped_data[:experience]
          )
    
          leads << lead
        rescue => e
          errors << { linkedin_url: linkedin_url, error: e.message }
        end
      end
    
      render json: { 
        success: true, 
        campaign: campaign, 
        created_leads_count: leads.count, 
        failed_leads_count: errors.count
      }, status: :created
    end 
  end
  