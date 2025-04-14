class Api::V1::CampaignsController < ApplicationController
  before_action :set_campaign, only: [:show]

  def index
    @campaigns = Campaign.all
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

  private

  def set_campaign
    @campaign = Campaign.find_by(id: params[:id])
  end
end
