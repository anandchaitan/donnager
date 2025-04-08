class Api::V1::CompaniesController < ApplicationController
  before_action :authorize_request
  before_action :set_user, only: [:create, :update]

  def create
    company = Company.new(company_params)
    assign_industry_to_company(company)
    if company.save
      company.user.update(is_onboarded: true)
      render json: { message: 'Company created successfully', company: CompanySerializer.new(company), status_code: 200 }, status: :created
    else
      render json: { errors: company.errors.full_messages, status_code: 400 }, status: :bad_request
    end
  end

  def update
    if @company.update(company_params)
      render json: {
        message: 'Company updated successfully',
        company: CompanySerializer.new(@company),
        status_code: 200
      }, status: :ok
    else
      render json: {
        error: @company.errors.full_messages,
        status_code: 400
      }, status: :bad_request
    end
  end

  def show
    @company = Company.find(params[:id])
    render json: {
      company: CompanySerializer.new(@company),
      status_code: 200
    }, status: :ok
  end
  
  def fetch_all_data
    industries = Industry.select(:id, :name)
    personalization_tones = PersonalizationTone.includes(:custom_tones).all
  
    render json: {
      industries: ActiveModelSerializers::SerializableResource.new(industries, each_serializer: IndustrySerializer),
      personalization_tones: ActiveModelSerializers::SerializableResource.new(personalization_tones, each_serializer: PersonalizationToneSerializer),
      status_code: 200
    }, status: :ok
  rescue StandardError => e
    render json: { error: e.message, status_code: 500 }, status: :internal_server_error
  end
  
  private

  def assign_industry_to_company(company)
    industry_data = params[:company][:industry_id]
    
    if industry_data.is_a?(Array)
      industry_info = industry_data.first
    
      if industry_info.present? && industry_info["id"].blank? && industry_info["name"].present?
        industry = Industry.find_or_create_by(name: industry_info["name"].strip.downcase.titleize)
        company.industry_id = industry.id
      end
    end
  end
  
  def set_user
    user_id = @current_user.id
    params[:company].merge!(user_id: user_id)
  end

  def company_params
    params.require(:company).permit(
      :name,
      :website,
      :location,
      :industry_id,
      :key_problem,
      :personalization_count,
      :personalization_tone_id,
      :user_id,
      custom_tone_ids: []
      )
  end
end
