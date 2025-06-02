require 'csv'
require 'open-uri'

class Api::V1::LeadsController < ApplicationController
  before_action :authorize_request

  def create
    @current_user.expire_free_plan_if_needed

    linkedin_url = params[:linkedin_url]
    raise ActionController::BadRequest, "Missing LinkedIn URL" if linkedin_url.blank?

    credits_needed = @current_user.company.personalization_count.to_i

    if credits_needed > @current_user.credits_remaining
      render json: {
        error: "You only have #{@current_user.credits_remaining} credits but need #{credits_needed} credits.",
        status_code: 400
      }, status: :bad_request
      return
    end    
    
    campaign = @current_user.campaigns.find_by_id(params[:campaign_id])
    campaign = @current_user.campaigns.create!(name: "Manual - #{Time.now.to_i}") unless campaign
    lead = create_lead_from_linkedin(campaign, linkedin_url)

    render json: { lead: ::LeadSerializer.new(lead) , status_code: 200 }, status: :created
  rescue StandardError => e
    render json: { error: e.message }, status: :unprocessable_entity
  end
  
  def create_bulk_lead
    @current_user.expire_free_plan_if_needed
    file = params[:file] || params[:File]
    return render json: { success: false, error: "No file uploaded" }, status: :bad_request if file.blank?

    # Check remaining credits
    if @current_user.credits_remaining <= 0
      render json: { error: "You have no remaining credits to create a lead.", status_code: 400 }, status: :forbidden
      return
    end

    csv_data = CSV.read(file.path, headers: true)
    number_of_rows = csv_data.size

    credits_needed = number_of_rows * @current_user.company.personalization_count.to_i
    if credits_needed > @current_user.credits_remaining
      render json: {
        error: "You only have #{@current_user.credits_remaining} credits but need #{credits_needed} credits.", 
        status_code: 400
      }, status: :forbidden
      return
    end    

    campaign_name = File.basename(file.original_filename, File.extname(file.original_filename))
    campaign = @current_user.campaigns.create!(name: campaign_name, status: :processing)

    temp_file_path = Rails.root.join("tmp", "#{SecureRandom.uuid}_#{file.original_filename}")
    File.open(temp_file_path, 'wb') { |f| f.write(file.read) }
    
    begin
      create_csv_column_mappings(campaign, params[:mappings])
    rescue => e
      campaign.update(status: :failed)
      raise e
    end

    CampaignLeadImportJob.perform_later(campaign.id, temp_file_path.to_s)

    render json: { success: true, message: "Campaign created and processing started", campaign: CampaignSerializer.new(campaign), status_code: 200 }
  end

  def show
    lead = Lead.find(params[:id])
    render json: { lead: ::LeadSerializer.new(lead,params: {current_user: @current_user&.id }) }, status: :ok
  rescue ActiveRecord::RecordNotFound
    render json: { error: "Lead not found" }, status: :not_found
  end

  def destroy
    campaign = @current_user.campaigns.find_by(id: params[:campaign_id])
    return render json: { error: 'Campaign not found', status_code: 400 }, status: :bad_request if campaign.nil?
  
    if params[:select_all] == true
      leads = campaign.leads
    else
      ids = params[:ids]
      if ids.blank?
        return render json: { error: 'No lead IDs provided', status_code: 400 }, status: :bad_request
      end
      leads = campaign.leads.where(id: ids)
    end
  
    if leads.any?
      leads.destroy_all
      render json: { message: 'Lead(s) deleted successfully', status_code: 200 }, status: :ok
    else
      render json: { error: 'No matching leads found', status_code: 400 }, status: :bad_request
    end
  end
  
  def export
    campaign = @current_user.campaigns.find_by(id: params[:campaign_id])
    return render_error('Campaign not found') unless campaign
  
    leads = fetch_leads(campaign, params)
    return render_error('No matching leads found') if leads.blank?
  
    column_mappings = campaign.csv_column_mappings.order(:id)
    return render_error('No column mappings found for this campaign') if column_mappings.blank?
  
    csv_headers = column_mappings.map(&:csv_column_name)

    max_personalizations = leads.map { |lead| lead.personalization_messages.size }.max || 0
    personalization_headers = (1..max_personalizations).map { |i| "Personalization #{i}" }
  
    csv_data = generate_csv(leads, column_mappings, csv_headers, personalization_headers, max_personalizations)
    
    response.headers['status_code'] = '200'
    
    send_data csv_data,
              filename: "campaign_#{campaign.id}_leads_#{Time.zone.now.strftime('%Y%m%d%H%M%S')}.csv",
              type: 'text/csv; charset=utf-8',
              disposition: 'attachment'
  end
  
  def personalization_messages
    lead = Lead.includes(:personalization_messages).find_by(id: params[:id])

    if lead
      messages = lead.personalization_messages

      render json: {
        personalization_messages: ActiveModelSerializers::SerializableResource.new(
          messages,
          each_serializer: PersonalizationMessageSerializer,
          params: { current_user: @current_user&.id }
        ),
        status_code: 200
      }, status: :ok
    else
      render json: { error: 'Lead not found', status_code: 400 }, status: :bad_request
    end
  end

  def lead_headers
    excluded_columns = %w[id created_at updated_at campaign_id title]
    
    headers = Lead.column_names
                  .reject { |col| excluded_columns.include?(col) }
                  .map do |col|
                    {
                      label: col.humanize.titleize,
                      key: col
                    }
                  end                  
  
    render json: { headers: headers, status_code: 200 }, status: :ok
  end
  
  private

  def create_csv_column_mappings(campaign, mappings_param)
    mappings = mappings_param.is_a?(String) ? JSON.parse(mappings_param) : mappings_param

    mapping_objs = mappings.map do |mapping|
      campaign.csv_column_mappings.build(
        csv_column_name: mapping["csv_column_name"],
        linkedin_field: mapping["linkedin_field"]
      )
    end

    if mapping_objs.all?(&:valid?)
      CsvColumnMapping.import mapping_objs
    else
      raise ActiveRecord::RecordInvalid, "Invalid column mappings"
    end
  end

  def fetch_leads(campaign, params)
    if params[:select_all]
      campaign.leads.includes(:personalization_messages)
    elsif params[:ids].present?
      campaign.leads.where(id: params[:ids]).includes(:personalization_messages)
    end
  end
  
  def generate_csv(leads, mappings, headers, personalization_headers, max_personalizations)
    "\uFEFF" + CSV.generate(headers: true) do |csv|
      csv << headers + personalization_headers
  
      leads.each do |lead|
        row = mappings.map { |m| safe_lead_field(lead, m.linkedin_field) }
        personalizations = lead.personalization_messages.map(&:content)
        row += personalizations + Array.new(max_personalizations - personalizations.size, nil)
        csv << row
      end
    end
  end
  
  def safe_lead_field(lead, field)
    lead.respond_to?(field) ? lead.send(field) : nil
  end
  
  def render_error(message)
    render json: { error: message, status_code: 400 }, status: :bad_request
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
    # Save the lead (important before generating S3 URL)
    lead.save!
    lead
  end

end

