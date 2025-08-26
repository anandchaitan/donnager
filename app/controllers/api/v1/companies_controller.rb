#ontrollers/api/v1/companies_controller.rb
class Api::V1::CompaniesController < ApplicationController
  before_action :authorize_request

  def create
    company_params = params.require(:company).permit(:first_name, :last_name, :location, :name, :industry_id)
    @current_user.update(first_name: company_params[:first_name], last_name: company_params[:last_name])
    company = @current_user.company

    company.assign_attributes(name: company_params[:name], location: company_params[:location], industry_id: company_params[:industry_id] )

    if company.save
      @current_user.update(is_onboarded: true)
      render json: { message: 'Company created successfully', company: CompanySerializer.new(company), status_code: 200 }, status: :created
    else
      render json: { error: company.errors.full_messages, status_code: 400 }, status: :bad_request
    end
  end  

  def update
    company = @current_user.company

    if params[:company][:personalization_limits_attributes].present?
      company.personalization_limits.destroy_all
    end
    
    if company.update(company_params)
      render json: { message: 'Company updated successfully', company: CompanySerializer.new(company), status_code: 200 }, status: :ok
    else
      render json: { error: company.errors.full_messages, status_code: 400 }, status: :bad_request
    end
  end  

  def show
    @company = @current_user.company

    unless @company
      return render json: { error: 'Company not found', status_code: 400 }, status: :bad_request
    end

    render json: {
      company: CompanySerializer.new(@company),
      status_code: 200
    }, status: :ok
  end

  def fetch_all_data
    industries = if params[:page] == 'onboarding'
      Industry.where(is_default: true).select(:id, :name)
    else
      industry_id = @current_user.company&.industry_id
      default_scope = Industry.where(is_default: true)
      industry_scope = industry_id.present? ? Industry.where(id: industry_id) : Industry.none
      default_scope.or(industry_scope).select(:id, :name).distinct
    end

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

  def company_params
    params.require(:company).permit(
      :name,
      :website,
      :location,
      :key_problem,
      :personalization_count,
      :industry_id,
      :personalization_tone_id,
      :title,
      :linkedin_url,
      custom_tone_ids: [],
      personalization_limits_attributes: [:id, :message_type, :_destroy],
      companies_priority_rankings_attributes: [:id, :weightage]
    )
  end  
end
