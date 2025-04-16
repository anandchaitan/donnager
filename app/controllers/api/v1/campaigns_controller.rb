#pp/controllers/api/v1/campaigns_controller.rb
class Api::V1::CampaignsController < ApplicationController
  before_action :authorize_request
  before_action :set_campaign, only: [:show, :personalization_messages]

  def index
    @campaigns = @current_user.campaigns.order(created_at: :desc)
    render json: {
      campaigns: ActiveModelSerializers::SerializableResource.new(@campaigns, each_serializer: CampaignSerializer),
      status_code: 200
    }, status: :ok
  end

  def show
    if @campaign
      render json: {
        campaign: CampaignSerializer.new(@campaign),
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

  def personalization_messages
    if @campaign
      leads = @campaign.leads.includes(:personalization_messages)
      messages = leads.flat_map(&:personalization_messages)
      render json: {
        personalization_messages: ActiveModelSerializers::SerializableResource.new(
          messages,
          each_serializer: PersonalizationMessageSerializer
        ),
        status_code: 200
      }, status: :ok
    else
      render json: { error: 'Campaign not found', status_code: 400 }, status: :bad_request
    end
  end
  
  private

  def set_campaign
    @campaign = @current_user.campaigns.find_by(id: params[:id])
  end
end
