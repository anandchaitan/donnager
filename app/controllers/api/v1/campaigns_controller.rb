class Api::V1::CampaignsController < ApplicationController
  before_action :authorize_request
  before_action :set_campaign, only: [:show]

  def index
    campaigns = @current_user.campaigns
    campaigns = campaigns.where("name ILIKE ?", "%#{params[:query]}%" ) if params[:query].present?
    @campaigns = campaigns.order(created_at: :desc).page(params[:page]).per( params[:per_page] || 9 )
    render json: {
      campaigns: ActiveModelSerializers::SerializableResource.new(@campaigns, each_serializer: CampaignSerializer),
      status_code: 200,
      meta: pagination_dict(@campaigns)
    }, status: :ok
  end

  def show
    if @campaign

    sort_column = 'full_name'
    sort_direction = params[:sort_direction] == 'desc' ? 'desc' : 'asc'
    page = params[:page] || 1
    per_page = params[:per_page] || 10

    sorted_leads = @campaign.leads.order("#{sort_column} #{sort_direction}").page(page).per(per_page)
 
    filtered_leads = case params[:filter]
    when 'high'
      sorted_leads.with_score_above(60)
    when 'medium'
      sorted_leads.with_score_between(41, 60)
    when 'low'
      sorted_leads.with_score_below(40)
    when 'error'
      sorted_leads.where.not(error_message: nil)
    when 'completed'
      sorted_leads.where(error_message: nil)
    else
      sorted_leads
    end

      render json: {
        campaign: CampaignSerializer.new(@campaign),
        leads: ActiveModel::Serializer::CollectionSerializer.new(filtered_leads, serializer: LeadSerializer),
        leads_pagination: {
          current_page: filtered_leads.current_page,
          total_pages: filtered_leads.total_pages,
          total_count: filtered_leads.total_count,
          total_leads: @campaign.total_leads,
          processed_leads: @campaign.processed_leads,
        },
        status_code: 200
      }, status: :ok
    else
      render json: { error: 'Campaign not found', status_code: 400 }, status: :bad_request
    end
  end

  def destroy
    if params[:select_all] == true
      campaigns = @current_user.campaigns
    else
      ids = params[:ids]
      if ids.blank?
        return render json: { error: 'No campaign IDs provided', status_code: 400 }, status: :bad_request
      end
      campaigns = @current_user.campaigns.where(id: ids)
    end
  
    if campaigns.any?
      campaigns.destroy_all
      render json: { message: 'Campaign(s) deleted successfully', status_code: 200 }, status: :ok
    else
      render json: { error: 'No matching campaigns found', status_code: 400 }, status: :bad_request
    end
  end
  
  private

  def set_campaign
    @campaign = @current_user.campaigns.find_by(id: params[:id])
  end

  def  pagination_dict(object)
    {
      current_page: object.current_page,
      next_page: object.next_page,
      total_pages: object.total_pages,
      total_count: object.total_count,
    }
  end
end
